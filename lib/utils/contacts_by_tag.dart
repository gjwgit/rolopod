/// ContactsByTag — group contacts under each of their tags.
///
// Time-stamp: <Sunday 2026-12-20 10:00:00 +1100 Graham Williams>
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

/// The [contacts] grouped by tag, with the tags in case-insensitive
/// alphabetical order. A contact appears under every tag it carries, once
/// per tag, keeping the order of [contacts]. Untagged contacts are omitted.

Map<String, List<Contact>> contactsByTag(List<Contact> contacts) {
  final groups = <String, List<Contact>>{};
  for (final c in contacts) {
    for (final tag in c.tags.toSet()) {
      groups.putIfAbsent(tag, () => []).add(c);
    }
  }
  final tags = groups.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return {for (final t in tags) t: groups[t]!};
}
