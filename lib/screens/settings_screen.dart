/// SettingsScreen — manage address books, sharing and preferences.
///
// Time-stamp: <Tuesday 2026-03-24 08:17:30 +1100 Graham Williams>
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
import 'package:solidui/solidui.dart';

import 'package:rolopod/constants/app.dart';
import 'package:rolopod/models/address_book.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/widgets/map_provider_setting.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Address Books',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Gap(16),
            ...provider.books.map((book) => _BookTile(book: book)),
            const Gap(8),
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('New address book'),
              onPressed: () => _newBook(context, provider),
            ),
            const Gap(32),
            Text(
              'Address Lookup',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Gap(8),
            Text(
              'The map service opened when you tap an address on a contact '
              'card. This is a device preference and is not stored on your '
              'Pod.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const Gap(16),
            const MapProviderSetting(),
            const Gap(32),
            Text(
              'Shared With Me',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Gap(8),
            Text(
              'Address books that other Pod owners have shared with you are '
              'listed above with the owner in brackets, and appear among '
              'your contacts. They are read-only. A new share shows up the '
              'next time you refresh from your Pod.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const Gap(16),
            OutlinedButton.icon(
              icon: const Icon(Icons.folder_shared_outlined),
              label: const Text('View shared resources'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  // 20261220 gjw solidui's default app bar goes back with
                  // pushAndRemoveUntil, clearing the whole stack and leaving
                  // the child as the only route, so its Return then popped to
                  // a black screen. A plain AppBar's back button just pops.

                  builder: (_) => SharedResourcesUi(
                    customAppBar: AppBar(title: const Text('Shared With Me')),
                    child: const _ReturnPage(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _newBook(BuildContext context, AppProvider provider) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('New address book'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                provider.addBook(
                  AddressBook(
                    name: name,
                    podPath: '$podBooksPath/$name.ttl',
                    ownerWebId: '',
                  ),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

// ── Book tile with sharing actions ────────────────────────────────────────────

class _BookTile extends StatelessWidget {
  final AddressBook book;

  const _BookTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final onPod = context.watch<AppProvider>().onPod;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          book.isSharedWithMe ? Icons.folder_shared : Icons.folder_outlined,
          color: cs.primary,
        ),
        title: Text(book.name),
        subtitle: Text(
          book.isSharedWithMe
              ? 'Shared with you, read-only'
              : book.sharedWith.isEmpty
                  ? 'Private'
                  : 'Shared with ${book.sharedWith.length} '
                      '${book.sharedWith.length == 1 ? 'person' : 'people'}',
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
        ),
        // Only show sharing actions for books the user owns.
        trailing: book.isSharedWithMe
            ? null
            : MarkdownTooltip(
                message: onPod
                    ? '''

**Share**

Share this address book with other Pod owners by their WebID. They see
it, read-only, in their own RoloPod.

'''
                    : '''

**Share**

Your contacts are on this device. Log in to your Pod, from the status bar,
to move them there, and then you can share them with other Pod owners.

''',
                child: IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: onPod ? () => _manageSharing(context, book) : null,
                ),
              ),
      ),
    );
  }
}

Future<void> _manageSharing(BuildContext context, AddressBook book) async {
  final provider = context.read<AppProvider>();
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => GrantPermissionUi(
        resourceNames: ['${book.name}.ttl'],
        child: const _ReturnPage(),
      ),
    ),
  );

  // 20261220 gjw Update the subtitle with any shares granted or revoked.

  await provider.refreshSharedWith(book.name);
}

// ── Simple back-navigation page used as child of solidpod UI widgets ──────────

class _ReturnPage extends StatelessWidget {
  const _ReturnPage();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text(appName)),
        body: Center(
          child: FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Return to Settings'),
          ),
        ),
      );
}
