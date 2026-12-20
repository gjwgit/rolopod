/// LocalStore — the address books held on this device until a Pod is in use.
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

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:rolopod/models/contact.dart';

/// The user's own address books, each with its contacts, kept in
/// SharedPreferences on this device.
///
/// RoloPod opens straight into the app with no login, and the contacts made
/// then live here. At the first Pod login they are merged into the Pod and
/// this copy is cleared, after which the Pod is the home for the contacts.
///
/// PRIVACY. The Pod copy is encrypted; this one is plain JSON in the app's
/// private storage, readable by anything with access to the unlocked device.
/// It never leaves the device.

class LocalStore {
  LocalStore._();

  static const _booksKey = 'local_books';

  /// Write every book, keyed by name. Failures are logged, never thrown.

  static Future<void> save(Map<String, List<Contact>> books) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _booksKey,
        jsonEncode({
          for (final MapEntry(key: name, value: contacts) in books.entries)
            name: contacts.map((c) => c.toJson()).toList(),
        }),
      );
    } catch (e) {
      debugPrint('[LocalStore] save error: $e');
    }
  }

  /// Read every book, empty when there are none. Anything unparseable is
  /// treated as empty rather than refusing to start.

  static Future<Map<String, List<Contact>>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_booksKey);
      if (json == null || json.isEmpty) return {};

      return {
        for (final MapEntry(key: name, value: list)
            in (jsonDecode(json) as Map<String, dynamic>).entries)
          name: (list as List)
              .map((j) => Contact.fromJson(j as Map<String, dynamic>))
              .toList(),
      };
    } catch (e) {
      debugPrint('[LocalStore] load error, discarding: $e');

      return {};
    }
  }

  /// Forget the device copy, once it has been merged into the Pod.

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_booksKey);
  }
}
