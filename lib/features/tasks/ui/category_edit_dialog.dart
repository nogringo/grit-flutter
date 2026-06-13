import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/category.dart';
import '../../../l10n/app_localizations.dart';
import '../tasks_controller.dart';
import 'category_upsert_sheet.dart';

/// Dialog listing all categories with reorder / edit / delete controls.
class CategoryEditDialog extends ConsumerStatefulWidget {
  const CategoryEditDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const CategoryEditDialog(),
    );
  }

  @override
  ConsumerState<CategoryEditDialog> createState() => _CategoryEditDialogState();
}

class _CategoryEditDialogState extends ConsumerState<CategoryEditDialog> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tasksControllerProvider);
    final controller = ref.read(tasksControllerProvider.notifier);
    final entries = state.tasks.entries.toList();

    return AlertDialog(
      title: Text(l10n.editCategories),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: 400,
        height: 420,
        child: ReorderableListView.builder(
          shrinkWrap: true,
          itemCount: entries.length,
          onReorderItem: (oldIndex, newIndex) {
            final cats = entries.map((e) => e.key).toList();
            final moved = cats.removeAt(oldIndex);
            cats.insert(newIndex, moved);
            controller.reorderCategories(cats);
          },
          itemBuilder: (context, index) {
            final category = entries[index].key;
            final taskCount = entries[index].value.length;
            return ListTile(
              key: ValueKey(category.id),
              title: Text(category.name, maxLines: 1),
              subtitle: Text('$taskCount ${l10n.tasks}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => CategoryUpsertSheet.show(
                      context,
                      category: category,
                      isEdit: true,
                      onUpsert: controller.updateCategory,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: entries.length > 1
                        ? () => _confirmDelete(context, controller, category)
                        : null,
                  ),
                  if (entries.length > 1)
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.done),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TasksController controller,
    Category category,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(l10n.delete),
        content: Text(l10n.deleteCategory),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await controller.deleteCategory(category);
    }
  }
}
