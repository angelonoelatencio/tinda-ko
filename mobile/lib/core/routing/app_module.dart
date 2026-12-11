import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Home screen modules. [prices], [favorites], [products] and [inventory] are available; the rest open a
/// clearly labeled coming-soon page.
enum AppModule {
  sell('sell', Icons.point_of_sale, available: false),
  prices('prices', Icons.sell, available: true),
  favorites('favorites', Icons.star, available: true),
  credit('credit', Icons.menu_book, available: false),
  products('products', Icons.inventory_2, available: true),
  inventory('inventory', Icons.inventory, available: true),
  sales('sales', Icons.bar_chart, available: false);

  const AppModule(this.code, this.icon, {required this.available});

  final String code;
  final IconData icon;
  final bool available;

  static AppModule fromCode(String code) => AppModule.values.firstWhere(
    (m) => m.code == code,
    orElse: () => AppModule.sell,
  );

  String label(AppLocalizations l10n) => switch (this) {
    AppModule.sell => l10n.moduleSell,
    AppModule.prices => l10n.modulePrices,
    AppModule.favorites => l10n.moduleFavorites,
    AppModule.credit => l10n.moduleCredit,
    AppModule.products => l10n.moduleProducts,
    AppModule.inventory => l10n.moduleInventory,
    AppModule.sales => l10n.moduleSales,
  };
}
