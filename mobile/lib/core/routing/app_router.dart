import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/catalog/presentation/favorites/favorites_screen.dart';
import '../../features/catalog/presentation/units/unit_list_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/financial/presentation/financial_list_screen.dart';
import '../../features/inventory/presentation/inventory_history_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/placeholders/presentation/coming_soon_screen.dart';
import '../../features/products/presentation/category_list_screen.dart';
import '../../features/products/presentation/price_list_screen.dart';
import '../../features/products/presentation/product_list_screen.dart';
import '../../features/sales/presentation/pos_screen.dart';
import '../../features/sales/presentation/sales_history_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'app_module.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const prices = '/prices';
  static const settings = '/settings';
  static const products = '/products';
  static const categories = '/categories';
  static const favorites = '/favorites';
  static const units = '/units';
  static const financial = '/financial-services';
  static const inventory = '/inventory';
  static const sell = '/sell';
  static const sales = '/sales';
  static String inventoryHistory(String? itemId) =>
      itemId == null ? '/inventory/history' : '/inventory/history?item=$itemId';
  static String comingSoon(AppModule module) => '/coming-soon/${module.code}';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.prices,
        builder: (context, state) => const PriceListScreen(),
      ),
      GoRoute(
        path: AppRoutes.products,
        builder: (context, state) => const ProductListScreen(),
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (context, state) => const CategoryListScreen(),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.units,
        builder: (context, state) => const UnitListScreen(),
      ),
      GoRoute(
        path: AppRoutes.financial,
        builder: (context, state) => const FinancialListScreen(),
      ),
      GoRoute(
        path: AppRoutes.inventory,
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/inventory/history',
        builder: (context, state) =>
            InventoryHistoryScreen(itemId: state.uri.queryParameters['item']),
      ),
      GoRoute(
        path: AppRoutes.sell,
        builder: (context, state) => const PosScreen(),
      ),
      GoRoute(
        path: AppRoutes.sales,
        builder: (context, state) => const SalesHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/coming-soon/:module',
        builder: (context, state) => ComingSoonScreen(
          module: AppModule.fromCode(state.pathParameters['module'] ?? ''),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
