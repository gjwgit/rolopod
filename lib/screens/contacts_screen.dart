/// ContactsScreen — main contact list with regex search and book filter.
///
// Time-stamp: <2026-03-22 Graham Williams>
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

import 'package:rolopod/constants/app.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/pages/contact_detail.dart';
import 'package:rolopod/pages/contact_edit.dart';
import 'package:rolopod/screens/contacts_pdf.dart';
import 'package:rolopod/services/app_provider.dart';
import 'package:rolopod/widgets/contact_tile.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _searchController = TextEditingController();
  bool _regexError = false;

  @override
  void initState() {
    super.initState();
    // Reflect any search filter still held by the provider so the box and the
    // active filter stay in sync when returning to this screen.
    final pattern = context.read<AppProvider>().searchPattern;
    if (pattern.isNotEmpty) _searchController.text = pattern;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String pattern, AppProvider provider) {
    setState(() {
      try {
        if (pattern.isNotEmpty) RegExp(pattern);
        _regexError = false;
      } catch (_) {
        _regexError = true;
      }
    });
    provider.setSearchPattern(pattern);
  }

  void _openContact(BuildContext context, Contact contact) {
    showDialog<void>(
      context: context,
      builder: (_) => ContactDetail(contact: contact),
    );
  }

  void _newContact(BuildContext context) {
    final provider = context.read<AppProvider>();
    final bookName = provider.primaryBook?.name ?? defaultBookName;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ContactEdit(
        contact: Contact(bookName: bookName),
        isNew: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cs = Theme.of(context).colorScheme;

    // ── Loading state ──────────────────────────────────────────────────────
    if (provider.state == AppState.loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const Gap(24),
            Text(
              'Loading address books…',
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 15,
              ),
            ),
          ],
        ),
      );
    }

    final contacts = provider.visibleContacts;

    return Column(
      children: [
        // ── Search bar ───────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => _onSearchChanged(v, provider),
            decoration: InputDecoration(
              hintText: 'Search (regex)…',
              prefixIcon: MarkdownTooltip(
                message: '**Regex Search**\n\n'
                    'Filter contacts using a regular expression.\n\n'
                    'Matches against name, organisation, email, phone, tags and notes. '
                    'Examples:\n'
                    '+ `smith` — all Smiths\n'
                    '+ `@gmail` — Gmail addresses\n'
                    '+ `^A` — names starting with A\n'
                    '+ `tag:anu` — contacts tagged *anu*',
                child: Icon(
                  Icons.search,
                  color: _regexError ? cs.error : null,
                ),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('', provider);
                      },
                    )
                  : null,
              errorText: _regexError ? 'Invalid regular expression' : null,
              border: const OutlineInputBorder(),
            ),
          ),
        ),

        // ── Book filter chips ────────────────────────────────────────────────
        if (provider.books.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: provider.books.map((book) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(book.name),
                    selected: book.isVisible,
                    onSelected: (_) => provider.toggleBookVisibility(book.name),
                  ),
                );
              }).toList(),
            ),
          ),

        // ── Contact count ────────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Text(
                '${contacts.length} contact${contacts.length == 1 ? '' : 's'}',
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              MarkdownTooltip(
                message: '**View PDF**\n\n'
                    'Display the currently listed contacts as a PDF. '
                    'From the preview you can save it to a file.',
                child: TextButton.icon(
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('View PDF'),
                  onPressed: contacts.isEmpty
                      ? null
                      : () => showContactsPdfPreview(context, contacts),
                ),
              ),
            ],
          ),
        ),

        // ── Contact list + add button ────────────────────────────────────────
        Expanded(
          child: Stack(
            children: [
              contacts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.contacts_outlined,
                            size: 64,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                          ),
                          const Gap(16),
                          Text(
                            provider.searchPattern.isEmpty
                                ? 'No contacts yet'
                                : 'No matches',
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                          const Gap(24),
                          FilledButton.icon(
                            icon: const Icon(Icons.person_add),
                            label: const Text('Add contact'),
                            onPressed: () => _newContact(context),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      // Extra bottom padding so the FAB never covers the last row.
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: contacts.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => ContactTile(
                        contact: contacts[i],
                        showBook: provider.books.length > 1,
                        onTap: () => _openContact(context, contacts[i]),
                      ),
                    ),

              // ── Floating add button ────────────────────────────────────
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton.extended(
                  onPressed: () => _newContact(context),
                  icon: const Icon(Icons.person_add),
                  label: const Text('New contact'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
