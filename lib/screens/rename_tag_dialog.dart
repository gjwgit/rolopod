/// RenameTagDialog — ask for a new name for a tag.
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

class RenameTagDialog extends StatefulWidget {
  /// The tag being renamed.
  final String tag;

  /// Every tag in use, to flag a rename that merges into an existing tag.
  final List<String> existing;

  const RenameTagDialog({super.key, required this.tag, required this.existing});

  @override
  State<RenameTagDialog> createState() => _RenameTagDialogState();
}

class _RenameTagDialogState extends State<RenameTagDialog> {
  late final _controller = TextEditingController(text: widget.tag)
    ..selection = TextSelection(baseOffset: 0, extentOffset: widget.tag.length);

  String get _name => _controller.text.trim();

  bool get _canRename => _name.isNotEmpty && _name != widget.tag;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _rename() {
    if (_canRename) Navigator.of(context).pop(_name);
  }

  @override
  Widget build(BuildContext context) {
    final merges = _canRename && widget.existing.contains(_name);

    return AlertDialog(
      title: Text('Rename "${widget.tag}"'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _rename(),
        decoration: InputDecoration(
          labelText: 'New tag name',
          helperText: merges
              ? '"$_name" already exists: the contacts will be merged into it.'
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canRename ? _rename : null,
          child: Text(merges ? 'Merge' : 'Rename'),
        ),
      ],
    );
  }
}
