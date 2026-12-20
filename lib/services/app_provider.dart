/// AppProvider — central state management for RoloPod.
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

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:rolopod/constants/app.dart';
import 'package:rolopod/models/address_book.dart';
import 'package:rolopod/models/contact.dart';
import 'package:rolopod/models/duplicate_detector.dart';
import 'package:rolopod/services/local_store.dart';
import 'package:rolopod/services/pod_service.dart';
import 'package:rolopod/services/shared_books.dart';
import 'package:rolopod/utils/merge_local_books.dart';
import 'package:rolopod/utils/retag.dart';

enum AppState { idle, loading, loaded, error }

/// Phases of app startup, used to show phase-aware busy feedback while the Pod
/// is unlocked (security key) and the address books are loaded.
enum StartupPhase { idle, unlocking, loading, ready }

class AppProvider extends ChangeNotifier {
  AppState _state = AppState.idle;
  String? _errorMessage;

  // Startup progress, so the UI can show phase-aware busy feedback while the
  // Pod is unlocked (security key) and the address books are loaded.
  StartupPhase _startupPhase = StartupPhase.idle;

  // 20261221 gjw Where the books live: on this device until a Pod login,
  // then on the Pod. Set by AppScaffold once the login and security key are
  // settled, so nothing is read from or written to a Pod we cannot decrypt.

  bool _onPod = false;

  /// All address books (owned + shared with me).
  final List<AddressBook> _books = [];

  /// All loaded contacts, keyed by book name.
  final Map<String, List<Contact>> _contactsByBook = {};

  /// Current regex search pattern.
  String _searchPattern = '';

  AppProvider() {
    // Ensure the default Personal book always exists.
    _books.add(
      AddressBook(
        name: defaultBookName,
        podPath: '$podBooksPath/$defaultBookName.json',
        ownerWebId: '',
      ),
    );
  }

  AppState get state => _state;
  String? get errorMessage => _errorMessage;
  List<AddressBook> get books => List.unmodifiable(_books);
  String get searchPattern => _searchPattern;

  /// The user's own books: the ones that can be edited, imported into and
  /// saved. Books shared with the user are read-only.
  List<AddressBook> get ownBooks =>
      _books.where((b) => !b.isSharedWithMe).toList();

  /// Whether [bookName] was shared with the user by someone else, and so
  /// cannot be changed or saved.
  bool isReadOnly(String bookName) =>
      _books.any((b) => b.name == bookName && b.isSharedWithMe);

  StartupPhase get startupPhase => _startupPhase;

  /// True when books are read from and written to the Pod, false while they
  /// are kept on this device ([LocalStore]).
  bool get onPod => _onPod;

  void setOnPod(bool onPod) => _onPod = onPod;

  /// True while unlocking the Pod or loading data at startup.
  bool get isStartingUp =>
      _startupPhase == StartupPhase.unlocking ||
      _startupPhase == StartupPhase.loading;

  void setStartupPhase(StartupPhase phase) {
    _startupPhase = phase;
    notifyListeners();
  }

  /// Number of contacts in [bookName] (0 if the book is unknown).
  int contactCountForBook(String bookName) =>
      _contactsByBook[bookName]?.length ?? 0;

