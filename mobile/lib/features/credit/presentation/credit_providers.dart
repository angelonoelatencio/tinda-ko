import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/customer_repository.dart';
import '../domain/customer_records.dart';

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

/// The palista list for a filter and search text.
final customersProvider = StreamProvider.autoDispose
    .family<List<CustomerSummary>, (CustomerFilter, String)>(
      (ref, key) => ref
          .watch(customerRepositoryProvider)
          .watchCustomers(filter: key.$1, query: key.$2),
    );

/// Dashboard tile: total owed and customers with debt.
final palistaTotalsProvider = StreamProvider.autoDispose<PalistaTotals>(
  (ref) => ref.watch(customerRepositoryProvider).watchTotals(),
);

final customerDetailProvider = StreamProvider.autoDispose
    .family<CustomerDetail?, String>(
      (ref, id) => ref.watch(customerRepositoryProvider).watchCustomer(id),
    );

/// Statement of a customer from a date (`YYYY-MM-DD`, null = all).
final statementProvider = StreamProvider.autoDispose
    .family<CustomerStatement, (String, String?)>(
      (ref, key) => ref
          .watch(customerRepositoryProvider)
          .watchStatement(key.$1, from: key.$2),
    );

/// Owner mode shows limits, corrections and undo. It is a display
/// preference, not access control (PIN comes on Day 8).
final ownerModeProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(currentPreferencesProvider).mode == DisplayMode.owner,
);
