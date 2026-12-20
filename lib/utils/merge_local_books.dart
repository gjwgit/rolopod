/// Merge local books — fold the device's address books into the Pod's.
///
// Time-stamp: <Monday 2026-12-21 10:00:00 +1100 Graham Williams>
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

/// Add each book in [local] to the same-named book in [pod], skipping any
/// contact the Pod book already has (by id). A book the Pod lacks is
/// created. Returns the names of the books that changed, to be saved.

Set<String> mergeLocalBooks(
  Map<String, List<Contact>> pod,
  Map<String, List<Contact>> local,
) {
  final changed = <String>{};
  for (final MapEntry(key: name, value: contacts) in local.entries) {
    if (!pod.containsKey(name)) changed.add(name);
    final list = pod.putIfAbsent(name, () => []);
    final ids = {for (final c in list) c.id};
    final fresh = contacts.where((c) => ids.add(c.id)).toList();
    if (fresh.isEmpty) continue;
    list.addAll(fresh);
    changed.add(name);
  }
  return changed;
}
