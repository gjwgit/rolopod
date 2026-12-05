/// BbdbDates — the From/To dates of emails, phones, addresses and URLs in a
/// BBDB xfield.
///
// Time-stamp: <Sunday 2026-12-06 10:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License");
///
/// License: https://opensource.org/license/gpl-3-0
//
// This program is free software: you can redistribute it and/or modify it
// under the terms of the GNU General Public License as published by the Free
// Software Foundation, either version 3 of the License, or (at your option)
// any later version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams
///
/// BBDB's phone and address vectors have a fixed shape that Emacs relies on,
/// so the dates cannot ride along inside them. Instead they are kept in one
/// xfield, `rolopod-dates`, as `;`-separated entries of the form
/// `kind|value|start|end` (dates YYYY-MM-DD, either may be empty), where
/// kind is email, phone, address or url and value is the entry's value (an
/// address's one-line summary). On import each entry is matched back to the
/// entry of that kind with that value.

library;

import 'package:rolopod/models/contact.dart';
import 'package:rolopod/utils/field_period.dart';

/// The xfield key holding the dates.

const bbdbDatesKey = 'rolopod-dates';

/// The dates of [c]'s entries as the xfield value, or null when none has a
/// date.

String? bbdbDates(Contact c) {
  String entry(String kind, String value, Dated d) =>
      '$kind|$value|${d.start == null ? '' : isoDay(d.start!)}'
      '|${d.end == null ? '' : isoDay(d.end!)}';
  bool dated(Dated d) => d.start != null || d.end != null;

  final entries = [
    for (final e in c.emails.where(dated)) entry('email', e.value, e),
    for (final p in c.phones.where(dated)) entry('phone', p.value, p),
    for (final a in c.addresses.where(dated)) entry('address', a.summary, a),
    for (final u in c.urls.where(dated)) entry('url', u.value, u),
  ];

  return entries.isEmpty ? null : entries.join(';');
}

/// [c] with the dates from the xfield value [dates] applied to its entries.

Contact withBbdbDates(Contact c, String dates) {
  final found = <String, (DateTime?, DateTime?)>{};
  for (final entry in dates.split(';')) {
    final parts = entry.split('|');
    if (parts.length < 4) continue;

    // 20261206 gjw Dates are the last two parts, so a value that itself
    // contains a | is rejoined intact.

    final value = parts.sublist(1, parts.length - 2).join('|');
    found['${parts.first}|$value'] = (
      DateTime.tryParse(parts[parts.length - 2]),
      DateTime.tryParse(parts.last),
    );
  }

  List<ContactField> fields(String kind, List<ContactField> list) => [
        for (final f in list)
          if (found['$kind|${f.value}'] case (final s, final e))
            ContactField(label: f.label, value: f.value, start: s, end: e)
          else
            f,
      ];

  return c.copyWith(
    emails: fields('email', c.emails),
    phones: fields('phone', c.phones),
    urls: fields('url', c.urls),
    addresses: [
      for (final a in c.addresses)
        if (found['address|${a.summary}'] case (final s, final e))
          ContactAddress(
            label: a.label,
            street: a.street,
            city: a.city,
            state: a.state,
            postcode: a.postcode,
            country: a.country,
            start: s,
            end: e,
          )
        else
          a,
    ],
    updatedAt: c.updatedAt,
  );
}
