enum DepositError {
  blankLabel,
  invalidAmount,
  invalidContainers,
  invalidQuantity,
  excessReturn,
  notFound,
  staleVersion,
  duplicate,
}

class DepositException implements Exception {
  const DepositException(this.code);
  final DepositError code;

  @override
  String toString() => 'DepositException(${code.name})';
}

/// Refundable container deposit configured for a variant.
class DepositRule {
  const DepositRule({
    required this.variantId,
    required this.containerLabel,
    required this.depositCentavos,
    this.containersPerUnit = 1,
    this.id = '',
    this.active = true,
    this.version = 1,
  });

  final String id;
  final String variantId;
  final String containerLabel;

  /// Refundable amount per container (a liability, not revenue).
  final int depositCentavos;
  final int containersPerUnit;
  final bool active;
  final int version;

  static const maxContainersPerUnit = 100;
}

/// Deposit due when selling [unitsSold] units while the customer surrenders
/// [returnedEligible] eligible empty containers (May Dalang Bote).
class DepositPreview {
  const DepositPreview._({
    required this.requiredContainers,
    required this.returnedEligible,
    required this.chargedContainers,
    required this.amountCentavos,
  });

  final int requiredContainers;
  final int returnedEligible;
  final int chargedContainers;
  final int amountCentavos;

  /// deposit = (required − returned) × rate. Returning more containers than
  /// required is rejected: excess bottles are never refunded automatically.
  factory DepositPreview.compute({
    required DepositRule rule,
    required int unitsSold,
    required int returnedEligible,
  }) {
    if (unitsSold <= 0 || unitsSold > 100000) {
      throw const DepositException(DepositError.invalidQuantity);
    }
    final required = unitsSold * rule.containersPerUnit;
    if (returnedEligible < 0) {
      throw const DepositException(DepositError.invalidQuantity);
    }
    if (returnedEligible > required) {
      throw const DepositException(DepositError.excessReturn);
    }
    final charged = required - returnedEligible;
    return DepositPreview._(
      requiredContainers: required,
      returnedEligible: returnedEligible,
      chargedContainers: charged,
      amountCentavos: charged * rule.depositCentavos,
    );
  }
}
