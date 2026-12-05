/// ContactText — a plain text rendering of a contact for the clipboard.
///
// Time-stamp: <Thursday 2026-10-29 10:00:00 +1100 Graham Williams>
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

library;

import 'package:rolopod/models/contact.dart';
import 'package:rolopod/utils/field_period.dart';

/// The details of contact [c] as plain text, one item per line, suitable for
/// pasting into an email, message or another app. Empty fields are omitted.
/// Emails, phones, addresses and URLs are listed most recent first, as on the
/// contact card, with any From/To dates alongside the label.

String contactAsText(Contact c) {
  String labelled(String label, String value, Dated d) {
    final notes = [label, periodText(d.start, d.end) ?? '']
        .where((n) => n.isNotEmpty)
        .join(', ');

    return notes.isEmpty ? value : '$value ($notes)';
  }

  final b = c.birthday;

  return [
    c.name,
    [c.jobTitle, c.organisation].whereType<String>().join(', '),
    for (final e in byRecency(c.emails)) labelled(e.label, e.value, e),
    for (final p in byRecency(c.phones)) labelled(p.label, p.value, p),
    for (final a in byRecency(c.addresses)) labelled(a.label, a.summary, a),
    for (final u in byRecency(c.urls)) labelled(u.label, u.value, u),
    if (b != null) 'Birthday: ${formatDay(b)}',
    if (c.notes != null && c.notes!.trim().isNotEmpty) '\n${c.notes!.trim()}',
  ].where((line) => line.trim().isNotEmpty).join('\n');
}
