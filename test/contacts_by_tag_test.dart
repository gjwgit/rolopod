// Tests for grouping contacts under their tags on the Tags screen.
//
// Pure helper — no Pod required.

import 'package:flutter_test/flutter_test.dart';

import 'package:rolopod/models/contact.dart';
import 'package:rolopod/utils/contacts_by_tag.dart';

void main() {
  Contact c(String name, List<String> tags) =>
      Contact(bookName: 'Personal', firstName: name, tags: tags);

  group('contactsByTag', () {
    test('lists each contact under every tag, tags sorted ignoring case', () {
      final ann = c('Ann', ['work', 'anu']);
      final bob = c('Bob', ['Family']);
      final cat = c('Cat', ['anu']);
      final groups = contactsByTag([ann, bob, cat]);

      expect(groups.keys, ['anu', 'Family', 'work']);
      expect(groups['anu'], [ann, cat]);
      expect(groups['Family'], [bob]);
      expect(groups['work'], [ann]);
    });

    test('omits untagged contacts and repeats of a tag', () {
      final ann = c('Ann', ['anu', 'anu']);
      final groups = contactsByTag([ann, c('Bob', [])]);

      expect(groups.keys, ['anu']);
      expect(groups['anu'], [ann]);
    });

    test('is empty when no contact is tagged', () {
      expect(contactsByTag([c('Ann', [])]), isEmpty);
    });
  });
}
