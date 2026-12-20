/// Shared books — load address books other Pod owners have shared with us.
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

import 'package:solidpod/solidpod.dart';

import 'package:rolopod/models/address_book.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/services/pod_service.dart';
import 'package:rolopod/utils/shared_book_name.dart';

/// Load every RoloPod address book currently shared with the user, each with
/// its contacts.
///
/// Shares are found in the user's permission log, which solidpod appends to
/// when another Pod owner grants access, keeping the latest entry per
/// resource, so a revoked share drops out. A book that cannot be read (access
/// since withdrawn, or the owner deleted it) is skipped, not reported.

Future<Map<AddressBook, List<Contact>>> loadSharedBooks() async {
  final result = <AddressBook, List<Contact>>{};
  final Map<dynamic, dynamic> shares;
  try {
    shares = await sharedResources() as Map? ?? {};
  } catch (e) {
    // No permission log yet: nothing has ever been shared with this user.

    debugPrint('[SharedBooks] No shared resources: $e');
    return result;
  }

  for (final entry in shares.entries) {
    final url = entry.key as String;
    final info = entry.value as Map;
    final granted = info[PermissionLogLiteral.type] == 'grant' &&
        '${info[PermissionLogLiteral.permissions]}'.contains('read');
    if (!granted || !isSharedBookUrl(url)) continue;

    final json = await PodService.loadSharedBook(url);
    if (json == null) continue;
    final owner = info[PermissionLogLiteral.owner] as String;
    final name = sharedBookName(url, owner);
    try {
      result[AddressBook(
        name: name,
        podPath: url,
        ownerWebId: owner,
        isSharedWithMe: true,
      )] = (jsonDecode(json) as List)
          .map((j) => Contact.fromJson(j as Map<String, dynamic>))
          .map((c) => c.copyWith(bookName: name))
          .toList();
    } catch (e, st) {
      debugPrint('[SharedBooks] parse error for $url: $e\n$st');
    }
  }
  return result;
}
