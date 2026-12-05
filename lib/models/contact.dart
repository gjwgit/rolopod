/// Contact — the core data model for a single address book entry.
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

import 'package:uuid/uuid.dart';

/// Sentinel so [Contact.copyWith] can distinguish "not provided" from `null`.
const _unset = _Unset();

class _Unset {
  const _Unset();
}

/// A single contact entry across all address book formats.
class Contact {
  /// Unique identifier (UUID).
  final String id;

  /// Which address book this contact belongs to.
  final String bookName;

  // ── Name ──────────────────────────────────────────────────────────────────
  final String? firstName;
  final String? lastName;
  final String? displayName;
  final String? nickname;

  // ── Organisation ──────────────────────────────────────────────────────────
  final String? organisation;
  final String? jobTitle;

  // ── Contact details ───────────────────────────────────────────────────────
  final List<ContactField> emails;
  final List<ContactField> phones;
  final List<ContactAddress> addresses;
  final List<ContactField> urls;

  // ── Notes and tags ────────────────────────────────────────────────────────
  final String? notes;
  final List<String> tags;

  // ── Birthday ──────────────────────────────────────────────────────────────
  final DateTime? birthday;

  // ── Personal ──────────────────────────────────────────────────────────────
  final String? gender;
  final String? spouseName;
  final List<String> children;

  // ── Timestamps ────────────────────────────────────────────────────────────
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Contact({
    String? id,
    required this.bookName,
    this.firstName,
    this.lastName,
    this.displayName,
    this.nickname,
    this.organisation,
    this.jobTitle,
    this.emails = const [],
    this.phones = const [],
    this.addresses = const [],
    this.urls = const [],
    this.notes,
    this.tags = const [],
    this.birthday,
    this.gender,
    this.spouseName,
    this.children = const [],
    this.createdAt,
    this.updatedAt,
  }) : id = id ?? const Uuid().v4();

  /// The best available display name for this contact.
  String get name {
    if (displayName != null && displayName!.isNotEmpty) return displayName!;
    final parts = [firstName, lastName].whereType<String>().join(' ').trim();
    if (parts.isNotEmpty) return parts;
    if (nickname != null && nickname!.isNotEmpty) return nickname!;
    if (organisation != null && organisation!.isNotEmpty) return organisation!;
    if (emails.isNotEmpty) return emails.first.value;
    return '(No name)';
  }

