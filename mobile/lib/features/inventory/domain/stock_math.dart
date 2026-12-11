/// Exact inventory arithmetic: integer base units and integer centavos,
/// BigInt intermediates, no floating point.
///
/// Costing is perpetual weighted average on carrying value:
/// - a receipt of q units costing c adds (q, c);
/// - an issue of q from (Q, V) removes round-half-up(V × q ÷ Q), or all of V
///   when q = Q, so value is conserved and rounded unit costs are never
///   multiplied repeatedly.
///
/// Stock whose cost is unknown is tracked separately ([StockState.unknown])
/// and is never valued as zero. An issue takes known and unknown units in
/// proportion (round-half-up, residual to known), so both are conserved.
library;

/// Largest quantity or amount accepted. Far above any store's needs and
/// well inside SQLite's signed 64-bit range, so sums never overflow.
const int maxInventoryAmount = 1 << 50;

enum StockError {
  zeroQuantity,
  negativeQuantity,
  insufficientStock,
  negativeCost,
  tooLarge,
  invalidState,

  /// An issue would mix known-cost and unknown-cost stock where the
  /// operation needs one or the other (repack inputs).
  mixedCost,

  /// Source quantity ≠ outputs + waste.
  notConserved,
}

class StockException implements Exception {
  const StockException(this.code);
  final StockError code;

  @override
  String toString() => 'StockException(${code.name})';
}

int _checked(BigInt v) {
  if (v.abs() > BigInt.from(maxInventoryAmount)) {
    throw const StockException(StockError.tooLarge);
  }
  return v.toInt();
}

int _checkedInt(int v) => _checked(BigInt.from(v));

/// round-half-up(a × b ÷ c) for non-negative a, b and positive c.
int mulDivRound(int a, int b, int c) {
  assert(a >= 0 && b >= 0 && c > 0);
  final n = BigInt.from(a) * BigInt.from(b);
  final d = BigInt.from(c);
  return _checked((n * BigInt.two + d) ~/ (d * BigInt.two));
}

/// A signed change to a pool.
class StockDelta {
  const StockDelta({
    required this.quantity,
    required this.unknown,
    required this.value,
  });

  static const zero = StockDelta(quantity: 0, unknown: 0, value: 0);

  final int quantity;
  final int unknown;
  final int value;

  bool get isZero => quantity == 0 && unknown == 0 && value == 0;

  StockDelta operator -() =>
      StockDelta(quantity: -quantity, unknown: -unknown, value: -value);

  StockDelta operator +(StockDelta o) => StockDelta(
    quantity: _checkedInt(quantity + o.quantity),
    unknown: _checkedInt(unknown + o.unknown),
    value: _checkedInt(value + o.value),
  );

  @override
  bool operator ==(Object other) =>
      other is StockDelta &&
      other.quantity == quantity &&
      other.unknown == unknown &&
      other.value == value;

  @override
  int get hashCode => Object.hash(quantity, unknown, value);

  @override
  String toString() => 'Δ($quantity, unknown $unknown, ₱c $value)';
}

/// A pool balance: [quantity] base units, of which [unknown] have unknown
/// cost; [value] centavos is the carrying value of the known part.
class StockState {
  const StockState({this.quantity = 0, this.unknown = 0, this.value = 0});

  static const empty = StockState();

  final int quantity;
  final int unknown;
  final int value;

  int get known => quantity - unknown;

  bool get isValid =>
      quantity >= 0 &&
      unknown >= 0 &&
      unknown <= quantity &&
      value >= 0 &&
      (known > 0 || value == 0) &&
      quantity <= maxInventoryAmount &&
      value <= maxInventoryAmount;

  /// True when some quantity has no known cost: the value is incomplete.
  bool get valueIncomplete => unknown > 0;

  /// Average cost per base unit as an exact fraction, or null when no
  /// known-cost stock is on hand.
  (int numerator, int denominator)? get averageCost =>
      known > 0 ? (value, known) : null;

  /// Average cost of [units] base units, rounded half up to the centavo.
  int? averageCostOf(int units) =>
      known > 0 ? mulDivRound(value, units, known) : null;

