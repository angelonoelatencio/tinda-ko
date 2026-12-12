import '../../catalog/domain/addons.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/service_pricing.dart';
import 'sale_models.dart';

/// How a line takes stock.
enum ConsumptionRole {
  /// The sold size's own pool.
  item,

  /// A supply of the sold size (paper for printing).
  supply,

  /// An add-on's own pool (a tracked plate).
  addon,

  /// A supply of an add-on.
  addonSupply,
}

/// One explicit use of stock by one cart line. Separate lines that use the
/// same pool are added together; one line reaching a pool twice is refused.
class ConsumptionIntent {
  const ConsumptionIntent({
    required this.lineIndex,
    required this.role,
    required this.itemId,
    required this.quantity,
    required this.variantId,
    this.addonIndex,
  });

  final int lineIndex;

  /// Index into [QuotedLine.addons] for add-on roles.
  final int? addonIndex;
  final ConsumptionRole role;
  final String itemId;

  /// Base units to issue.
  final int quantity;
  final String variantId;
}

/// Empty bottles received at the sale, into their container pool.
class ContainerReceipt {
  const ContainerReceipt({
    required this.lineIndex,
    required this.itemId,
    required this.quantity,
    required this.variantId,
  });
  final int lineIndex;
  final String itemId;
  final int quantity;
  final String variantId;
}

class QuotedAddon {
  const QuotedAddon({
    required this.rule,
    required this.info,
    required this.units,
    required this.unitPriceCentavos,
    required this.amountCentavos,
  });

  final AddonRule rule;
  final SellableInfo info;

  /// Add-on units sold (per-unit add-ons × the line quantity).
  final int units;
  final int unitPriceCentavos;
  final int amountCentavos;
}

/// One cart line, priced.
class QuotedLine {
  const QuotedLine({
    required this.cart,
    required this.info,
    required this.unitPriceCentavos,
    required this.amountCentavos,
    required this.addons,
    this.depositRateCentavos = 0,
    this.containersRequired = 0,
    this.emptiesAccepted = 0,
    this.containersCharged = 0,
    this.depositCentavos = 0,
  });

  final CartLine cart;
  final SellableInfo info;
  final int unitPriceCentavos;
  final int amountCentavos;
  final List<QuotedAddon> addons;
  final int depositRateCentavos;
  final int containersRequired;
  final int emptiesAccepted;
  final int containersCharged;
  final int depositCentavos;

  int get revenueCentavos =>
      addons.fold(amountCentavos, (s, a) => s + a.amountCentavos);
  int get totalCentavos => revenueCentavos + depositCentavos;
}

/// The authoritative price of a cart: the same code quotes the cart on
/// screen and re-quotes it inside the checkout transaction, so the preview
/// and the posted sale cannot differ.
class SaleQuote {
  const SaleQuote._({
    required this.lines,
    required this.intents,
    required this.receipts,
    required this.need,
  });

  final List<QuotedLine> lines;
  final List<ConsumptionIntent> intents;
  final List<ContainerReceipt> receipts;

  /// Base units needed per pool (all lines together).
  final Map<String, int> need;

  int _sum(AccountingCategory c) {
    var s = 0;
    for (final l in lines) {
      if (AccountingCategory.revenueFor(l.info.kind) == c) {
        s += l.amountCentavos;
      }
      for (final a in l.addons) {
        if (AccountingCategory.revenueFor(a.info.kind) == c) {
          s += a.amountCentavos;
        }
      }
    }
    return s;
  }

  int get merchandiseCentavos => _sum(AccountingCategory.merchandiseRevenue);
  int get serviceCentavos => _sum(AccountingCategory.serviceRevenue);
  int get chargeCentavos => _sum(AccountingCategory.chargeRevenue);
  int get revenueCentavos =>
      merchandiseCentavos + serviceCentavos + chargeCentavos;
  int get depositCentavos => lines.fold(0, (s, l) => s + l.depositCentavos);
  int get totalCentavos => revenueCentavos + depositCentavos;

