/// TagActions — rename or delete a tag on every contact that carries it.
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

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:solidui/solidui.dart';

import 'package:rolopod/screens/rename_tag_dialog.dart';
import 'package:rolopod/services/app_provider.dart';

/// Ask for a new name for [tag] and rename it on every contact.

Future<void> showRenameTag(BuildContext context, String tag) async {
  final to = await showDialog<String>(
    context: context,
    builder: (_) => RenameTagDialog(
      tag: tag,
      existing: context.read<AppProvider>().allTags,
    ),
  );
  if (to == null || !context.mounted) return;
  await _replaceTag(context, tag, to, 'Renamed "$tag" to "$to"');
}

/// Confirm, then remove [tag] from every contact that carries it.

Future<void> showDeleteTag(BuildContext context, String tag) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete "$tag"?'),
      content: Text(
        'The tag "$tag" will be removed from every contact that has it. '
        'The contacts themselves are kept.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  await _replaceTag(context, tag, null, 'Deleted "$tag"');
}

// Apply the change in memory, save each changed book to the Pod and confirm
// with a SnackBar saying how many contacts were changed.

Future<void> _replaceTag(
  BuildContext context,
  String from,
  String? to,
  String done,
) async {
  final provider = context.read<AppProvider>();
  final changed = provider.replaceTag(from, to);

  // 20261220 gjw Awaited and reported per book, so a failed write is seen
  // rather than leaving the Pod with the old tag unnoticed.

  for (final book in changed.keys) {
    final error = await provider.saveBookToPod(book);
    SolidWriteFailures.reportIfFailed(error, during: 'updating the tag');
  }
  if (!context.mounted) return;
  final n = changed.values.fold(0, (a, b) => a + b);
  showPositiveSnackBar(context, '$done on $n contact${n == 1 ? '' : 's'}.');
}