  /// Contacts from all currently visible books, sorted by name.
  /// Contacts from all visible books, without applying the Contacts-screen
  /// search pattern. Use this where the search box should not affect the view
  /// (e.g. the birthday calendar).
  List<Contact> get visibleContactsUnfiltered {
    final visible = _books.where((b) => b.isVisible).map((b) => b.name).toSet();
    return _contactsByBook.entries
        .where((e) => visible.contains(e.key))
        .expand((e) => e.value)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<Contact> get visibleContacts {
    final all = visibleContactsUnfiltered;

    if (_searchPattern.isEmpty) return all;

    try {
      final re = RegExp(_searchPattern, caseSensitive: false);
      return all.where((c) => _matchesSearch(c, re)).toList();
    } catch (_) {
      // Invalid regex — return unfiltered.
      return all;
    }
  }

  /// All unique tags across every contact in all books, sorted.
  List<String> get allTags => _contactsByBook.values
      .expand((contacts) => contacts)
      .expand((c) => c.tags)
      .toSet()
      .toList()
    ..sort();

  /// The primary (default) address book.
  AddressBook? get primaryBook => _books.isEmpty
      ? null
      : _books.firstWhere(
          (b) => b.name == defaultBookName,
          orElse: () => _books.first,
        );

  void setSearchPattern(String pattern) {
    _searchPattern = pattern;
    notifyListeners();
  }

  void toggleBookVisibility(String bookName) {
    final book = _books.firstWhere((b) => b.name == bookName);
    book.isVisible = !book.isVisible;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── Contact CRUD ───────────────────────────────────────────────────────────

  /// Find a contact by id across all books, or null if not found.
  Contact? findContactById(String id) {
    for (final list in _contactsByBook.values) {
      for (final c in list) {
        if (c.id == id) return c;
      }
    }
    return null;
  }

  /// Find the first contact whose name fuzzy-matches [name], or null.
  Contact? findContactByName(String name) {
    final needle = name.trim().toLowerCase();
    if (needle.isEmpty) return null;
    // Exact match first.
    for (final list in _contactsByBook.values) {
      for (final c in list) {
        if (c.name.toLowerCase() == needle) return c;
      }
    }
    // Partial match fallback.
    for (final list in _contactsByBook.values) {
      for (final c in list) {
        if (c.name.toLowerCase().contains(needle) ||
            needle.contains(c.name.toLowerCase())) {
          return c;
        }
      }
    }
    return null;
  }

  /// Add or update a contact.
  Future<void> upsertContact(Contact contact) async {
    // Safety net: if this book has no contacts in memory yet (e.g. it was
    // never loaded, or state was reset), pull it from the Pod first so we are
    // appending to the full list rather than starting a new one-entry list
    // that would later overwrite everything on the Pod.
    if (_onPod && (_contactsByBook[contact.bookName] ?? const []).isEmpty) {
      try {
        final json = await PodService.loadBook(contact.bookName);
        if (json != null) {
          final list = jsonDecode(json) as List;
          _contactsByBook[contact.bookName] = list
              .map((j) => Contact.fromJson(j as Map<String, dynamic>))
              .toList();
        }
      } catch (e, st) {
        debugPrint('[AppProvider] upsert preload error: $e\n$st');
      }
    }

    final list = _contactsByBook.putIfAbsent(contact.bookName, () => []);
    final idx = list.indexWhere((c) => c.id == contact.id);
    if (idx >= 0) {
      list[idx] = contact;
    } else {
      list.add(contact);
    }
    notifyListeners();
  }

  /// Delete a contact by id.
  void deleteContact(String id) {
    for (final list in _contactsByBook.values) {
      list.removeWhere((c) => c.id == id);
    }
    notifyListeners();
  }

  /// Rename tag [from] to [to] on every contact in the user's own books,
  /// merging into [to] where a contact already has it, or remove [from] when
  /// [to] is null. Books shared with the user are left alone, as they are
  /// never saved back. Returns the number of contacts changed in each book,
  /// so the caller can save those books.
  Map<String, int> replaceTag(String from, String? to) {
    final shared = _books.where((b) => b.isSharedWithMe).map((b) => b.name);
    final changed = <String, int>{};
    for (final MapEntry(key: book, value: list) in _contactsByBook.entries) {
      if (shared.contains(book)) continue;
      for (var i = 0; i < list.length; i++) {
        if (!list[i].tags.contains(from)) continue;
        list[i] = list[i].copyWith(tags: retag(list[i].tags, from, to));
        changed.update(book, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    notifyListeners();
    return changed;
  }

  // ── Import ─────────────────────────────────────────────────────────────────

  /// Import a list of contacts into a named book.
  void importContacts(List<Contact> contacts, {required String bookName}) {
    // Ensure the book exists in the list so it appears in the UI.
    if (!_books.any((b) => b.name == bookName)) {
      _books.add(
        AddressBook(
          name: bookName,
          podPath: '$podBooksPath/$bookName.json',
          ownerWebId: '',
        ),
      );
    }
    final list = _contactsByBook.putIfAbsent(bookName, () => []);
    list.addAll(contacts);
    debugPrint(
      '[AppProvider] Imported ${contacts.length} contacts into $bookName',
    );
    notifyListeners();
  }

  // ── Address books ──────────────────────────────────────────────────────────

  void addBook(AddressBook book) {
    if (!_books.any((b) => b.name == book.name)) {
      _books.add(book);
      notifyListeners();
    }
  }

  /// Re-read who [bookName] is shared with, after the user changes it.
  Future<void> refreshSharedWith(String bookName) async {
    final book = _books.firstWhere((b) => b.name == bookName);
    book.sharedWith = await PodService.bookRecipients(bookName);
    notifyListeners();
  }

  // ── Duplicates ─────────────────────────────────────────────────────────────

  /// Find fuzzy-name duplicates across all visible contacts in the user's
  /// own books. A merge deletes both halves, which a shared book cannot do.
  List<DuplicatePair> scanForDuplicates() {
    return findDuplicates(
      visibleContacts.where((c) => !isReadOnly(c.bookName)).toList(),
    );
  }

  /// Merge a duplicate pair — keeps [primary], deletes [secondary].
  Future<void> mergeDuplicates(
    DuplicatePair pair, {
    required String targetBook,
  }) async {
    final merged = mergeContacts(pair.a, pair.b, bookName: targetBook);
    deleteContact(pair.a.id);
    deleteContact(pair.b.id);
    // Awaited. Deleting both halves can empty the book, and upsertContact
    // then reloads it from the Pod before appending, so it suspends. Left
    // unawaited the caller would serialise the still-empty list and write
    // that over the top of the merged contact.
    await upsertContact(merged);
  }

  // ── Pod save / load ────────────────────────────────────────────────────────

  /// Save [bookName] contacts to the pod.
  ///
  /// Returns null on success, or an error message on failure.
  Future<String?> saveBookToPod(String bookName) async {
    // 20261220 gjw A shared book lives in its owner's Pod. Saving it would
    // write a stray copy into the user's own Pod under the shared name.

    if (isReadOnly(bookName)) {
      return '"$bookName" is shared with you and is read-only.';
    }

    // 20261221 gjw Off the Pod every book goes to the device at once, so a
    // new empty book is kept too. LocalStore logs rather than throws.

    if (!_onPod) {
      await LocalStore.save({
        for (final b in ownBooks) b.name: _contactsByBook[b.name] ?? [],
      });
      return null;
    }
    final json = serialiseBook(bookName);
    final error = await PodService.saveBook(bookName, json);
    if (error != null) {
      _errorMessage = 'Failed to save "$bookName": $error';
      _state = AppState.error;
      notifyListeners();
    }
    return error;
  }

  /// The user's own book [name] as already listed (keeping its visibility),
  /// or a new one.
  AddressBook _ownBook(String name) =>
      ownBooks.where((b) => b.name == name).firstOrNull ??
      AddressBook(
        name: name,
        podPath: '$podBooksPath/$name.ttl',
        ownerWebId: '',
      );

  /// Load the books from wherever they live ([onPod]). Off the Pod they come
  /// from this device. On the Pod, books kept on the device before the login
  /// are merged in and saved, then cleared from the device: see [_mergeLocal].
  Future<void> loadAllBooksFromPod() async {
    if (!_onPod) {
      final local = await LocalStore.load();
      final names = {...local.keys, defaultBookName}.toList()..sort();
      final books = names.map(_ownBook).toList();
      _books
        ..clear()
        ..addAll(books);
      _contactsByBook
        ..clear()
        ..addAll(local);
      _state = AppState.loaded;
      notifyListeners();
      return;
    }

    // Remember the books we already knew about so a stale or incomplete
    // index.ttl on the Pod cannot make existing books disappear mid-session.
    // Shared books are reloaded from their owners below, not from here.

    final knownNames =
        _books.where((b) => !b.isSharedWithMe).map((b) => b.name).toSet();

    _state = AppState.loading;
    notifyListeners();

    try {
      final bookNames = await PodService.listBooks();

      // 20261221 gjw Only a Pod that answered for the index and every book
      // takes the device books. A failed read leaves them on the device for
      // the next load, rather than saving them over data that was not seen.

      var podReadOk = bookNames != null;

      // Merge the index with any books we already had loaded, plus Personal.
      final nameSet = <String>{
        ...?bookNames,
        ...knownNames,
        defaultBookName,
      };
      final orderedNames = nameSet.toList()..sort();

      // Load everything into a temporary map first. We only replace the live
      // in-memory data once the whole reload has succeeded, so a partial or
      // failed reload can never leave the app showing fewer contacts than it
      // already had.
      final loaded = <String, List<Contact>>{};
      final loadedBooks = <AddressBook>[];

      for (final name in orderedNames) {
        // Preserve the existing book (and its visibility) if we have it.
        loadedBooks.add(
          _ownBook(name)..sharedWith = await PodService.bookRecipients(name),
        );
        final json = await PodService.loadBook(name);
        if (json != null) {
          try {
            final list = jsonDecode(json) as List;
            loaded[name] = list
                .map((j) => Contact.fromJson(j as Map<String, dynamic>))
                .toList();
          } catch (e, st) {
            podReadOk = false;
            debugPrint('[AppProvider] parse error for "$name": $e\n$st');
            // Keep any previously held contacts for this book on parse error.
            if (_contactsByBook[name] != null) {
              loaded[name] = List<Contact>.from(_contactsByBook[name]!);
            }
          }
        } else {
          // No data returned (e.g. transient miss) — keep what we had.
          podReadOk = false;
          if (_contactsByBook[name] != null) {
            loaded[name] = List<Contact>.from(_contactsByBook[name]!);
          }
        }
      }

      // Books shared with the user, read from their owners' Pods. Keep the
      // visibility the user chose for any already listed.

      for (final MapEntry(key: book, value: contacts)
          in (await loadSharedBooks()).entries) {
        final prior = _books.where((b) => b.name == book.name).firstOrNull;
        loadedBooks.add(book..isVisible = prior?.isVisible ?? true);
        loaded[book.name] = contacts;
      }

      // Commit the freshly loaded data atomically.
      _contactsByBook
        ..clear()
        ..addAll(loaded);
      _books
        ..clear()
        ..addAll(loadedBooks);
      if (!_books.any((b) => b.name == defaultBookName)) {
        _books.add(
          AddressBook(
            name: defaultBookName,
            podPath: '$podBooksPath/$defaultBookName.json',
            ownerWebId: '',
          ),
        );
      }

      if (podReadOk) await _mergeLocal();
      _state = AppState.loaded;
    } catch (e, st) {
      debugPrint('[AppProvider] loadAllBooksFromPod error: $e\n$st');
      _errorMessage = 'Failed to load address books: $e';
      _state = AppState.error;
    }

    notifyListeners();
  }

  /// Add the books kept on this device to those just loaded from the Pod,
  /// save the books that changed, and clear the device copy, but only once
  /// every save has succeeded.
  Future<void> _mergeLocal() async {
    final local = await LocalStore.load();

    // A device book whose name matches a shared book stays on the device:
    // merging it would make it read-only.

    if (local.keys.any(isReadOnly)) return;
    final changed = mergeLocalBooks(_contactsByBook, local);
    for (final name in changed) {
      if (!_books.any((b) => b.name == name)) _books.add(_ownBook(name));
    }
    for (final name in changed) {
      if (await saveBookToPod(name) != null) return;
    }
    await LocalStore.clear();
  }

  /// A stable content signature of all in-memory contacts across every book,
  /// used to detect whether a reload from the Pod actually changed anything.
  /// Includes the book name with each book's serialised contacts, and is sorted
  /// so book/contact ordering alone is not reported as a change.
  String _contactsSignature() {
    final entries = _contactsByBook.keys.map((name) {
      final contacts = List<Contact>.from(_contactsByBook[name] ?? []);
      final items = contacts.map((c) => jsonEncode(c.toJson())).toList()
        ..sort();
      return '$name\u0002${items.join('\u0001')}';
    }).toList()
      ..sort();
    return entries.join('\u0003');
  }

  /// Reloads all address books from the Pod, replacing the in-memory data, and
  /// reports whether the Pod copy differed from what was held in memory.
  ///
  /// Returns true if the reload changed the data (the Pod was updated by
  /// another instance/app), false if the data was already up to date.
  ///
  /// Reusable "refresh from Pod" pattern: snapshot a signature, reload, compare.
  Future<bool> refreshFromPod() async {
    final before = _contactsSignature();
    await loadAllBooksFromPod();
    final after = _contactsSignature();
    return before != after;
  }

  /// Clear all in-memory state and restore the default Personal book.
  void reset() {
    _resetInMemoryState();
    _state = AppState.idle;
    _errorMessage = null;
    _searchPattern = '';
    notifyListeners();
  }

  /// Internal helper that wipes loaded contacts and books, leaving only the
  /// default Personal book placeholder.
  void _resetInMemoryState() {
    _contactsByBook.clear();
    _books
      ..clear()
      ..add(
        AddressBook(
          name: defaultBookName,
          podPath: '$podBooksPath/$defaultBookName.json',
          ownerWebId: '',
        ),
      );
  }

  /// Save all books to the pod (e.g. after import or edit).
  Future<void> saveAllBooksToPod() async {
    for (final book in _books) {
      if (!book.isSharedWithMe) await saveBookToPod(book.name);
    }
  }

  // ── Serialisation ──────────────────────────────────────────────────────────

  /// Serialise all contacts in [bookName] to JSON string.
  String serialiseBook(String bookName) {
    final contacts = _contactsByBook[bookName] ?? [];
    return jsonEncode(contacts.map((c) => c.toJson()).toList());
  }

  // ── Search helper ──────────────────────────────────────────────────────────

  bool _matchesSearch(Contact c, RegExp re) {
    // Support tag:foo syntax to filter by tag.
    final pattern = re.pattern;
    if (pattern.startsWith('tag:')) {
      final tag = pattern.substring(4).toLowerCase();
      return c.tags.any((t) => t.toLowerCase().contains(tag));
    }
    return re.hasMatch(c.name) ||
        re.hasMatch(c.organisation ?? '') ||
        c.emails.any((e) => re.hasMatch(e.value)) ||
        c.phones.any((p) => re.hasMatch(p.value)) ||
        c.tags.any((t) => re.hasMatch(t)) ||
        re.hasMatch(c.notes ?? '');
  }
}