  /// Prices every line, plans every stock use and checks the stock on hand
  /// in [snapshot]. Throws [SaleException] on the first problem.
  static SaleQuote build(List<CartLine> cart, CatalogSnapshot snapshot) {
    if (cart.isEmpty) throw const SaleException(SaleError.emptyCart);
    if (cart.length > SaleLimits.maxLines) {
      throw const SaleException(SaleError.tooManyLines);
    }
    final lines = <QuotedLine>[];
    final intents = <ConsumptionIntent>[];
    final receipts = <ContainerReceipt>[];
    var total = 0;
    for (final (i, c) in cart.indexed) {
      final q = quoteLine(c, snapshot.sellables[c.variantId]);
      lines.add(q);
      total = _add(total, q.totalCentavos);
      intents.addAll(consumptionOf(q, i, snapshot.pools));
      if (q.emptiesAccepted > 0) {
        receipts.add(
          ContainerReceipt(
            lineIndex: i,
            itemId: q.info.container!.itemId,
            quantity: q.emptiesAccepted,
            variantId: q.info.variantId,
          ),
        );
      }
    }
    if (total > SaleLimits.maxTotalCentavos) {
      throw const SaleException(SaleError.amountTooLarge);
    }
    final need = <String, int>{};
    for (final t in intents) {
      need[t.itemId] = _add(need[t.itemId] ?? 0, t.quantity);
    }
    for (final MapEntry(key: id, value: q) in need.entries) {
      final pool = snapshot.pools[id];
      if (pool == null || !pool.usable) {
        throw SaleException(SaleError.stockSetupNeeded, itemName: pool?.name);
      }
      if (q > pool.onHand) {
        throw SaleException(SaleError.insufficientStock, itemName: pool.name);
      }
    }
    for (final r in receipts) {
      final pool = snapshot.pools[r.itemId];
      if (pool == null || !pool.usable) {
        throw SaleException(SaleError.depositSetupNeeded, itemName: pool?.name);
      }
    }
    return SaleQuote._(
      lines: lines,
      intents: intents,
      receipts: receipts,
      need: need,
    );
  }

  /// Prices one cart line (no stock check). Throws [SaleException].
  static QuotedLine quoteLine(CartLine c, SellableInfo? info) {
    if (info == null) throw const SaleException(SaleError.unavailable);
    final q = c.quantity;
    if (q < 1 || q > SaleLimits.maxQuantity) {
      throw SaleException(
        SaleError.invalidQuantity,
        itemName: info.displayName,
      );
    }
    int unitPrice;
    int amount;
    if (info.quoted) {
      if (q != 1) {
        throw SaleException(
          SaleError.invalidQuantity,
          itemName: info.displayName,
        );
      }
      final manual = info.mode == ServicePricingMode.manual;
      final sq = c.serviceQuantity;
      if (manual ? c.manualCentavos == null : (sq == null || sq <= 0)) {
        throw SaleException(
          SaleError.serviceInputRequired,
          itemName: info.displayName,
        );
      }
      if (!manual && sq! > SaleLimits.maxServiceQuantity) {
        throw SaleException(
          SaleError.invalidQuantity,
          itemName: info.displayName,
        );
      }
      try {
        final quote = ServiceQuote.compute(
          config: info.pricing!,
          rateCentavos: info.priceCentavos,
          quantity: manual ? 1 : sq!,
          unit: info.pricingUnit,
          manualAmountCentavos: manual ? c.manualCentavos : null,
        );
        unitPrice = quote.totalCentavos;
        amount = quote.totalCentavos;
      } on ServicePricingException catch (e) {
        throw SaleException(switch (e.code) {
          ServicePricingError.amountOutOfRange => SaleError.manualOutOfRange,
          ServicePricingError.invalidQuantity => SaleError.invalidQuantity,
          ServicePricingError.amountTooLarge => SaleError.amountTooLarge,
          _ => SaleError.unavailable,
        }, itemName: info.displayName);
      }
    } else {
      unitPrice = info.priceCentavos;
      amount = _mul(info.priceCentavos, q);
    }

    final addons = <QuotedAddon>[];
    final offered = <String>{};
    for (final option in info.addons) {
      final rule = option.rule;
      offered.add(rule.addonVariantId);
      final sel = c.addons[rule.addonVariantId] ?? 0;
      final target = option.target;
      if (target == null) {
        if (rule.required || sel != 0) {
          throw SaleException(
            SaleError.addonInvalid,
            itemName: info.displayName,
          );
        }
        continue;
      }
      try {
        rule.checkSelection(sel);
      } on AddonException {
        throw SaleException(
          SaleError.addonInvalid,
          itemName: target.displayName,
        );
      }
      if (sel == 0) continue;
      final units = rule.chargePer == ChargePer.unit ? _mul(sel, q) : sel;
      addons.add(
        QuotedAddon(
          rule: rule,
          info: target,
          units: units,
          unitPriceCentavos: target.priceCentavos,
          amountCentavos: _mul(target.priceCentavos, units),
        ),
      );
    }
    for (final e in c.addons.entries) {
      if (e.value != 0 && !offered.contains(e.key)) {
        throw SaleException(SaleError.addonInvalid, itemName: info.displayName);
      }
    }

    final empties = c.emptiesReturned;
    if (empties < 0) {
      throw SaleException(
        SaleError.invalidQuantity,
        itemName: info.displayName,
      );
    }
    var line = QuotedLine(
      cart: c,
      info: info,
      unitPriceCentavos: unitPrice,
      amountCentavos: amount,
      addons: addons,
    );
    if (info.hasDeposit) {
      final rule = info.deposit!;
      final required = _mul(q, rule.containersPerUnit);
      if (empties > required) {
        throw SaleException(
          SaleError.excessEmpties,
          itemName: info.displayName,
        );
      }
      final container = info.container;
      if (container == null || container.perUnit != rule.containersPerUnit) {
        throw SaleException(
          SaleError.depositSetupNeeded,
          itemName: info.displayName,
        );
      }
      final charged = required - empties;
      line = QuotedLine(
        cart: c,
        info: info,
        unitPriceCentavos: unitPrice,
        amountCentavos: amount,
        addons: addons,
        depositRateCentavos: rule.depositCentavos,
        containersRequired: required,
        emptiesAccepted: empties,
        containersCharged: charged,
        depositCentavos: _mul(charged, rule.depositCentavos),
      );
    } else if (empties > 0) {
      throw SaleException(SaleError.excessEmpties, itemName: info.displayName);
    }
    if (line.totalCentavos > SaleLimits.maxTotalCentavos) {
      throw SaleException(SaleError.amountTooLarge, itemName: info.displayName);
    }
    return line;
  }

