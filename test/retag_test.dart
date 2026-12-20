// Tests for renaming and deleting a tag from the Tags screen.
//
// Pure helper and in-memory provider — no Pod required.

import 'package:flutter_test/flutter_test.dart';

import 'package:rolopod/models/contact.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/utils/retag.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('retag', () {
    test('renames in place', () {
      expect(retag(['a', 'old', 'b'], 'old', 'new'), ['a', 'new', 'b']);
    });

    test('merges into a tag already present', () {
      expect(retag(['old', 'new', 'b'], 'old', 'new'), ['new', 'b']);
    });

    test('removes the tag when the new name is null', () {
      expect(retag(['a', 'old'], 'old', null), ['a']);
    });

    test('leaves other tags alone', () {
      expect(retag(['a', 'b'], 'old', 'new'), ['a', 'b']);
    });
  });

  group('AppProvider.replaceTag', () {
    Contact c(String id, String book, List<String> tags) =>
        Contact(id: id, bookName: book, firstName: id, tags: tags);

    test('renames across books and counts the changes per book', () async {
      final provider = AppProvider();
      await provider.upsertContact(c('a', 'Home', ['old']));
      await provider.upsertContact(c('b', 'Home', ['old', 'new']));
      await provider.upsertContact(c('c', 'Work', ['old']));
      await provider.upsertContact(c('d', 'Work', ['other']));

      expect(provider.replaceTag('old', 'new'), {'Home': 2, 'Work': 1});
      expect(provider.allTags, ['new', 'other']);
      expect(provider.findContactById('b')!.tags, ['new']);
    });

    test('deletes the tag from every contact', () async {
      final provider = AppProvider();
      await provider.upsertContact(c('a', 'Home', ['old', 'keep']));

      expect(provider.replaceTag('old', null), {'Home': 1});
      expect(provider.findContactById('a')!.tags, ['keep']);
    });
  });
}
