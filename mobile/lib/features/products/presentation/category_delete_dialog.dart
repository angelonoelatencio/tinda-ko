import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../data/category_repository.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import 'product_error_text.dart';
import 'product_providers.dart';

/// Deletes a category. An unused one just needs confirmation; one that
/// products still use requires choosing where those products go
/// (another category or Uncategorized). Products are never deleted.
Future<void> confirmDeleteCategory(
  BuildContext context,
  WidgetRef ref,
  CategoryView category,
  List<CategoryView> all,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  CategoryReassignment? reassign;

  if (category.activeProductCount == 0) {
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteCategoryTitle(category.name),
      body: l10n.deleteCategoryBody,
      confirmLabel: l10n.deleteAction,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok) return;
  } else {
    final others = all.where((c) => c.id != category.id).toList();
    final target = await showDialog<_Target>(
      context: context,
      builder: (context) => _ReassignDialog(category: category, others: others),
    );
    if (target == null) return;
    reassign = CategoryReassignment(target.categoryId);
  }

  try {
    await ref
        .read(categoryRepositoryProvider)
        .deleteCategory(
          category.id,
          expectedVersion: category.version,
          reassign: reassign,
        );
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleted)));
  } on ProductException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(productErrorText(l10n, e))));
  }
}

class _Target {
  const _Target(this.categoryId);
  final String? categoryId;
}

class _ReassignDialog extends StatefulWidget {
  const _ReassignDialog({required this.category, required this.others});
  final CategoryView category;
  final List<CategoryView> others;

  @override
  State<_ReassignDialog> createState() => _ReassignDialogState();
}

class _ReassignDialogState extends State<_ReassignDialog> {
  String? _target; // null = Uncategorized

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <(String?, String)>[
      (null, l10n.uncategorized),
      for (final c in widget.others) (c.id, c.name),
    ];
    return AlertDialog(
      title: Text(l10n.deleteCategoryTitle(widget.category.name)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deleteCategoryInUse(widget.category.activeProductCount)),
            const SizedBox(height: 8),
            RadioGroup<String?>(
              groupValue: _target,
              onChanged: (v) => setState(() => _target = v),
              child: Column(
                children: [
                  for (final (id, name) in options)
                    RadioListTile<String?>(value: id, title: Text(name)),
                ],
              ),
            ),
            Text(l10n.deleteCategoryBody),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('move-and-delete'),
          onPressed: () => Navigator.of(context).pop(_Target(_target)),
          child: Text(l10n.moveAndDelete),
        ),
      ],
    );
  }
}