  /// Applies [d], throwing when the result is impossible (negative stock,
  /// negative value, value without known stock).
  StockState apply(StockDelta d) {
    final next = StockState(
      quantity: _checkedInt(quantity + d.quantity),
      unknown: _checkedInt(unknown + d.unknown),
      value: _checkedInt(value + d.value),
    );
    if (next.quantity < 0) {
      throw const StockException(StockError.insufficientStock);
    }
    if (!next.isValid) throw const StockException(StockError.invalidState);
    return next;
  }

  @override
  bool operator ==(Object other) =>
      other is StockState &&
      other.quantity == quantity &&
      other.unknown == unknown &&
      other.value == value;

  @override
  int get hashCode => Object.hash(quantity, unknown, value);

  @override
  String toString() => 'Stock($quantity, unknown $unknown, ₱c $value)';
}

/// Adding [quantity] units with total cost [costCentavos] (null = unknown;
/// 0 = genuinely free).
StockDelta receiveDelta(int quantity, {required int? costCentavos}) {
  if (quantity == 0) throw const StockException(StockError.zeroQuantity);
  if (quantity < 0) throw const StockException(StockError.negativeQuantity);
  if (costCentavos != null && costCentavos < 0) {
    throw const StockException(StockError.negativeCost);
  }
  _checkedInt(quantity);
  if (costCentavos != null) _checkedInt(costCentavos);
  return StockDelta(
    quantity: quantity,
    unknown: costCentavos == null ? quantity : 0,
    value: costCentavos ?? 0,
  );
}

/// Taking [quantity] units out of [state] at weighted average cost.
StockDelta issueDelta(StockState state, int quantity) {
  if (quantity == 0) throw const StockException(StockError.zeroQuantity);
  if (quantity < 0) throw const StockException(StockError.negativeQuantity);
  if (quantity > state.quantity) {
    throw const StockException(StockError.insufficientStock);
  }
  if (quantity == state.quantity) {
    return StockDelta(
      quantity: -state.quantity,
      unknown: -state.unknown,
      value: -state.value,
    );
  }
  final unknownOut = state.unknown == 0
      ? 0
      : mulDivRound(state.unknown, quantity, state.quantity);
  final knownOut = quantity - unknownOut;
  final valueOut = knownOut == 0
      ? 0
      : knownOut == state.known
      ? state.value
      : mulDivRound(state.value, knownOut, state.known);
  return StockDelta(
    quantity: -quantity,
    unknown: -unknownOut,
    value: -valueOut,
  );
}

/// Splits [total] into parts proportional to [weights], summing exactly to
/// [total]. Floors first, then gives the remaining units to the largest
/// remainders (ties to the earlier index). Deterministic.
List<int> allocateLargestRemainder(int total, List<int> weights) {
  if (total < 0 || weights.any((w) => w < 0)) {
    throw const StockException(StockError.negativeQuantity);
  }
  final sum = weights.fold<BigInt>(BigInt.zero, (s, w) => s + BigInt.from(w));
  if (weights.isEmpty) return const [];
  if (sum == BigInt.zero) {
    if (total == 0) return List.filled(weights.length, 0);
    throw const StockException(StockError.invalidState);
  }
  final t = BigInt.from(total);
  final shares = <int>[];
  final remainders = <(BigInt, int)>[];
  var given = BigInt.zero;
  for (var i = 0; i < weights.length; i++) {
    final exact = t * BigInt.from(weights[i]);
    final floor = exact ~/ sum;
    shares.add(floor.toInt());
    remainders.add((exact - floor * sum, i));
    given += floor;
  }
  var left = (t - given).toInt();
  remainders.sort((a, b) {
    final c = b.$1.compareTo(a.$1);
    return c != 0 ? c : a.$2.compareTo(b.$2);
  });
  for (var k = 0; left > 0; k++, left--) {
    shares[remainders[k].$2]++;
  }
  return shares;
}

/// Converts [quantity] of a unit worth [factor] base units, exactly.
int toBaseUnits(int quantity, int factor) {
  if (quantity < 0 || factor <= 0) {
    throw const StockException(StockError.negativeQuantity);
  }
  return _checked(BigInt.from(quantity) * BigInt.from(factor));
}

/// Whole sale units available from a shared pool, e.g. 5,000 mL of oil →
/// 20 portions of 250 mL. Never summed across sizes of the same pool.
int availableUnits(int onHand, int perUnit) =>
    perUnit <= 0 || onHand <= 0 ? 0 : onHand ~/ perUnit;

