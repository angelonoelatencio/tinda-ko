import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/routing/app_module.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/module_tile.dart';
import '../../../core/widgets/status_banner.dart';
import '../../../l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDemo = ref.watch(databaseProfileProvider).isDemo;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    void openSettings() => context.push(AppRoutes.settings);

    // Icon + text when it fits; on narrow screens or with very large text,
    // an icon button with a spoken tooltip so the app bar never overflows.
    final textScale = MediaQuery.textScalerOf(context).scale(18) / 18;
    final roomy = MediaQuery.sizeOf(context).width / textScale >= 360;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          if (roomy)
            TextButton.icon(
              key: const Key('home-settings'),
              onPressed: openSettings,
              style: TextButton.styleFrom(foregroundColor: onPrimary),
              icon: const Icon(Icons.settings),
              label: Text(l10n.settingsTitle),
            )
          else
            IconButton(
              key: const Key('home-settings'),
              tooltip: l10n.settingsTitle,
              color: onPrimary,
              onPressed: openSettings,
              icon: const Icon(Icons.settings),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('home-list'),
          padding: const EdgeInsets.all(16),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.greeting,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 12),
            StatusBanner(icon: Icons.cloud_off, text: l10n.offlineStatus),
            if (isDemo) ...[
              const SizedBox(height: 8),
              StatusBanner(
                icon: Icons.science,
                text: l10n.demoBanner,
                emphasized: true,
              ),
            ],
            const SizedBox(height: 16),
            _ModuleGrid(
              tiles: [
                for (final module in AppModule.values)
                  ModuleTile(
                    icon: module.icon,
                    label: module.label(l10n),
                    statusText: module.available
                        ? null
                        : l10n.notYetAvailableShort,
                    onTap: () => context.push(switch (module) {
                      AppModule.prices => AppRoutes.prices,
                      AppModule.favorites => AppRoutes.favorites,
                      AppModule.products => AppRoutes.products,
                      _ => AppRoutes.comingSoon(module),
                    }),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Two columns when there is room, one column on narrow screens or very
/// large text. Tiles in a row share the tallest tile's height.
class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(18) / 18;
        final columns = constraints.maxWidth / textScale >= 300 ? 2 : 1;
        const gap = 12.0;

        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += columns) {
          final rowTiles = tiles.skip(i).take(columns).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) const SizedBox(width: gap),
                    Expanded(
                      child: j < rowTiles.length
                          ? rowTiles[j]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
          rows.add(const SizedBox(height: gap));
        }
        return Column(children: rows);
      },
    );
  }
}
