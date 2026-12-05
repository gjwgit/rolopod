/// DateRangeFields — optional From and To dates for an email, phone, address
/// or URL.
///
// Time-stamp: <Sunday 2026-12-06 10:00:00 +1100 Graham Williams>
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

import 'package:rolopod/utils/field_period.dart';

/// A pair of optional date pickers, From and To, each with a clear button
/// once a date is set.

class DateRangeFields extends StatelessWidget {
  final ValueNotifier<DateTime?> start;
  final ValueNotifier<DateTime?> end;

  const DateRangeFields({super.key, required this.start, required this.end});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: _picker(context, start, 'From')),
          const Gap(8),
          Expanded(child: _picker(context, end, 'To')),
        ],
      );

  Widget _picker(
    BuildContext context,
    ValueNotifier<DateTime?> date,
    String label,
  ) =>
      ValueListenableBuilder<DateTime?>(
        valueListenable: date,
        builder: (context, value, _) => MarkdownTooltip(
          message: '''

**$label Date**

Optional. Tap to choose the date this was ${label == 'From' ? 'first' : 'last'}
in use. Entries are listed most recent first.

''',
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? DateTime.now(),
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
                helpText: '$label date',
              );
              if (picked != null) date.value = picked;
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: value == null
                    ? const Icon(Icons.calendar_today, size: 16)
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () => date.value = null,
                      ),
              ),
              child: Text(value == null ? '' : formatDay(value)),
            ),
          ),
        ),
      );
}
