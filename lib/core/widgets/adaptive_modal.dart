import 'package:flutter/material.dart';

/// Presents [child] as a modal that adapts to the form factor: a bottom sheet
/// on narrow screens (phones) and a centered, width-bounded dialog on wider
/// screens (tablets, desktop, large web).
///
/// [child] should be just the form content (a Column); this helper supplies the
/// surrounding chrome (drag handle and keyboard padding for the sheet, a bounded
/// scrollable Dialog for desktop).
Future<T?> showAdaptiveModal<T>(BuildContext context, {required Widget child}) {
  final wide = MediaQuery.of(context).size.width >= 600;

  if (wide) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 660),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.viewInsetsOf(ctx).bottom + 16,
      ),
      child: SingleChildScrollView(child: child),
    ),
  );
}
