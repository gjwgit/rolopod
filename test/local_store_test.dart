// Tests for using RoloPod without a Pod: books kept on this device, and the
// merge into the Pod at the first login.
//
// SharedPreferences is mocked — no Pod required. The merge after a real Pod
// login is left to manual testing against a test Pod.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rolopod/models/address_book.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/services/local_store.dart';
import 'package:rolopod/utils/merge_local_books.dart';

Contact c(String id, String book) =>
    Contact(id: id, bookName: book, firstName: id);

List<String> ids(List<Contact>? list) => [...?list?.map((c) => c.id)];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LocalStore', () {
    test('is empty to begin with', () async {
      expect(await LocalStore.load(), isEmpty);
    });

    test('round-trips books, including an empty one', () async {
      await LocalStore.save({
        'Personal': [c('a', 'Personal')],
        'Work': [],
      });
      final books = await LocalStore.load();
      expect(books.keys, unorderedEquals(['Personal', 'Work']));
      expect(ids(books['Personal']), ['a']);
      expect(books['Work'], isEmpty);
    });

    test('clear forgets the books', () async {
      await LocalStore.save({
        'Personal': [c('a', 'Personal')],
      });
      await LocalStore.clear();
      expect(await LocalStore.load(), isEmpty);
    });

    test('treats unreadable data as empty', () async {
      SharedPreferences.setMockInitialValues({'local_books': 'not json'});
      expect(await LocalStore.load(), isEmpty);
    });
  });

  group('mergeLocalBooks', () {
    test('adds device contacts the Pod book lacks, skipping same ids', () {
      final pod = {
        'Personal': [c('a', 'Personal')],
      };
      final changed = mergeLocalBooks(pod, {
        'Personal': [c('a', 'Personal'), c('b', 'Personal')],
      });
      expect(changed, {'Personal'});
      expect(ids(pod['Personal']), ['a', 'b']);
    });

    test('creates a book the Pod lacks, even an empty one', () {
      final pod = <String, List<Contact>>{};
      final changed = mergeLocalBooks(pod, {
        'Work': [c('w', 'Work')],
        'Empty': [],
      });
      expect(changed, {'Work', 'Empty'});
      expect(ids(pod['Work']), ['w']);
    });

    test('reports nothing when the Pod already has everything', () {
      final pod = {
        'Personal': [c('a', 'Personal')],
      };
      final changed = mergeLocalBooks(pod, {
        'Personal': [c('a', 'Personal')],
      });
      expect(changed, isEmpty);
    });
  });

  group('AppProvider off the Pod', () {
    test('starts on the device', () {
      expect(AppProvider().onPod, isFalse);
    });

    test('saves to the device and loads back, new books included', () async {
      final provider = AppProvider()
        ..addBook(AddressBook(name: 'Work', podPath: '', ownerWebId: ''));
      await provider.upsertContact(c('a', 'Personal'));
      expect(await provider.saveBookToPod('Personal'), isNull);

      final fresh = AppProvider();
      await fresh.loadAllBooksFromPod();
      expect(fresh.books.map((b) => b.name), ['Personal', 'Work']);
      expect(ids(fresh.visibleContacts), ['a']);
    });
  });
}