  /// Initials for avatar display (up to 2 characters).
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.length >= 2) {
      return '${words.first[0]}${words.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  /// Primary email address, if any.
  String? get primaryEmail => emails.isEmpty ? null : emails.first.value;

  /// Primary phone number, if any.
  String? get primaryPhone => phones.isEmpty ? null : phones.first.value;

  Contact copyWith({
    String? bookName,
    Object? firstName = _unset,
    Object? lastName = _unset,
    Object? displayName = _unset,
    Object? nickname = _unset,
    Object? organisation = _unset,
    Object? jobTitle = _unset,
    List<ContactField>? emails,
    List<ContactField>? phones,
    List<ContactAddress>? addresses,
    List<ContactField>? urls,
    Object? notes = _unset,
    List<String>? tags,
    Object? birthday = _unset,
    Object? gender = _unset,
    Object? spouseName = _unset,
    List<String>? children,
    DateTime? updatedAt,
  }) =>
      Contact(
        id: id,
        bookName: bookName ?? this.bookName,
        firstName: firstName == _unset ? this.firstName : firstName as String?,
        lastName: lastName == _unset ? this.lastName : lastName as String?,
        displayName:
            displayName == _unset ? this.displayName : displayName as String?,
        nickname: nickname == _unset ? this.nickname : nickname as String?,
        organisation: organisation == _unset
            ? this.organisation
            : organisation as String?,
        jobTitle: jobTitle == _unset ? this.jobTitle : jobTitle as String?,
        emails: emails ?? this.emails,
        phones: phones ?? this.phones,
        addresses: addresses ?? this.addresses,
        urls: urls ?? this.urls,
        notes: notes == _unset ? this.notes : notes as String?,
        tags: tags ?? this.tags,
        birthday: birthday == _unset ? this.birthday : birthday as DateTime?,
        gender: gender == _unset ? this.gender : gender as String?,
        spouseName:
            spouseName == _unset ? this.spouseName : spouseName as String?,
        children: children ?? this.children,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookName': bookName,
        'firstName': firstName,
        'lastName': lastName,
        'displayName': displayName,
        'nickname': nickname,
        'organisation': organisation,
        'jobTitle': jobTitle,
        'emails': emails.map((e) => e.toJson()).toList(),
        'phones': phones.map((p) => p.toJson()).toList(),
        'addresses': addresses.map((a) => a.toJson()).toList(),
        'urls': urls.map((u) => u.toJson()).toList(),
        'notes': notes,
        'tags': tags,
        'birthday': birthday?.toIso8601String(),
        'gender': gender,
        'spouseName': spouseName,
        'children': children,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Contact.fromJson(Map<String, dynamic> j) => Contact(
        id: j['id'] as String?,
        bookName: j['bookName'] as String? ?? 'Personal',
        firstName: j['firstName'] as String?,
        lastName: j['lastName'] as String?,
        displayName: j['displayName'] as String?,
        nickname: j['nickname'] as String?,
        organisation: j['organisation'] as String?,
        jobTitle: j['jobTitle'] as String?,
        emails: (j['emails'] as List? ?? [])
            .map((e) => ContactField.fromJson(e as Map<String, dynamic>))
            .toList(),
        phones: (j['phones'] as List? ?? [])
            .map((e) => ContactField.fromJson(e as Map<String, dynamic>))
            .toList(),
        addresses: (j['addresses'] as List? ?? [])
            .map((e) => ContactAddress.fromJson(e as Map<String, dynamic>))
            .toList(),
        urls: (j['urls'] as List? ?? [])
            .map((e) => ContactField.fromJson(e as Map<String, dynamic>))
            .toList(),
        notes: j['notes'] as String?,
        tags: List<String>.from(j['tags'] as List? ?? []),
        birthday: j['birthday'] != null
            ? DateTime.tryParse(j['birthday'] as String)
            : null,
        gender: j['gender'] as String?,
        spouseName: j['spouseName'] as String?,
        children: List<String>.from(j['children'] as List? ?? []),
        createdAt: j['createdAt'] != null
            ? DateTime.tryParse(j['createdAt'] as String)
            : null,
        updatedAt: j['updatedAt'] != null
            ? DateTime.tryParse(j['updatedAt'] as String)
            : null,
      );
}

/// An entry that may record when it came into and went out of use.
abstract interface class Dated {
  DateTime? get start;
  DateTime? get end;
}

/// A labelled string field (e.g. "work" email, "mobile" phone).
class ContactField implements Dated {
  final String label;
  final String value;

  /// When the field came into use and stopped being used, both optional.
  @override
  final DateTime? start;
  @override
  final DateTime? end;

  const ContactField({
    required this.label,
    required this.value,
    this.start,
    this.end,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
        if (start != null) 'start': start!.toIso8601String(),
        if (end != null) 'end': end!.toIso8601String(),
      };

  factory ContactField.fromJson(Map<String, dynamic> j) => ContactField(
        label: j['label'] as String? ?? '',
        value: j['value'] as String? ?? '',
        start: _date(j['start']),
        end: _date(j['end']),
      );
}

/// Parse an optional ISO 8601 date from JSON.

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

/// A structured postal address.
class ContactAddress implements Dated {
  final String label;
  final String? street;
  final String? city;
  final String? state;
  final String? postcode;
  final String? country;

  /// When the contact moved in and moved out, both optional.
  @override
  final DateTime? start;
  @override
  final DateTime? end;

  const ContactAddress({
    required this.label,
    this.street,
    this.city,
    this.state,
    this.postcode,
    this.country,
    this.start,
    this.end,
  });

  /// Single-line summary for display.
  String get summary {
    return [street, city, state, postcode, country]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(', ');
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'street': street,
        'city': city,
        'state': state,
        'postcode': postcode,
        'country': country,
        if (start != null) 'start': start!.toIso8601String(),
        if (end != null) 'end': end!.toIso8601String(),
      };

  factory ContactAddress.fromJson(Map<String, dynamic> j) => ContactAddress(
        label: j['label'] as String? ?? '',
        street: j['street'] as String?,
        city: j['city'] as String?,
        state: j['state'] as String?,
        postcode: j['postcode'] as String?,
        country: j['country'] as String?,
        start: _date(j['start']),
        end: _date(j['end']),
      );
}
