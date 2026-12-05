// Tests for the From/To dates on emails, phones, addresses and URLs.
//
// Pure helpers and JSON, vCard and BBDB round trips — no Pod required.

import 'package:flutter_test/flutter_test.dart';

import 'package:rolopod/models/bbdb_parser.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/models/vcard_parser.dart';
import 'package:rolopod/utils/field_period.dart';

void main() {
  group('periodText', () {
    test('describes open and closed periods', () {
      expect(periodText(null, null), isNull);
      expect(periodText(DateTime(2020, 3, 1), null), 'Since 1 Mar 2020');
      expect(periodText(null, DateTime(2021, 7, 9)), 'Until 9 Jul 2021');
      expect(
        periodText(DateTime(2020, 3, 1), DateTime(2021, 7, 9)),
        '1 Mar 2020 – 9 Jul 2021',
      );
    });
  });

  group('byRecency', () {
    ContactField f(String v, [DateTime? s, DateTime? e]) =>
        ContactField(label: '', value: v, start: s, end: e);
    List<String> order(List<ContactField> l) =>
        byRecency(l).map((x) => x.value).toList();

    test('current first, then ended by end date, newest first', () {
      final fields = [
        f('oldest', DateTime(2001), DateTime(2005)),
        f('current', DateTime(2015)),
        f('recent', DateTime(2006), DateTime(2014)),
        f('newer current', DateTime(2020)),
      ];

      expect(order(fields), ['newer current', 'current', 'recent', 'oldest']);
    });

    test('no start ranks below a dated start with the same end', () {
      final fields = [
        f('undated'),
        f('current', DateTime(2015)),
        f('until 2010', null, DateTime(2010)),
        f('2005 to 2010', DateTime(2005), DateTime(2010)),
      ];

      expect(
        order(fields),
        ['current', 'undated', '2005 to 2010', 'until 2010'],
      );
    });

    test('undated entries keep their stored order above ended ones', () {
      final fields = [
        f('ended', null, DateTime(2010)),
        f('a'),
        f('b'),
      ];

      expect(order(fields), ['a', 'b', 'ended']);
    });
  });

  group('JSON', () {
    test('round trips dates on phones and addresses', () {
      final phone = ContactField.fromJson(
        ContactField(
          label: 'mobile',
          value: '123',
          start: DateTime(2020, 1, 2),
          end: DateTime(2022, 3, 4),
        ).toJson(),
      );
      final address = ContactAddress.fromJson(
        ContactAddress(label: 'home', city: 'Canberra', start: DateTime(2019))
            .toJson(),
      );

      expect(phone.start, DateTime(2020, 1, 2));
      expect(phone.end, DateTime(2022, 3, 4));
      expect(address.start, DateTime(2019));
      expect(address.end, isNull);
    });

    test('omits unset dates so existing data is unchanged', () {
      expect(
        const ContactField(label: 'email', value: 'a@b.com').toJson(),
        {'label': 'email', 'value': 'a@b.com'},
      );
    });
  });

  group('import and export', () {
    final contact = Contact(
      bookName: 'Personal',
      firstName: 'Ann',
      emails: [
        ContactField(label: 'work', value: 'a@b.com', end: DateTime(2019)),
      ],
      phones: [
        const ContactField(label: 'home', value: '02 6100 0000'),
        ContactField(
          label: 'mobile',
          value: '0400',
          start: DateTime(2020, 1, 2),
        ),
      ],
      addresses: [
        ContactAddress(
          label: 'home',
          street: '1 Main St',
          city: 'Canberra',
          start: DateTime(2015),
          end: DateTime(2018, 6, 30),
        ),
      ],
      urls: [
        ContactField(
          label: 'url',
          value: 'https://example.com',
          start: DateTime(2021),
        ),
      ],
    );

    void expectDates(Contact c) {
      expect(c.emails.single.end, DateTime(2019));
      expect(c.phones.first.start, isNull);
      expect(c.phones.last.start, DateTime(2020, 1, 2));
      expect(c.addresses.single.start, DateTime(2015));
      expect(c.addresses.single.end, DateTime(2018, 6, 30));
      expect(c.urls.single.start, DateTime(2021));
    }

    test('vCard keeps the dates', () {
      expectDates(parseVcard(toVcard([contact]), bookName: 'P').single);
    });

    test('BBDB keeps the dates', () {
      expectDates(parseBbdb(toBbdb([contact]), bookName: 'P').single);
    });
  });
}
