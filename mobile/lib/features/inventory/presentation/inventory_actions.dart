import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/inventory_models.dart';
import 'adjust_drawer.dart';
import 'cost_correction_drawer.dart';
import 'count_drawer.dart';
import 'exchange_drawer.dart';
import 'inventory_detail_drawer.dart';
import 'links_drawer.dart';
import 'opening_drawer.dart';
import 'pool_form_drawer.dart';
import 'repack_drawer.dart';
import 'stock_in_drawer.dart';

/// What can be done with a stock item (row menu and detail drawer).
enum InventoryAction {
  details(Icons.visibility_outlined),
  opening(Icons.flag_outlined),
  stockIn(Icons.add_box_outlined),
  count(Icons.fact_check_outlined),
  adjust(Icons.tune),
  repack(Icons.call_split),
  exchange(Icons.swap_horiz),
  links(Icons.link),
  costCorrection(Icons.price_change_outlined),
  history(Icons.history),
  edit(Icons.edit_outlined);

  const InventoryAction(this.icon);
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    details => l10n.viewDetails,
    opening => l10n.invOpeningTitle,
    stockIn => l10n.invStockInTitle,
    count => l10n.invCountTitle,
    adjust => l10n.invAdjustTitle,
    repack => l10n.invRepackTitle,
    exchange => l10n.invExchangeTitle,
    links => l10n.invLinksAction,
    costCorrection => l10n.invCostCorrectionTitle,
    history => l10n.invHistoryTitle,
    edit => l10n.editAction,
  };

  /// Actions offered for [item]; cost correction only in owner mode.
  static List<InventoryAction> forItem(
    InventoryItem item, {
    required bool owner,
  }) {
    if (!item.active) return const [details, history, edit];
    final init = item.initialized;
    return [
      details,
      if (!init) opening,
      if (init || item.balance.quantity == 0) stockIn,
      if (init) count,
      if (init) adjust,
      if (init && item.kind.hasProduct && item.balance.quantity > 0) repack,
      if (init && item.kind == InventoryItemKind.container) exchange,
      if (item.kind == InventoryItemKind.container ||
          item.kind == InventoryItemKind.supply)
        links,
      if (owner && init && item.balance.quantity > 0) costCorrection,
      history,
      edit,
    ];
  }
}

/// Opens the drawer or screen for [action] on [item].
Future<void> runInventoryAction(
  BuildContext context,
  InventoryItem item,
  InventoryAction action,
) async {
  Future<void> drawer(Widget child, {bool dismissible = false}) =>
      showSideDrawer<Object?>(
        context,
        dismissible: dismissible,
        builder: (_) => child,
      );
  switch (action) {
    case InventoryAction.details:
      await drawer(InventoryDetailDrawer(itemId: item.id), dismissible: true);
    case InventoryAction.opening:
      await drawer(OpeningDrawer(item: item));
    case InventoryAction.stockIn:
      await drawer(StockInDrawer(initial: item));
    case InventoryAction.count:
      await drawer(CountDrawer(item: item));
    case InventoryAction.adjust:
      await drawer(AdjustDrawer(item: item));
    case InventoryAction.repack:
      await drawer(RepackDrawer(source: item));
    case InventoryAction.exchange:
      await drawer(ExchangeDrawer(container: item));
    case InventoryAction.links:
      await drawer(LinksDrawer(item: item), dismissible: true);
    case InventoryAction.costCorrection:
      await drawer(CostCorrectionDrawer(item: item));
    case InventoryAction.history:
      await context.push(AppRoutes.inventoryHistory(item.id));
    case InventoryAction.edit:
      await drawer(PoolFormDrawer(existing: item));
  }
}
