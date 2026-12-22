/// Note at start up that a previous Pod login has expired.
///
// Time-stamp: <Wednesday 2026-12-23 12:00:00 +1100 Graham Williams>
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

import 'package:material_ui/material_ui.dart';
import 'package:solidpod/solidpod.dart' show getWebId;

/// Whether this run of the app has already looked. The scaffold is pushed
/// over the login page again on each login and logout, and the note belongs
/// to start up only.

bool _checked = false;

/// Tell the user when a WebID is stored but its session is no longer valid.
///
/// [loggedIn] is what `isUserLoggedIn()` has just answered, passed in rather
/// than asked again since on macOS each asking can prompt for the keychain.
///
/// A stored WebID is not a session: `getWebId()` reports only that a WebID
/// sits in secure storage, while `isUserLoggedIn()` also requires an
/// unexpired access token. Once the token ages out RoloPod works from the
/// address books on this device, though the user was logged in the last time
/// it was used. That is worth interrupting for, as InnerPod and RadioPod do,
/// since the remedy is a deliberate act. Someone who never logged in has no
/// WebID and is never asked.

Future<void> noteExpiredSession(
  BuildContext context, {
  required bool loggedIn,
}) async {
  if (_checked) return;
  _checked = true;
  if (loggedIn) return;

  try {
    final webId = await getWebId();
    if (webId == null || webId.isEmpty) return;
  } on Object catch (e) {
    // An unanswerable question is not worth a dialog the user cannot act on.

    debugPrint('[RoloPod] could not check the Pod session: $e');
    return;
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.info_outline),
      title: const Text('Your Pod session has expired'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: const Text(
          'You were previously logged in to your Pod, but are not logged in '
          'now. RoloPod will use the address books held on this device until '
          'you log in again, when changes made here are merged into your '
          'Pod.\n\n'
          'Log in again from the profile menu to reconnect to your Pod.',
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