/// One repack output: [quantity] base units of a destination pool, each
/// equal to [sourcePerUnit] base units of the source.
class RepackOutput {
  const RepackOutput({required this.quantity, required this.sourcePerUnit});
  final int quantity;
  final int sourcePerUnit;

  int get sourceEquivalent => toBaseUnits(quantity, sourcePerUnit);
}

/// Result of [planRepack]: the source issue, each extra input's issue, the
/// value removed as waste and each output's receipt.
class RepackPlan {
  const RepackPlan({
    required this.source,
    required this.inputs,
    required this.outputs,
    required this.wasteValue,
  });

  final StockDelta source;
  final List<StockDelta> inputs;
  final List<StockDelta> outputs;

  /// Carrying value removed with the waste (owner-visible; no expense
  /// ledger exists yet).
  final int wasteValue;
}

/// Plans a repack/portioning: consumes [sourceQuantity] from [source]
/// (outputs plus explicit [waste]) and any extra tracked inputs such as
/// empty bottles, and creates [outputs].
///
/// Rules:
/// - conservation: sourceQuantity = Σ output × sourcePerUnit + waste;
/// - known cost: waste takes its proportional share of the source value
///   (removed, not capitalized); outputs share the rest plus all extra
///   input values by source-equivalent quantity (largest remainder);
/// - unknown cost: when every input portion has unknown cost, outputs are
///   unknown cost too; a mix of known and unknown inputs is refused until
///   the cost is resolved with a cost correction.
RepackPlan planRepack({
  required StockState source,
  required int sourceQuantity,
  required int waste,
  required List<RepackOutput> outputs,
  List<(StockState, int)> inputs = const [],
}) {
  if (outputs.isEmpty) throw const StockException(StockError.zeroQuantity);
  if (waste < 0) throw const StockException(StockError.negativeQuantity);
  for (final o in outputs) {
    if (o.quantity <= 0 || o.sourcePerUnit <= 0) {
      throw const StockException(StockError.zeroQuantity);
    }
  }
  final equivalents = [for (final o in outputs) o.sourceEquivalent];
  final used = equivalents.fold<int>(0, (s, e) => _checkedInt(s + e));
  if (_checkedInt(used + waste) != sourceQuantity) {
    throw const StockException(StockError.notConserved);
  }
  final sourceOut = issueDelta(source, sourceQuantity);
  final inputOut = [for (final (s, q) in inputs) issueDelta(s, q)];

  bool allUnknown(StockDelta d) => d.unknown == d.quantity;
  bool allKnown(StockDelta d) => d.unknown == 0;
  final issues = [sourceOut, ...inputOut];
  if (issues.every(allUnknown)) {
    return RepackPlan(
      source: sourceOut,
      inputs: inputOut,
      outputs: [
        for (final o in outputs)
          StockDelta(quantity: o.quantity, unknown: o.quantity, value: 0),
      ],
      wasteValue: 0,
    );
  }
  if (!issues.every(allKnown)) {
    throw const StockException(StockError.mixedCost);
  }

  final sourceValue = -sourceOut.value;
  final split = allocateLargestRemainder(sourceValue, [used, waste]);
  final wasteValue = split[1];
  final pooled = inputOut.fold<int>(
    split[0],
    (s, d) => _checkedInt(s - d.value),
  );
  final shares = allocateLargestRemainder(pooled, equivalents);
  return RepackPlan(
    source: sourceOut,
    inputs: inputOut,
    outputs: [
      for (var i = 0; i < outputs.length; i++)
        StockDelta(quantity: outputs[i].quantity, unknown: 0, value: shares[i]),
    ],
    wasteValue: wasteValue,
  );
}

/// Stock status shown to the attendant.
enum StockStatus {
  /// No opening balance recorded yet (stock unknown).
  uninitialized,
  inStock,
  low,
  out,
}

/// Low when initialized, above zero and at or below [threshold] (0 turns
/// the low alert off); out at an initialized zero.
StockStatus stockStatusOf({
  required bool initialized,
  required int quantity,
  required int threshold,
}) {
  if (!initialized) return StockStatus.uninitialized;
  if (quantity <= 0) return StockStatus.out;
  if (threshold > 0 && quantity <= threshold) return StockStatus.low;
  return StockStatus.inStock;
}
