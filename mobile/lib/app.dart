import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/settings_providers.dart';
import 'l10n/app_localizations.dart';

class TindaKoApp extends ConsumerWidget {
  const TindaKoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(currentPreferencesProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: Locale(prefs.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      // Not AppLocalizations.localizationsDelegates: on this SDK the generated
      // list points at the deprecated framework Material localizations, which
      // material_ui widgets do not read. Use material_ui's delegates instead.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final factor = prefs.textSize.factor;
        if (factor == 1.0) return child!;

        // Multiply the phone's own font scale; never replace or reduce it.
        final media = MediaQuery.of(context);
        final systemScale = media.textScaler.scale(18) / 18;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(systemScale * factor),
          ),
          child: child!,
        );
      },
    );
  }
}
