/// TagsScreen — contacts listed under each tag heading.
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

import 'package:gap/gap.dart';
import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:rolopod/pages/contact_detail.dart';
import 'package:rolopod/screens/tag_actions.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/utils/contacts_by_tag.dart';
import 'package:rolopod/widgets/contact_tile.dart';

class TagsScreen extends StatelessWidget {
  const TagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // 20261220 gjw Ignore the Contacts search box, as the birthday calendar
    // does: there is no search box here to show that a filter is active.

    final groups = contactsByTag(provider.visibleContactsUnfiltered);

    if (groups.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.label_outline,
              size: 64,
              color: cs.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const Gap(16),
            Text(
              'No tagged contacts',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        for (final MapEntry(key: tag, value: contacts) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                Icon(Icons.label_outline, size: 18, color: cs.primary),
                const Gap(8),
                Text(
                  tag,
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(8),
                Text(
                  '(${contacts.length})',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                ),
                const Spacer(),
                MarkdownTooltip(
                  message: '''

**Rename Tag**

Rename this tag on every contact that has it. If the new name is
already a tag, the two are merged.

''',
                  child: IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: () => showRenameTag(context, tag),
                  ),
                ),
                MarkdownTooltip(
                  message: '''

**Delete Tag**

Remove this tag from every contact that has it. The contacts
themselves are kept.

''',
                  child: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () => showDeleteTag(context, tag),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final c in contacts)
            ContactTile(
              contact: c,
              showBook: provider.books.length > 1,
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => ContactDetail(contact: c),
              ),
            ),
        ],
      ],
    );
  }
}
