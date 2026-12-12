/// Whether an add-on is charged per parent unit or once per line.
enum ChargePer {
  /// Pancit Canton ×2 with paluto per unit → 2 paluto charges.
  unit('unit'),

  /// Once per line, whatever the parent quantity.
  line('line');

  const ChargePer(this.code);
  final String code;

  static ChargePer fromCode(String code) =>
      values.firstWhere((c) => c.code == code);
}

enum AddonError {
  selfReference,
  cycle,
  duplicate,
  invalidBounds,
  requiredNeedsMinimum,
  crossStore,
  notFound,
  staleVersion,
  inactiveTarget,
  quantityOutOfRange,

  /// The parent already takes this add-on's stock through a supply link.
  duplicateConsumption,
}

class AddonException implements Exception {
  const AddonException(this.code);
  final AddonError code;

  @override
  String toString() => 'AddonException(${code.name})';
}

/// A configured add-on link.
class AddonRule {
  const AddonRule({
    required this.addonVariantId,
    required this.parentProductId,
    this.id = '',
    this.parentVariantId,
    this.required = false,
    this.chargePer = ChargePer.unit,
    this.defaultQuantity = 0,
    this.minQuantity = 0,
    this.maxQuantity = 1,
    this.sortOrder = 0,
    this.active = true,
    this.version = 1,
  });

  final String id;
  final String parentProductId;

  /// NULL = applies to every size of the parent product.
  final String? parentVariantId;
  final String addonVariantId;
  final bool required;
  final ChargePer chargePer;
  final int defaultQuantity;
  final int minQuantity;
  final int maxQuantity;
  final int sortOrder;
  final bool active;
  final int version;

  static const maxQuantityLimit = 1000;

  /// Checks the quantity bounds and the required rule.
  void validateBounds() {
    if (minQuantity < 0 ||
        maxQuantity <= 0 ||
        maxQuantity > maxQuantityLimit ||
        minQuantity > maxQuantity ||
        defaultQuantity < minQuantity ||
        defaultQuantity > maxQuantity) {
      throw const AddonException(AddonError.invalidBounds);
    }
    if (required && minQuantity < 1) {
      throw const AddonException(AddonError.requiredNeedsMinimum);
    }
  }

  /// Checks a chosen quantity against this rule.
  void checkSelection(int quantity) {
    if (quantity < minQuantity || quantity > maxQuantity) {
      throw const AddonException(AddonError.quantityOutOfRange);
    }
  }
}

abstract final class AddonResolver {
  /// The rules that apply when selling [variantId] of [productId]:
  /// active product-level rules, where a variant-level rule for the same
  /// add-on replaces (overrides) the product-level one. Ordered by
  /// [AddonRule.sortOrder]. Add-ons are never expanded recursively.
  static List<AddonRule> effective(
    Iterable<AddonRule> rules, {
    required String productId,
    required String variantId,
  }) {
    final byAddon = <String, AddonRule>{};
    for (final r in rules) {
      if (!r.active || r.parentProductId != productId) continue;
      if (r.parentVariantId == null) {
        byAddon.putIfAbsent(r.addonVariantId, () => r);
      } else if (r.parentVariantId == variantId) {
        byAddon[r.addonVariantId] = r; // Variant override wins.
      }
    }
    return byAddon.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  /// True if a link parent → target (by product) would close a cycle in
  /// [edges] (parent product → add-on products), including target == parent.
  static bool createsCycle(
    Map<String, Set<String>> edges, {
    required String parentProductId,
    required String targetProductId,
  }) {
    if (parentProductId == targetProductId) return true;
    final seen = <String>{};
    final stack = [targetProductId];
    while (stack.isNotEmpty) {
      final node = stack.removeLast();
      if (node == parentProductId) return true;
      if (!seen.add(node)) continue;
      stack.addAll(edges[node] ?? const {});
    }
    return false;
  }
}
