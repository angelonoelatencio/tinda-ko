import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/deposit_opening_repository.dart';
import '../data/sales_catalog.dart';
import '../data/sales_repository.dart';
import '../domain/sale_models.dart';
import '../domain/sale_quote.dart';
import '../domain/sale_records.dart';

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

/// The cart as the POS shows it: lines, per-line prices or problems, and
/// the whole-cart quote (null with [cartError] when it cannot be sold).
class CartState {
  const CartState({
    required this.draft,
    required this.snapshot,
    required this.lineQuotes,
    required this.lineErrors,
    this.quote,
    this.cartError,
  });

  final SaleDraft draft;
  final CatalogSnapshot snapshot;
  final Map<String, QuotedLine> lineQuotes;
  final Map<String, SaleException> lineErrors;
  final SaleQuote? quote;
  final SaleException? cartError;

  List<CartLine> get lines => draft.lines;
  bool get isEmpty => lines.isEmpty;
  int get totalCentavos => quote?.totalCentavos ?? 0;
  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);

  /// A line whose price changed since it was put in the cart.
  bool priceChanged(CartLine l) {
    final q = lineQuotes[l.id];
    return q != null &&
        l.seenAmountCentavos != null &&
        q.totalCentavos != l.seenAmountCentavos;
  }

  bool get hasPriceChanges => lines.any(priceChanged);

  bool get canCheckout =>
      !isEmpty && quote != null && cartError == null && !hasPriceChanges;
}

/// The open cart: every change is saved to the local draft (no outbox) and
/// re-priced against the current catalog and stock.
class CartController extends AsyncNotifier<CartState> {
  static const _uuid = Uuid();

  SalesRepository get _repo => ref.read(salesRepositoryProvider);

  @override
  Future<CartState> build() async => _price(await _repo.openDraft());

  Future<CartState> _price(SaleDraft draft) async {
    final snap = await _repo.catalog.load(draft.lines.map((l) => l.variantId));
    final quotes = <String, QuotedLine>{};
    final errors = <String, SaleException>{};
    for (final l in draft.lines) {
      try {
        quotes[l.id] = SaleQuote.build([l], snap).lines.single;
      } on SaleException catch (e) {
        errors[l.id] = e;
      }
    }
    SaleQuote? quote;
    SaleException? cartError;
    if (draft.lines.isNotEmpty) {
      try {
        quote = SaleQuote.build(draft.lines, snap);
      } on SaleException catch (e) {
        cartError = e;
      }
    }
    return CartState(
      draft: draft,
      snapshot: snap,
      lineQuotes: quotes,
      lineErrors: errors,
      quote: quote,
      cartError: cartError,
    );
  }

  Future<CartState> _current() async => state.value ?? await future;

  /// Saves and re-prices [lines]. Lines the attendant just changed
  /// ([touched]) take their new total as seen, unless they already had an
  /// unacknowledged price change (that stays flagged).
  Future<CartState> _save(
    List<CartLine> lines, {
    Set<String> touched = const {},
  }) async {
    final before = await _current();
    final draft = before.draft;
    await _repo.saveDraft(draft.id, lines);
    final next = await _price(
      SaleDraft(id: draft.id, operationId: draft.operationId, lines: lines),
    );
    // Lines new to the cart remember the price the attendant saw.
    final seen = [
      for (final l in lines)
        next.lineQuotes[l.id] != null &&
                (l.seenAmountCentavos == null ||
                    (touched.contains(l.id) && !before.priceChanged(l)))
            ? l.copyWith(
                seenAmountCentavos: () => next.lineQuotes[l.id]!.totalCentavos,
              )
            : l,
    ];
    final result = identical(seen, lines) || _same(seen, lines)
        ? next
        : await _persist(next, seen);
    state = AsyncData(result);
    return result;
  }