  /// The stock one quoted line takes. Refuses a line that would reach the
  /// same pool by two different paths (a double deduction), a tracked item
  /// without a pool, and supplies on per-duration services.
  static List<ConsumptionIntent> consumptionOf(
    QuotedLine line,
    int lineIndex, [
    Map<String, PoolInfo> pools = const {},
  ]) {
    final out = <ConsumptionIntent>[];
    final paths = <String, String>{};
    void add(
      String itemId,
      int quantity,
      ConsumptionRole role,
      String variantId, [
      int? addonIndex,
    ]) {
      if (quantity == 0) return;
      final path = '${role.name}/${addonIndex ?? ''}/$variantId';
      final seen = paths[itemId];
      if (seen != null && seen != path) {
        throw SaleException(
          SaleError.duplicateConsumption,
          itemName: pools[itemId]?.name ?? line.info.displayName,
        );
      }
      paths[itemId] = path;
      out.add(
        ConsumptionIntent(
          lineIndex: lineIndex,
          addonIndex: addonIndex,
          role: role,
          itemId: itemId,
          quantity: quantity,
          variantId: variantId,
        ),
      );
    }

    final info = line.info;
    final q = line.cart.quantity;
    if (info.stockTracked) {
      final pool = info.pool;
      if (pool == null) {
        throw SaleException(
          SaleError.stockSetupNeeded,
          itemName: info.displayName,
        );
      }
      add(
        pool.itemId,
        _mul(q, pool.perUnit),
        ConsumptionRole.item,
        info.variantId,
      );
    }
    if (info.supplies.isNotEmpty) {
      final multiplier = switch (info.mode) {
        ServicePricingMode.fixed => q,
        ServicePricingMode.perQuantity => line.cart.serviceQuantity!,
        ServicePricingMode.manual => 1,
        ServicePricingMode.perDuration => throw SaleException(
          SaleError.ambiguousSupply,
          itemName: info.displayName,
        ),
      };
      for (final s in info.supplies) {
        add(
          s.itemId,
          _mul(multiplier, s.perUnit),
          ConsumptionRole.supply,
          info.variantId,
        );
      }
    }
    for (final (k, a) in line.addons.indexed) {
      final t = a.info;
      if (t.stockTracked) {
        final pool = t.pool;
        if (pool == null) {
          throw SaleException(
            SaleError.stockSetupNeeded,
            itemName: t.displayName,
          );
        }
        add(
          pool.itemId,
          _mul(a.units, pool.perUnit),
          ConsumptionRole.addon,
          t.variantId,
          k,
        );
      }
      if (t.supplies.isNotEmpty && t.mode == ServicePricingMode.perDuration) {
        throw SaleException(SaleError.ambiguousSupply, itemName: t.displayName);
      }
      for (final s in t.supplies) {
        add(
          s.itemId,
          _mul(a.units, s.perUnit),
          ConsumptionRole.addonSupply,
          t.variantId,
          k,
        );
      }
    }
    return out;
  }

  static int _mul(int a, int b) {
    final v = BigInt.from(a) * BigInt.from(b);
    if (v > BigInt.from(SaleLimits.maxTotalCentavos) * BigInt.from(1000)) {
      throw const SaleException(SaleError.amountTooLarge);
    }
    return v.toInt();
  }

  static int _add(int a, int b) {
    final v = a + b;
    if (v > SaleLimits.maxTotalCentavos * 1000) {
      throw const SaleException(SaleError.amountTooLarge);
    }
    return v;
  }
}
