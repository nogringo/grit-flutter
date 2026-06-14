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
  // Use the plain surface as the modal background so the tonal cards inside
  // (surfaceContainerHigh) stand out, like they do on the settings page. The
  // M3 defaults (Dialog = surfaceContainerHigh, sheet = surfaceContainerLow)
  // would otherwise blend with those cards.
  final surface = Theme.of(context).colorScheme.surface;

  if (wide) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: surface,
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
    backgroundColor: surface,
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
