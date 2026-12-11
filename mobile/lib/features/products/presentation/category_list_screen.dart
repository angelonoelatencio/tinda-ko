import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product_models.dart';
import 'category_delete_dialog.dart';
import 'category_form_drawer.dart';
import 'product_providers.dart';

/// Mga Kategorya: list landing page for categories.
class CategoryListScreen extends ConsumerWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);

    Future<void> openForm([CategoryView? existing]) => showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => CategoryFormDrawer(existing: existing),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-category'),
        onPressed: openForm,
        icon: const Icon(Icons.add),
        label: Text(l10n.addCategory),
      ),
      body: SafeArea(
        child: categories.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.loadError)),
          data: (list) => list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.categoriesEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                )
              : ListView.separated(
                  key: const Key('category-list'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final c = list[i];
                    return Card(
                      child: ListTile(
                        minVerticalPadding: 12,
                        title: Text(c.name),
                        subtitle: Text(
                          l10n.categoryProductCount(c.activeProductCount),
                        ),
                        onTap: () => openForm(c),
                        trailing: PopupMenuButton<bool>(
                          tooltip: l10n.productActions(c.name),
                          iconSize: 28,
                          onSelected: (rename) => rename
                              ? openForm(c)
                              : confirmDeleteCategory(context, ref, c, list),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: true,
                              child: ListTile(
                                leading: const Icon(Icons.edit_outlined),
                                title: Text(l10n.renameAction),
                              ),
                            ),
                            PopupMenuItem(
                              value: false,
                              child: ListTile(
                                leading: const Icon(Icons.delete_outline),
                                title: Text(l10n.deleteAction),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
