import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:snggle/views/pages/bottom_navigation/read_only_entries_wrapper/read_only_entries_mode.dart';
import 'package:snggle/views/pages/bottom_navigation/read_only_entries_wrapper/read_only_entries_mode_provider.dart';

@RoutePage(name: 'ReadOnlyEntriesSectionWrapperRoute')
class ReadOnlyEntriesSectionWrapper extends StatelessWidget {
  final ReadOnlyEntriesMode readOnlyEntriesMode;

  const ReadOnlyEntriesSectionWrapper({
    required this.readOnlyEntriesMode,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ReadOnlyEntriesModeProvider(
      readOnlyEntriesMode: readOnlyEntriesMode,
      child: const AutoRouter(),
    );
  }
}