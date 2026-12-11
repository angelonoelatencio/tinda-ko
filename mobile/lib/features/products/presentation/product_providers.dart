import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../data/category_repository.dart';
import '../data/photo_picker.dart';
import '../data/photo_storage.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';

/// Photo files of the current profile (app-private).
final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => PhotoStorage(ref.watch(dataPathsProvider).photosDir),
);

/// Camera/gallery access. Overridden with a fake in widget tests.
final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerAdapter(),
);

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => DriftProductRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
    photos: ref.watch(photoStorageProvider),
    lock: ref.watch(writeLockProvider),
  ),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(
    ref.watch(databaseProvider),
    ref.watch(localIdentityProvider),
  ),
);

final categoriesProvider = StreamProvider.autoDispose<List<CategoryView>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchCategories(),
);

final productDetailProvider = StreamProvider.autoDispose
    .family<ProductDetail?, String>(
      (ref, id) => ref.watch(productRepositoryProvider).watchProduct(id),
    );

/// Product list screen state: search text, category and type filters.
class ProductListQuery {
  const ProductListQuery({
    this.text = '',
    this.filter = CategoryFilter.all,
    this.kind,
  });
  final String text;
  final CategoryFilter filter;

  /// null = all types.
  final SellableKind? kind;

  bool get isUnfiltered => filter.isAll && kind == null;

  @override
  bool operator ==(Object other) =>
      other is ProductListQuery &&
      other.text == text &&
      other.filter == filter &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(text, filter, kind);
}

class ProductListQueryNotifier extends Notifier<ProductListQuery> {
  @override
  ProductListQuery build() => const ProductListQuery();

  void setText(String text) => state = ProductListQuery(
    text: text,
    filter: state.filter,
    kind: state.kind,
  );

  void setFilter(CategoryFilter filter) => state = ProductListQuery(
    text: state.text,
    filter: filter,
    kind: state.kind,
  );

  void setKind(SellableKind? kind) => state = ProductListQuery(
    text: state.text,
    filter: state.filter,
    kind: kind,
  );
}

final productListQueryProvider =
    NotifierProvider.autoDispose<ProductListQueryNotifier, ProductListQuery>(
      ProductListQueryNotifier.new,
    );

final productListProvider = StreamProvider.autoDispose<List<ProductPriceView>>((
  ref,
) {
  final q = ref.watch(productListQueryProvider);
  return ref
      .watch(productRepositoryProvider)
      .watchPriceViews(
        q.text,
        filter: q.filter,
        kinds: q.kind == null ? null : {q.kind!},
      );
});
