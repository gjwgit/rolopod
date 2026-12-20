/// Shared book names — identify and name address books shared from other Pods.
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

/// Whether [url] is a RoloPod address book file in someone's Pod: a `.ttl`
/// under `rolopod/data/`, other than the book index.

bool isSharedBookUrl(String url) {
  final segs = Uri.parse(url).pathSegments;
  final i = segs.indexOf('rolopod');
  return i >= 0 &&
      i + 3 == segs.length &&
      segs[i + 1] == 'data' &&
      segs.last.endsWith('.ttl') &&
      segs.last != 'index.ttl';
}

/// A short name for the owner of [webId]: the Pod name before `/profile/`
/// (`https://pods.example/alice/profile/card#me` → `alice`), or else the
/// first label of the host (`https://alice.example/profile/card#me`).

String webIdOwnerName(String webId) {
  final uri = Uri.parse(webId);
  final i = uri.pathSegments.indexOf('profile');
  return i > 0 ? uri.pathSegments[i - 1] : uri.host.split('.').first;
}

/// The name a book shared from [url] by [ownerWebId] is listed under, e.g.
/// `Work (alice)`. The owner keeps it distinct from the user's own books,
/// which are keyed by name alone.

String sharedBookName(String url, String ownerWebId) {
  final file = Uri.decodeComponent(Uri.parse(url).pathSegments.last);
  return '${file.substring(0, file.length - 4)} (${webIdOwnerName(ownerWebId)})';
}