  static bool _same(List<CartLine> a, List<CartLine> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].seenAmountCentavos != b[i].seenAmountCentavos) return false;
    }
    return true;
  }

  Future<CartState> _persist(CartState s, List<CartLine> lines) async {
    await _repo.saveDraft(s.draft.id, lines);
    return CartState(
      draft: SaleDraft(
        id: s.draft.id,
        operationId: s.draft.operationId,
        lines: lines,
      ),
      snapshot: s.snapshot,
      lineQuotes: s.lineQuotes,
      lineErrors: s.lineErrors,
      quote: s.quote,
      cartError: s.cartError,
    );
  }

  /// A new line for [variantId] with the default choices.
  CartLine newLine(String variantId, SellableInfo? info) => CartLine(
    id: _uuid.v4(),
    variantId: variantId,
    addons: info?.defaultAddons ?? const {},
  );

  /// Adds [line], merging it into a line with the same configuration
  /// (quoted services always get a line of their own). Throws
  /// [SaleException] and changes nothing when the cart is full, the
  /// quantity too large, or — with [checkStock] (scanning) — the addition
  /// itself cannot be sold (e.g. not enough stock). Returns the line.
  Future<CartLine> add(CartLine line, {bool checkStock = false}) async {
    final before = await _current();
    final lines = [...before.lines];
    final i = _quotedService(line)
        ? -1
        : lines.indexWhere((l) => l.sameConfiguration(line));
    CartLine result;
    if (i >= 0) {
      final q = lines[i].quantity + line.quantity;
      if (q > SaleLimits.maxQuantity) {
        throw const SaleException(SaleError.invalidQuantity);
      }
      result = lines[i].copyWith(quantity: q);
      lines[i] = result;
    } else {
      if (lines.length >= SaleLimits.maxLines) {
        throw const SaleException(SaleError.tooManyLines);
      }
      result = line;
      lines.add(line);
    }
    if (checkStock) {
      final draft = before.draft;
      final next = await _price(
        SaleDraft(id: draft.id, operationId: draft.operationId, lines: lines),
      );
      final own = next.lineErrors[result.id];
      if (own != null) throw own;
      // A cart that sold before must still sell with the new item.
      if (next.cartError != null && before.cartError == null) {
        throw next.cartError!;
      }
    }
    final s = await _save(lines, touched: {result.id});
    return s.lines.firstWhere((l) => l.id == result.id);
  }

  bool _quotedService(CartLine l) =>
      l.serviceQuantity != null || l.manualCentavos != null;

  Future<void> replace(CartLine line) async {
    final lines = [
      for (final l in (await _current()).lines) l.id == line.id ? line : l,
    ];
    await _save(lines, touched: {line.id});
  }

  Future<void> setQuantity(String lineId, int quantity) async {
    if (quantity < 1 || quantity > SaleLimits.maxQuantity) return;
    final lines = [
      for (final l in (await _current()).lines)
        l.id == lineId ? l.copyWith(quantity: quantity) : l,
    ];
    await _save(lines, touched: {lineId});
  }

  Future<void> remove(String lineId) async {
    final lines = [
      for (final l in (await _current()).lines)
        if (l.id != lineId) l,
    ];
    await _save(lines);
  }

  /// The attendant accepts the current price of every changed line.
  Future<void> acceptPrices() async {
    final s = await _current();
    final lines = [
      for (final l in s.lines)
        s.lineQuotes[l.id] == null
            ? l
            : l.copyWith(
                seenAmountCentavos: () => s.lineQuotes[l.id]!.totalCentavos,
              ),
    ];
    state = AsyncData(await _persist(s, lines));
  }

  /// Re-reads catalog and stock (after returning from another screen or a
  /// refused checkout).
  Future<void> refresh() async {
    final s = await _current();
    state = AsyncData(await _price(s.draft));
  }

  Future<void> clear() async {
    final s = await _current();
    state = AsyncData(await _price(await _repo.discardDraft(s.draft.id)));
  }

  /// After a posted sale: the next, empty cart.
  Future<void> reload() async {
    state = AsyncData(await _price(await _repo.openDraft()));
  }
}

final cartProvider = AsyncNotifierProvider<CartController, CartState>(
  CartController.new,
);

/// Today's business date (Asia/Manila); re-read when a screen rebuilds.
final salesTodayProvider = Provider.autoDispose<String>(
  (ref) => ref.watch(salesRepositoryProvider).today(),
);

final dailyTotalsProvider = StreamProvider.autoDispose
    .family<DailyTotals, String>(
      (ref, date) => ref.watch(salesRepositoryProvider).watchDailyTotals(date),
    );

final saleFilterProvider =
    NotifierProvider.autoDispose<SaleFilterNotifier, SaleFilter>(
      SaleFilterNotifier.new,
    );

class SaleFilterNotifier extends Notifier<SaleFilter> {
  @override
  SaleFilter build() => const SaleFilter();

  void set(SaleFilter f) => state = f;
}

final salesListProvider = StreamProvider.autoDispose<List<SaleSummary>>(
  (ref) => ref
      .watch(salesRepositoryProvider)
      .watchSales(ref.watch(saleFilterProvider)),
);

final saleDetailProvider = StreamProvider.autoDispose
    .family<SaleDetail?, String>(
      (ref, id) => ref.watch(salesRepositoryProvider).watchSale(id),
    );

/// Stock hints for the sizes shown in search and favorites.
final stockHintsProvider = FutureProvider.autoDispose
    .family<Map<String, StockHint>, String>((ref, ids) {
      final list = ids.isEmpty ? const <String>[] : ids.split(',');
      return ref.watch(salesRepositoryProvider).catalog.stockHints(list);
    });

// ----------------------------------------------------------------------
// Day 4.1: opening deposits and the read-only sales review
// ----------------------------------------------------------------------

final depositOpeningRepositoryProvider = Provider<DepositOpeningRepository>(
  (ref) => DepositOpeningRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final openingCohortsProvider =
    StreamProvider.autoDispose<List<OpeningCohortView>>(
      (ref) => ref.watch(depositOpeningRepositoryProvider).watchCohorts(),
    );

final openingEventsProvider = StreamProvider.autoDispose
    .family<List<OpeningEventView>, String>(
      (ref, cohortId) =>
          ref.watch(depositOpeningRepositoryProvider).watchEvents(cohortId),
    );

/// IDs of records that break a sales or stock rule (read-only checks).
final salesIssuesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final sales = await ref.watch(salesRepositoryProvider).reconcile();
  final stock = await ref.watch(inventoryRepositoryProvider).reconcile();
  return [...sales, ...stock];
});
