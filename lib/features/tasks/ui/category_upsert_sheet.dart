import 'package:flutter/material.dart';

import '../../../core/models/category.dart';
import '../../../l10n/app_localizations.dart';

/// Bottom sheet to create or rename a category. Returns the upserted
/// [Category] via [onUpsert].
class CategoryUpsertSheet extends StatefulWidget {
  const CategoryUpsertSheet({
    super.key,
    required this.category,
    required this.isEdit,
    required this.onUpsert,
  });

  final Category category;
  final bool isEdit;
  final ValueChanged<Category> onUpsert;

  static Future<void> show(
    BuildContext context, {
    required Category category,
    required bool isEdit,
    required ValueChanged<Category> onUpsert,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CategoryUpsertSheet(
        category: category,
        isEdit: isEdit,
        onUpsert: onUpsert,
      ),
    );
  }

  @override
  State<CategoryUpsertSheet> createState() => _CategoryUpsertSheetState();
}

class _CategoryUpsertSheetState extends State<CategoryUpsertSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.category.name,
  );

  static const _maxLength = 50;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    widget.onUpsert(widget.category.copyWith(name: name));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.isEdit ? l10n.editCategories : l10n.addCategory,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: _maxLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.title,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
