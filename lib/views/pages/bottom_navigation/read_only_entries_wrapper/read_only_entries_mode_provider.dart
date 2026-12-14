import 'package:flutter/material.dart';
import 'package:snggle/views/pages/bottom_navigation/read_only_entries_wrapper/read_only_entries_mode.dart';

class ReadOnlyEntriesModeProvider extends InheritedWidget {
  final ReadOnlyEntriesMode readOnlyEntriesMode;

  const ReadOnlyEntriesModeProvider({
    required this.readOnlyEntriesMode,
    required super.child,
    super.key,
  });

  static ReadOnlyEntriesMode of(BuildContext context) {
    ReadOnlyEntriesModeProvider? provider =
    context.dependOnInheritedWidgetOfExactType<ReadOnlyEntriesModeProvider>();

    assert(provider != null, 'ReadOnlyEntriesModeProvider not found');

    return provider!.readOnlyEntriesMode;
  }

  @override
  bool updateShouldNotify(ReadOnlyEntriesModeProvider oldWidget) {
    return readOnlyEntriesMode != oldWidget.readOnlyEntriesMode;
  }
}