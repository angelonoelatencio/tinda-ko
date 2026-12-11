import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/status_banner.dart';
import '../../../l10n/app_localizations.dart';
import '../data/store_repository.dart';
import 'store_name_field.dart';
import 'store_providers.dart';

/// First launch of the real store: confirm the store name. The store and
/// device IDs already exist; this only names the store (no login).
class StoreSetupScreen extends ConsumerStatefulWidget {
  const StoreSetupScreen({super.key});

  @override
  ConsumerState<StoreSetupScreen> createState() => _StoreSetupScreenState();
}

class _StoreSetupScreenState extends ConsumerState<StoreSetupScreen> {
  final _name = TextEditingController();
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
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // The app switches to the home screen when the store stream updates.
      await ref.read(storeRepositoryProvider).completeSetup(_name.text);
    } on StoreNameException catch (e) {
      if (mounted) setState(() => _error = storeNameErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: ListView(
          key: const Key('setup-list'),
          padding: EdgeInsets.fromLTRB(
            16,
            24,
            16,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.setupTitle,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.setupBody, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            StoreNameField(
              controller: _name,
              onSubmitted: _save,
              errorText: _error,
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('setup-save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.setupSave),
            ),
            const SizedBox(height: 24),
            StatusBanner(icon: Icons.cloud_off, text: l10n.offlineStatus),
          ],
        ),
      ),
    );
  }
}
