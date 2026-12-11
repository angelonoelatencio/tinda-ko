import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/product_models.dart';
import 'product_providers.dart';

export 'product_providers.dart' show productRepositoryProvider;

/// Search text on the price screen. Resets when the screen is closed.
final priceSearchQueryProvider =
    NotifierProvider.autoDispose<PriceSearchQuery, String>(
      PriceSearchQuery.new,
    );

class PriceSearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final priceResultsProvider = StreamProvider.autoDispose<List<ProductPriceView>>(
  (ref) {
    final query = ref.watch(priceSearchQueryProvider);
    return ref.watch(productRepositoryProvider).watchPriceViews(query);
  },
);
