import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../data/store_repository.dart';
import 'store_name_field.dart';
import 'store_providers.dart';

class StoreRenameDrawer extends ConsumerStatefulWidget {
  const StoreRenameDrawer({required this.currentName, super.key});
  final String currentName;

  @override
  ConsumerState<StoreRenameDrawer> createState() => _StoreRenameDrawerState();
}

class _StoreRenameDrawerState extends ConsumerState<StoreRenameDrawer> {
  late final _name = TextEditingController(text: widget.currentName);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(storeRepositoryProvider).rename(_name.text);
      if (mounted) Navigator.of(context).pop();
    } on StoreNameException catch (e) {
      if (mounted) setState(() => _error = storeNameErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        DrawerHeaderBar(
          title: l10n.renameStoreTitle,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StoreNameField(
                controller: _name,
                onSubmitted: _save,
                errorText: _error,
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
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('store-rename-save'),
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
