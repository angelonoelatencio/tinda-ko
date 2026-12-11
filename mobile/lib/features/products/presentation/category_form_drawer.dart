import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import 'product_error_text.dart';
import 'product_providers.dart';

/// Create (no [existing]) or rename a category. Pops with the category id.
class CategoryFormDrawer extends ConsumerStatefulWidget {
  const CategoryFormDrawer({this.existing, super.key});

  final CategoryView? existing;

  @override
  ConsumerState<CategoryFormDrawer> createState() => _CategoryFormDrawerState();
}

class _CategoryFormDrawerState extends ConsumerState<CategoryFormDrawer> {
  late final _name = TextEditingController(text: widget.existing?.name);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _dirty => _name.text != (widget.existing?.name ?? '');

  Future<void> _close() async {
    if (_dirty && !_saving) {
      final l10n = AppLocalizations.of(context);
      final ok = await showConfirmDialog(
        context,
        title: l10n.discardTitle,
        body: l10n.discardBody,
        confirmLabel: l10n.discard,
        cancelLabel: l10n.keepEditing,
        destructive: true,
      );
      if (!ok) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(categoryRepositoryProvider);
      final existing = widget.existing;
      final String id;
      if (existing == null) {
        id = await repo.createCategory(_name.text);
      } else {
        await repo.renameCategory(
          existing.id,
          expectedVersion: existing.version,
          name: _name.text,
        );
        id = existing.id;
      }
      if (mounted) Navigator.of(context).pop(id);
    } on ProductException catch (e) {
      if (mounted) setState(() => _error = productErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: widget.existing == null
                ? l10n.newCategoryTitle
                : l10n.renameCategoryTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  key: const Key('category-name'),
                  controller: _name,
                  autofocus: true,
                  maxLength: ProductNormalizer.maxCategoryLength,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                    errorText: _error,
                    errorMaxLines: 3,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _close,
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('category-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
