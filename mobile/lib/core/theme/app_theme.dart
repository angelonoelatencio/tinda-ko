import 'package:material_ui/material_ui.dart';

/// High-contrast Material 3 theme for attendants aged 50+.
///
/// Font sizes are in logical pixels and still scale with the phone's font
/// size setting; nothing here fixes or caps text scaling.
abstract final class AppTheme {
  static const seedGreen = Color(0xFF1B6E3A);

  /// Minimum height for primary actions (target ≥ 56dp, never below 48dp).
  static const primaryActionHeight = 56.0;

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedGreen,
      contrastLevel: 0.5,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);

    final text = base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 18),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 18),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 16),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    );

    const buttonSize = Size(64, primaryActionHeight);
    final buttonText = text.labelLarge;

    return base.copyWith(
      textTheme: text,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onPrimary),
        toolbarHeight: 64,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          iconSize: 28,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        labelStyle: text.bodyLarge,
        hintStyle: text.bodyLarge,
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12,
        titleTextStyle: text.bodyLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline),
        ),
      ),
    );
  }

  /// Large price text (28–32sp target).
  static TextStyle priceStyle(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall!.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.onSurface,
      );
}
