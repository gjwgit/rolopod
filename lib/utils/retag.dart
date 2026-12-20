/// Retag — replace or remove a tag in a list of tags.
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

/// The [tags] with [from] replaced by [to] in place, or removed when [to] is
/// null. When [to] is already present the two merge, so the result never
/// lists a tag twice.

List<String> retag(List<String> tags, String from, String? to) =>
    tags.map((t) => t == from ? to : t).whereType<String>().toSet().toList();
