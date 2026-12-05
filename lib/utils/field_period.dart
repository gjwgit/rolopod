/// FieldPeriod — date display, and the ordering of the dates an email,
/// phone, address or URL was in use.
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

library;

import 'package:intl/intl.dart';

import 'package:rolopod/models/contact.dart';

/// A date for display with the month named, e.g. 7 Mar 1980.

String formatDay(DateTime d) => DateFormat('d MMM yyyy').format(d);

/// A date and time for display, e.g. 7 Mar 1980 09:05.

String formatTimestamp(DateTime d) => DateFormat('d MMM yyyy HH:mm').format(d);

/// A date as YYYY-MM-DD, for the vCard and BBDB files.

String isoDay(DateTime d) => d.toIso8601String().substring(0, 10);

/// The period from [start] to [end] for display, or null when neither is set.

String? periodText(DateTime? start, DateTime? end) {
  if (start == null && end == null) return null;
  if (end == null) return 'Since ${formatDay(start!)}';
  if (start == null) return 'Until ${formatDay(end)}';

  return '${formatDay(start)} – ${formatDay(end)}';
}

/// [items] ordered from most recent to oldest.
///
/// Entries rank by end date, then by start date. A missing end date is
/// treated as the latest (the entry is still current) and a missing start
/// date as the oldest. Ties keep their stored order, so entries without
/// dates stay as they were entered.

List<T> byRecency<T extends Dated>(List<T> items) {
  final latest = DateTime(9999);
  final oldest = DateTime(0);
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final byEnd = (b.$2.end ?? latest).compareTo(a.$2.end ?? latest);
      if (byEnd != 0) return byEnd;
      final byStart = (b.$2.start ?? oldest).compareTo(a.$2.start ?? oldest);

      return byStart != 0 ? byStart : a.$1.compareTo(b.$1);
    });

  return [for (final (_, item) in indexed) item];
}
