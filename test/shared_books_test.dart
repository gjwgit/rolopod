// Tests for address books shared with the user from other Pods.
//
// Pure helpers and the in-memory provider — no Pod required. Loading shares
// from the permission log and reading them from the owner's Pod is left to
// manual testing against two test Pods.

import 'package:flutter_test/flutter_test.dart';

import 'package:rolopod/models/address_book.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/utils/shared_book_name.dart';

const pod = 'https://pods.example.org/alice';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('isSharedBookUrl', () {
    test('accepts a book under rolopod/data', () {
      expect(isSharedBookUrl('$pod/rolopod/data/Work.ttl'), isTrue);
    });

    test('rejects the index, other apps and nested files', () {
      expect(isSharedBookUrl('$pod/rolopod/data/index.ttl'), isFalse);
      expect(isSharedBookUrl('$pod/notepod/data/Work.ttl'), isFalse);
      expect(isSharedBookUrl('$pod/rolopod/data/x/Work.ttl'), isFalse);
      expect(isSharedBookUrl('$pod/rolopod/data/Work.json'), isFalse);
    });
  });

  group('webIdOwnerName', () {
    test('takes the Pod name before /profile/', () {
      expect(webIdOwnerName('$pod/profile/card#me'), 'alice');
    });

    test('falls back to the first host label', () {
      expect(webIdOwnerName('https://bob.example.net/profile/card#me'), 'bob');
    });
  });

  test('sharedBookName adds the owner and decodes the file name', () {
    expect(
      sharedBookName(
        '$pod/rolopod/data/Book%20Club.ttl',
        '$pod/profile/card#me',
      ),
      'Book Club (alice)',
    );
  });

  group('AppProvider with a shared book', () {
    const shared = 'Work (alice)';

    AppProvider withShared() => AppProvider()
      ..addBook(
        AddressBook(
          name: shared,
          podPath: '$pod/rolopod/data/Work.ttl',
          ownerWebId: '$pod/profile/card#me',
          isSharedWithMe: true,
        ),
      );

    test('marks only the shared book read-only', () {
      final provider = withShared();
      expect(provider.isReadOnly(shared), isTrue);
      expect(provider.isReadOnly('Personal'), isFalse);
      expect(provider.ownBooks.map((b) => b.name), ['Personal']);
    });

    test('refuses to save the shared book', () async {
      final error = await withShared().saveBookToPod(shared);
      expect(error, contains('read-only'));
    });

    test('leaves shared contacts out of the duplicate scan', () {
      Contact jo(String id, String book) =>
          Contact(id: id, bookName: book, firstName: 'Jo', lastName: 'Smith');

      final provider = withShared()
        ..importContacts([jo('a', shared)], bookName: shared)
        ..importContacts(
          [jo('b', 'Personal'), jo('c', 'Personal')],
          bookName: 'Personal',
        );
      final pairs = provider.scanForDuplicates();
      expect(pairs, hasLength(1));
      expect({pairs.single.a.id, pairs.single.b.id}, {'b', 'c'});
    });
  });
}
