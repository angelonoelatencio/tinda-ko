import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_module.dart';
import '../../../core/routing/app_router.dart';
import '../../../l10n/app_localizations.dart';

/// Shown for modules that are planned but not built yet. Shows no data.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.module});

  final AppModule module;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = module.label(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            ExcludeSemantics(
              child: Icon(
                Icons.construction,
                size: 72,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.comingSoonTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.comingSoonBody(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go(AppRoutes.home),
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.goBack),
            ),
          ],
        ),
      ),
    );
  }
}
