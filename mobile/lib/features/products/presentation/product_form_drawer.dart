import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/domain/catalog_kinds.dart';
import '../../catalog/domain/service_pricing.dart';
import '../../catalog/domain/units.dart';
import '../../catalog/presentation/catalog_labels.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../scanner/presentation/barcode_scan_screen.dart';
import '../../settings/domain/app_preferences.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/photo_picker.dart';
import '../data/photo_storage.dart';
import '../domain/pricing.dart';
import '../domain/product_errors.dart';
import '../domain/product_models.dart';
import '../domain/quantity.dart';
import 'category_form_drawer.dart';
import 'pricing_calculator_drawer.dart';
import 'product_detail_drawer.dart' show unitLabel;
import 'product_error_text.dart';
import 'product_photo.dart';
import 'product_providers.dart';

/// Create (no [existing]) or edit a product with its sizes, prices, costs
/// and photo. Nothing is written until "I-save".
class ProductFormDrawer extends ConsumerStatefulWidget {
  const ProductFormDrawer({
    this.existing,
    this.initialBarcode,
    this.initialKind,
    super.key,
  });

  final ProductDetail? existing;

  /// Prefills the first size's barcode (new product from a scan).
  final String? initialBarcode;

  /// Starts a new item as a service or charge.
  final SellableKind? initialKind;

  @override
  ConsumerState<ProductFormDrawer> createState() => _ProductFormDrawerState();
}

enum _PhotoAction { keep, remove, replace }

class _ProductFormDrawerState extends ConsumerState<ProductFormDrawer> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _aliases = TextEditingController(text: widget.existing?.alias);
  late final _sku = TextEditingController(text: widget.existing?.sku);
  late String? _categoryId = widget.existing?.categoryId;
  late BaseUnit _baseUnit = widget.existing?.baseUnit ?? BaseUnit.piece;
  late final List<_VariantDraft> _variants = [
    for (final v in widget.existing?.variants ?? const <VariantDetail>[])
      _VariantDraft.from(v, widget.existing!.baseUnit),
    if (widget.existing == null)
      _VariantDraft.empty(BaseUnit.piece, barcode: widget.initialBarcode ?? ''),
  ];
  late SellableKind _kind =
      widget.existing?.kind ?? widget.initialKind ?? SellableKind.merchandise;
  late ChargeClass? _chargeClass = widget.existing?.chargeClass;

  _PhotoAction _photoAction = _PhotoAction.keep;
  Uint8List? _photoBytes;
  String? _photoMessage;
  String? _error;
  bool _saving = false; // Guards against a double submit.
  bool _writing = false; // Shows progress only during the actual write.
  // Taken in initState, before any edit (a lazy initializer would capture
  // the edited state on first read).
  late final String _initial;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_kind != SellableKind.merchandise) _applyKindDefaults();
    _initial = _snapshot();
    _recoverLostPhoto();
  }

  Future<void> _recoverLostPhoto() async {
    final bytes = await ref.read(photoPickerProvider).recoverLost();
    if (bytes == null || !mounted) return;
    setState(() {
      _photoBytes = bytes;
      _photoAction = _PhotoAction.replace;
      _photoMessage = AppLocalizations.of(context).photoRecovered;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _aliases, _sku]) {
      c.dispose();
    }
    for (final v in _variants) {
      v.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  String _snapshot() => [
    _name.text,
    _aliases.text,
    _sku.text,
    _categoryId,
    _baseUnit.code,
    _kind.code,
    _chargeClass?.code,
    for (final v in _variants) v.snapshot(),
  ].join('\u0001');

  bool get _dirty =>
      _snapshot() != _initial || _photoAction != _PhotoAction.keep;

  Future<void> _close() async {
    if (_dirty && !_saving) {
      final l10n = AppLocalizations.of(context);
      final discard = await showConfirmDialog(
        context,
        title: l10n.discardTitle,
        body: l10n.discardBody,
        confirmLabel: l10n.discard,
        cancelLabel: l10n.keepEditing,
        destructive: true,
      );
      if (!discard) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await ref.read(photoPickerProvider).pick(source);
      if (bytes == null || !mounted) return; // Cancelled.
      if (PhotoStorage.sniffMime(bytes) == null ||
          bytes.length > PhotoStorage.maxBytes) {
        setState(() => _photoMessage = l10n.photoInvalid);
        return;
      }
      setState(() {
        _photoBytes = bytes;
        _photoAction = _PhotoAction.replace;
        _photoMessage = null;
      });
    } on PhotoPickerException catch (e) {
      if (!mounted) return;
      setState(
        () => _photoMessage = e.code == PickerFailure.permissionDenied
            ? l10n.photoPermissionDenied
            : l10n.photoUnavailable,
      );
    }
  }

  Future<void> _suggestSku() async {
    final sku = await ref
        .read(productRepositoryProvider)
        .suggestSku(_name.text);
    if (mounted) setState(() => _sku.text = sku);
  }

  Future<void> _addCategory() async {
    final id = await showSideDrawer<String>(
      context,
      dismissible: false,
      builder: (_) => const CategoryFormDrawer(),
    );
    if (id != null && mounted) setState(() => _categoryId = id);
  }

  Future<void> _openCalculator(_VariantDraft v) async {
    final l10n = AppLocalizations.of(context);
    final qty = v.unit.parse(v.qty.text);
    if (qty == null) {
      setState(() => _error = l10n.calcNeedQuantity);
      return;
    }
    final result = await showPricingCalculator(
      context,
      label: v.label.text.trim().isEmpty ? '—' : v.label.text.trim(),
      baseUnit: _baseUnit,
      portionQuantity: qty,
      currentPriceCentavos: Centavos.tryParsePeso(v.price.text),
      initialCost: v.cost(),
    );
    if (result == null || !mounted) return;
    setState(() {
      v.applyCost(result.cost, _baseUnit);
      v.price.text = Centavos.toInputText(result.priceCentavos);
    });
  }

  bool get _merch => _kind == SellableKind.merchandise;

  /// Services and charges are sold per use: one piece, priced by a rule.
  void _applyKindDefaults() {
    _baseUnit = BaseUnit.piece;
    for (final v in _variants) {
      v.resetUnits(BaseUnit.piece);
      if (v.qty.text.trim().isEmpty) v.qty.text = '1';
    }
  }

  void _setKind(SellableKind kind) => setState(() {
    _kind = kind;
    if (!_merch) _applyKindDefaults();
    if (kind != SellableKind.charge) _chargeClass = null;
  });

  Future<void> _scanInto(_VariantDraft v) async {
    final l10n = AppLocalizations.of(context);
    final code = await scanBarcode(context);
    if (code == null || !mounted) return;
    final old = v.barcode.text.trim();
    if (old.isNotEmpty && old != code) {
      final ok = await showConfirmDialog(
        context,
        title: l10n.scanReplaceTitle,
        body: l10n.scanReplaceBody(old, code),
        confirmLabel: l10n.replaceAction,
        cancelLabel: l10n.keepEditing,
      );
      if (!ok || !mounted) return;
    }
    // Filled in only; written on Save like any other edit.
    setState(() => v.barcode.text = code);
  }

  ProductInput _input() => ProductInput(
    name: _name.text,
    alias: _aliases.text,
    sku: _sku.text,
    categoryId: _categoryId,
    baseUnit: _merch ? _baseUnit : BaseUnit.piece,
    kind: _kind,
    // Keep the owner's stock policy unless the type changed.
    stockPolicy: widget.existing?.kind == _kind
        ? widget.existing!.stockPolicy
        : null,
    chargeClass: _kind == SellableKind.charge ? _chargeClass : null,
    variants: [
      for (final v in _variants)
        VariantInput(
          id: v.id,
          expectedVersion: v.version,
          label: v.label.text,
          baseQuantity: _merch ? v.unit.parse(v.qty.text)! : 1,
          sellingPriceCentavos: Centavos.tryParsePeso(v.price.text)!,
          barcode: _kind == SellableKind.service ? null : v.barcode.text,
          cost: v.cost(),
          pricing: _merch ? null : v.pricing(),
        ),
    ],
  );

  Future<void> _save() async {
    if (_saving) return; // Double-tap guard.
    final l10n = AppLocalizations.of(context);
    _saving = true;
    setState(() => _error = null);
    try {
      if (!_formKey.currentState!.validate()) return;
      if (_variants.isEmpty) {
        setState(() => _error = l10n.errNoVariants);
        return;
      }
      final input = _input();

      // Deliberate confirmation for any size priced below its cost.
      for (final v in input.variants) {
        final cost = v.cost;
        if (cost == null) continue;
        final e = ProfitEstimate.of(
          sellingPriceCentavos: v.sellingPriceCentavos,
          exactCost: cost.exactCost(v.baseQuantity),
        );
        if (!e.belowCost) continue;
        final ok = await showConfirmDialog(
          context,
          title: l10n.confirmBelowCostTitle,
          body: l10n.confirmBelowCostBody(v.label.trim()),
          confirmLabel: l10n.saveAnyway,
          cancelLabel: l10n.keepEditing,
        );
        if (!ok) return;
      }

      setState(() => _writing = true);
      final repo = ref.read(productRepositoryProvider);
      StagedPhoto? staged;
      if (_photoAction == _PhotoAction.replace && _photoBytes != null) {
        staged = await ref
            .read(photoStorageProvider)
            .stage(_photoBytes!, id: const Uuid().v4());
      }
      final existing = widget.existing;
      final String savedId;
      if (existing == null) {
        savedId = await repo.createProduct(input, photo: staged);
      } else {
        savedId = existing.id;
        await repo.updateProduct(
          existing.id,
          expectedVersion: existing.version,
          input: input,
          photo: switch (_photoAction) {
            _PhotoAction.keep => const KeepPhoto(),
            _PhotoAction.remove => const RemovePhoto(),
            _PhotoAction.replace => ReplacePhoto(staged!),
          },
        );
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      // The saved product id lets a caller (e.g. the scanner) continue.
      Navigator.of(context).pop(savedId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.savedProduct)));
    } on ProductException catch (e) {
      _showError(productErrorText(l10n, e));
    } on PhotoException {
      _showError(l10n.photoInvalid);
    } finally {
      _saving = false;
      if (mounted) setState(() => _writing = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner =
        ref.watch(currentPreferencesProvider).mode == DisplayMode.owner;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final units = ref.watch(unitsProvider).value ?? const <UnitDef>[];
    final validCategory =
        _categoryId == null || categories.any((c) => c.id == _categoryId);
    final existingPhoto = widget.existing?.photo?.relativePath;
    final showPhoto = switch (_photoAction) {
      _PhotoAction.keep => existingPhoto != null,
      _PhotoAction.remove => false,
      _PhotoAction.replace => true,
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Column(
        children: [
          DrawerHeaderBar(
            title: _isEdit ? l10n.editProductTitle : l10n.newProductTitle,
            closeLabel: l10n.close,
            onClose: _close,
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                key: const Key('product-form'),
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  16 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                children: [
                  if (_error != null)
                    _ErrorBanner(key: const Key('form-error'), text: _error!),
                  TextFormField(
                    key: const Key('field-name'),
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    maxLength: ProductNormalizer.maxNameLength,
                    decoration: InputDecoration(labelText: l10n.fieldName),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.errBlankName : null,
                  ),
                  TextFormField(
                    key: const Key('field-aliases'),
                    controller: _aliases,
                    decoration: InputDecoration(labelText: l10n.fieldAliases),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.fieldKind, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<SellableKind>(
                    key: const Key('field-kind'),
                    showSelectedIcon: false,
                    segments: [
                      for (final k in SellableKind.values)
                        ButtonSegment(
                          value: k,
                          label: Text(kindLabel(l10n, k)),
                        ),
                    ],
                    selected: {_kind},
                    onSelectionChanged: (s) => _setKind(s.single),
                  ),
                  if (_kind == SellableKind.charge) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ChargeClass>(
                      key: const Key('field-charge-class'),
                      initialValue: _chargeClass,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.fieldChargeClass,
                      ),
                      items: [
                        for (final c in ChargeClass.values)
                          DropdownMenuItem(
                            value: c,
                            child: Text(chargeClassLabel(l10n, c)),
                          ),
                      ],
                      validator: (c) =>
                          c == null ? l10n.errInvalidChargeClass : null,
                      onChanged: (c) => setState(() => _chargeClass = c),
                    ),
                    if (_chargeClass == ChargeClass.packaging)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l10n.packagingChargeNote,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('field-sku'),
                    controller: _sku,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: ProductNormalizer.maxSkuLength,
                    decoration: InputDecoration(
                      labelText: l10n.fieldSku,
                      helperText: l10n.skuHelp,
                      helperMaxLines: 3,
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.errBlankSku : null,
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('generate-sku'),
                      onPressed: _suggestSku,
                      icon: const Icon(Icons.auto_fix_high),
                      label: Text(l10n.generateSku),
                    ),
                  ),
                  DropdownButtonFormField<String?>(
                    key: const Key('field-category'),
                    initialValue: validCategory ? _categoryId : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.fieldCategory),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.uncategorized),
                      ),
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (id) => setState(() => _categoryId = id),
                  ),
                  if (widget.existing?.legacyCategory != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.legacyCategoryNote(
                          widget.existing!.legacyCategory!,
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('form-add-category'),
                      onPressed: _addCategory,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addCategory),
                    ),
                  ),
                  if (_merch)
                    DropdownButtonFormField<BaseUnit>(
                      key: const Key('field-base-unit'),
                      initialValue: _baseUnit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.fieldBaseUnit,
                      ),
                      items: [
                        for (final u in BaseUnit.values)
                          DropdownMenuItem(
                            value: u,
                            child: Text(unitLabel(l10n, u)),
                          ),
                      ],
                      onChanged: (u) => setState(() {
                        _baseUnit = u!;
                        for (final v in _variants) {
                          v.resetUnits(u);
                        }
                      }),
                    ),
                  const Divider(height: 32),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.photoLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (showPhoto)
                    ProductPhoto(
                      relativePath: existingPhoto,
                      bytes: _photoAction == _PhotoAction.replace
                          ? _photoBytes
                          : null,
                      size: 120,
                      semanticLabel: l10n.photoLabel,
                    ),
                  if (_photoMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _photoMessage!,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => _pickPhoto(PhotoSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(l10n.takePhoto),
                      ),
                      TextButton.icon(
                        key: const Key('choose-photo'),
                        onPressed: () => _pickPhoto(PhotoSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.choosePhoto),
                      ),
                      if (showPhoto)
                        TextButton.icon(
                          key: const Key('remove-photo'),
                          onPressed: () => setState(() {
                            _photoBytes = null;
                            _photoAction = existingPhoto == null
                                ? _PhotoAction.keep
                                : _PhotoAction.remove;
                          }),
                          icon: const Icon(Icons.hide_image_outlined),
                          label: Text(l10n.removePhoto),
                        ),
                    ],
                  ),
                  const Divider(height: 32),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.variantsHeader,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (owner)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.ownerOnlyNote,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  for (final (i, v) in _variants.indexed)
                    _VariantEditor(
                      key: v.key,
                      index: i,
                      draft: v,
                      baseUnit: _baseUnit,
                      kind: _kind,
                      units: units,
                      onScan: () => _scanInto(v),
                      owner: owner,
                      canRemove: _variants.length > 1,
                      onChanged: () => setState(() {}),
                      onRemove: () => setState(() {
                        _variants.removeAt(i).dispose();
                      }),
                      onCalculator: () => _openCalculator(v),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('add-variant'),
                    onPressed: () => setState(() {
                      final d = _VariantDraft.empty(_baseUnit);
                      if (!_merch) d.qty.text = '1';
                      _variants.add(d);
                    }),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addVariant),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('form-cancel'),
                    onPressed: _writing ? null : _close,
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('form-save'),
                    onPressed: _writing ? null : _save,
                    child: _writing
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Editable state of one size row.
class _VariantDraft {
  _VariantDraft._({
    required this.unit,
    required this.bulkUnit,
    this.id,
    this.version,
    String label = '',
    String qty = '',
    String price = '',
    String barcode = '',
  }) : label = TextEditingController(text: label),
       qty = TextEditingController(text: qty),
       price = TextEditingController(text: price),
       barcode = TextEditingController(text: barcode);

  factory _VariantDraft.empty(BaseUnit base, {String barcode = ''}) =>
      _VariantDraft._(
        unit: QuantityUnit.forBase(base).first,
        bulkUnit: QuantityUnit.forBase(base).last,
        barcode: barcode,
      );

  factory _VariantDraft.from(VariantDetail v, BaseUnit base) {
    final unit = QuantityUnit.bestFor(base, v.baseQuantity);
    final d = _VariantDraft._(
      id: v.id,
      version: v.version,
      unit: unit,
      bulkUnit: QuantityUnit.forBase(base).last,
      label: v.label,
      qty: unit.format(v.baseQuantity),
      price: Centavos.toInputText(v.sellingPriceCentavos),
      barcode: v.barcode ?? '',
    );
    if (v.cost != null) d.applyCost(v.cost!, base);
    final pricing = v.pricing;
    if (pricing != null) {
      d.pricingMode = pricing.mode;
      d.pricingUnitId = pricing.unitId;
      String money(int? c) => c == null ? '' : Centavos.toInputText(c);
      d.manualMin.text = money(pricing.manualMinCentavos);
      d.manualMax.text = money(pricing.manualMaxCentavos);
    }
    return d;
  }

  final String? id;
  final int? version;
  final Key key = UniqueKey();
  final TextEditingController label;
  final TextEditingController qty;
  final TextEditingController price;
  final TextEditingController barcode;
  QuantityUnit unit;

  /// null = cost unknown.
  CostMode? costMode;
  final unitCost = TextEditingController();
  final bulkCost = TextEditingController();
  final bulkQty = TextEditingController();
  final packaging = TextEditingController();
  QuantityUnit bulkUnit;

  // Service/charge pricing (unused for merchandise).
  ServicePricingMode pricingMode = ServicePricingMode.fixed;
  String? pricingUnitId;
  final manualMin = TextEditingController();
  final manualMax = TextEditingController();

  static int? _optionalMoney(TextEditingController c) =>
      c.text.trim().isEmpty ? null : Centavos.tryParsePeso(c.text);

  ServicePricingConfig pricing() => ServicePricingConfig(
    mode: pricingMode,
    unitId: pricingMode.needsUnit ? pricingUnitId : null,
    manualMinCentavos: pricingMode == ServicePricingMode.manual
        ? _optionalMoney(manualMin)
        : null,
    manualMaxCentavos: pricingMode == ServicePricingMode.manual
        ? _optionalMoney(manualMax)
        : null,
  );

  void applyCost(VariantCost c, BaseUnit base) {
    costMode = c.mode;
    String money(int? v) => v == null ? '' : Centavos.toInputText(v);
    unitCost.text = money(c.unitCostCentavos);
    bulkCost.text = money(c.bulkCostCentavos);
    if (c.bulkQuantity != null) {
      bulkUnit = QuantityUnit.bestFor(base, c.bulkQuantity!);
      bulkQty.text = bulkUnit.format(c.bulkQuantity!);
    }
    packaging.text = c.packagingCostCentavos == 0
        ? ''
        : money(c.packagingCostCentavos);
  }

  void resetUnits(BaseUnit base) {
    unit = QuantityUnit.forBase(base).first;
    bulkUnit = QuantityUnit.forBase(base).last;
  }

  int? get _packaging =>
      packaging.text.trim().isEmpty ? 0 : Centavos.tryParsePeso(packaging.text);

  /// Parsed cost; null when unknown. Form validators reject bad text first.
  VariantCost? cost() => switch (costMode) {
    null => null,
    CostMode.unit => VariantCost.unit(
      unitCostCentavos: Centavos.tryParsePeso(unitCost.text)!,
      packagingCostCentavos: _packaging!,
    ),
    CostMode.bulk => VariantCost.bulk(
      bulkCostCentavos: Centavos.tryParsePeso(bulkCost.text)!,
      bulkQuantity: bulkUnit.parse(bulkQty.text)!,
      packagingCostCentavos: _packaging!,
    ),
  };

  String snapshot() => [
    label.text,
    qty.text,
    unit.name,
    price.text,
    barcode.text,
    costMode?.name,
    unitCost.text,
    bulkCost.text,
    bulkQty.text,
    bulkUnit.name,
    packaging.text,
    pricingMode.code,
    pricingUnitId,
    manualMin.text,
    manualMax.text,
  ].join('\u0002');

  void dispose() {
    for (final c in [
      label,
      qty,
      price,
      barcode,
      unitCost,
      bulkCost,
      bulkQty,
      packaging,
      manualMin,
      manualMax,
    ]) {
      c.dispose();
    }
  }
}

class _VariantEditor extends StatelessWidget {
  const _VariantEditor({
    required this.index,
    required this.draft,
    required this.baseUnit,
    required this.kind,
    required this.units,
    required this.onScan,
    required this.owner,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    required this.onCalculator,
    super.key,
  });

  final int index;
  final _VariantDraft draft;
  final BaseUnit baseUnit;
  final SellableKind kind;
  final List<UnitDef> units;
  final VoidCallback onScan;
  final bool owner;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  final VoidCallback onCalculator;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final d = draft;
    final money = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₱]')),
    ];
    String? moneyRequired(String? v) =>
        Centavos.tryParsePeso(v ?? '') == null ? l10n.errInvalidAmount : null;
    String? moneyOptional(String? v) =>
        (v ?? '').trim().isEmpty ? null : moneyRequired(v);

    Widget unitPicker(QuantityUnit value, ValueChanged<QuantityUnit> set) =>
        DropdownButton<QuantityUnit>(
          value: value,
          onChanged: (u) {
            set(u!);
            onChanged();
          },
          items: [
            for (final u in QuantityUnit.forBase(baseUnit))
              DropdownMenuItem(value: u, child: Text(u.symbol)),
          ],
        );

    final estimate = () {
      if (!owner || d.costMode == null) return null;
      final qty = d.unit.parse(d.qty.text);
      final price = Centavos.tryParsePeso(d.price.text);
      if (qty == null || price == null) return null;
      try {
        return ProfitEstimate.of(
          sellingPriceCentavos: price,
          exactCost: d.cost()?.exactCost(qty),
        );
      } on Object {
        return null;
      }
    }();

    final merch = kind == SellableKind.merchandise;
    final mode = d.pricingMode;
    final unitChoices = [
      for (final u in units)
        if (u.dimension == mode.unitDimension) u,
    ];
    final unit = unitChoices.where((u) => u.id == d.pricingUnitId).firstOrNull;
    final priceLabel = switch (mode) {
      _ when merch => l10n.fieldSellingPrice,
      ServicePricingMode.fixed => l10n.fieldSellingPrice,
      ServicePricingMode.manual => l10n.fieldSuggestedAmount,
      _ => l10n.fieldRatePer(
        unit == null ? l10n.fieldPricingUnit : unitName(l10n, unit),
      ),
    };

    // A worked example, e.g. "Example: 5 page = ₱15.00" or
    // "Example: 30 minute = ₱5.00".
    final preview = () {
      if (merch || unit == null) return null;
      final rate = Centavos.tryParsePeso(d.price.text);
      if (rate == null) return null;
      final (qty, qtyUnit) = mode == ServicePricingMode.perDuration
          ? (30, l10n.unitMinute)
          : (5 * unit.factor, unitName(l10n, unit));
      try {
        final q = ServiceQuote.compute(
          config: d.pricing(),
          rateCentavos: rate,
          quantity: qty,
          unit: unit,
        );
        return l10n.servicePreview(
          mode == ServicePricingMode.perDuration ? '$qty' : '5',
          qtyUnit,
          Centavos.formatPeso(q.totalCentavos),
        );
      } on Object {
        return null;
      }
    }();

    List<Widget> pricingFields() => [
      DropdownButtonFormField<ServicePricingMode>(
        key: Key('variant-$index-pricing-mode'),
        initialValue: mode,
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.fieldPricingMode),
        items: [
          for (final m in ServicePricingMode.values)
            // A charge is never billed by time.
            if (kind == SellableKind.service ||
                m != ServicePricingMode.perDuration)
              DropdownMenuItem(
                value: m,
                child: Text(pricingModeLabel(l10n, m)),
              ),
        ],
        onChanged: (m) {
          d.pricingMode = m!;
          if (d.pricingUnitId != null &&
              !units.any(
                (u) =>
                    u.id == d.pricingUnitId && u.dimension == m.unitDimension,
              )) {
            d.pricingUnitId = null;
          }
          onChanged();
        },
      ),
      if (mode.needsUnit) ...[
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: Key('variant-$index-pricing-unit'),
          initialValue: unit?.id,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.fieldPricingUnit),
          items: [
            for (final u in unitChoices)
              DropdownMenuItem(value: u.id, child: Text(unitName(l10n, u))),
          ],
          validator: (id) => id == null ? l10n.errInvalidUnit : null,
          onChanged: (id) {
            d.pricingUnitId = id;
            onChanged();
          },
        ),
      ],
      if (mode == ServicePricingMode.manual) ...[
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: Key('variant-$index-manual-min'),
                controller: d.manualMin,
                onChanged: (_) => onChanged(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: money,
                decoration: InputDecoration(
                  labelText: l10n.fieldManualMin,
                  prefixText: '₱ ',
                ),
                validator: moneyOptional,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                key: Key('variant-$index-manual-max'),
                controller: d.manualMax,
                onChanged: (_) => onChanged(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: money,
                decoration: InputDecoration(
                  labelText: l10n.fieldManualMax,
                  prefixText: '₱ ',
                ),
                validator: moneyOptional,
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 12),
    ];

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.variantHeading(index + 1),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: l10n.removeVariant(
                      d.label.text.trim().isEmpty
                          ? l10n.variantHeading(index + 1)
                          : d.label.text.trim(),
                    ),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onRemove,
                  ),
              ],
            ),
            TextFormField(
              key: Key('variant-$index-label'),
              controller: d.label,
              onChanged: (_) => onChanged(),
              decoration: InputDecoration(labelText: l10n.fieldLabel),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.errBlankLabel : null,
            ),
            const SizedBox(height: 12),
            if (!merch) ...pricingFields(),
            if (merch)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: Key('variant-$index-qty'),
                      controller: d.qty,
                      onChanged: (_) => onChanged(),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.fieldQuantity,
                      ),
                      validator: (v) => d.unit.parse(v ?? '') == null
                          ? l10n.errInvalidQuantity
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  unitPicker(d.unit, (u) => d.unit = u),
                ],
              ),
            const SizedBox(height: 12),
            TextFormField(
              key: Key('variant-$index-price'),
              controller: d.price,
              onChanged: (_) => onChanged(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: money,
              decoration: InputDecoration(
                labelText: priceLabel,
                prefixText: '₱ ',
              ),
              validator: moneyRequired,
            ),
            if (preview != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    preview,
                    key: Key('variant-$index-service-preview'),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
            if (kind != SellableKind.service) ...[
              const SizedBox(height: 12),
              TextFormField(
                key: Key('variant-$index-barcode'),
                controller: d.barcode,
                onChanged: (_) => onChanged(),
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  labelText: l10n.fieldBarcodeOptional,
                  suffixIcon: IconButton(
                    key: Key('variant-$index-scan'),
                    tooltip: l10n.scanTitle,
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: onScan,
                  ),
                ),
              ),
            ],
            if (owner) ...[
              const SizedBox(height: 16),
              Text(l10n.costSection, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<CostMode?>(
                segments: [
                  ButtonSegment(value: null, label: Text(l10n.costUnknown)),
                  ButtonSegment(
                    value: CostMode.unit,
                    label: Text(l10n.costModeUnit),
                  ),
                  ButtonSegment(
                    value: CostMode.bulk,
                    label: Text(l10n.costModeBulk),
                  ),
                ],
                selected: {d.costMode},
                onSelectionChanged: (s) {
                  d.costMode = s.single;
                  onChanged();
                },
              ),
              if (d.costMode == CostMode.unit) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: Key('variant-$index-unit-cost'),
                  controller: d.unitCost,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: money,
                  decoration: InputDecoration(
                    labelText: l10n.fieldUnitCost,
                    prefixText: '₱ ',
                  ),
                  validator: moneyRequired,
                ),
              ],
              if (d.costMode == CostMode.bulk) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: Key('variant-$index-bulk-cost'),
                  controller: d.bulkCost,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: money,
                  decoration: InputDecoration(
                    labelText: l10n.fieldBulkCost,
                    prefixText: '₱ ',
                  ),
                  validator: moneyRequired,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: Key('variant-$index-bulk-qty'),
                        controller: d.bulkQty,
                        onChanged: (_) => onChanged(),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.fieldBulkQuantity,
                        ),
                        validator: (v) {
                          final bulk = d.bulkUnit.parse(v ?? '');
                          if (bulk == null) return l10n.errInvalidQuantity;
                          final portion = d.unit.parse(d.qty.text);
                          if (portion != null && portion > bulk) {
                            return l10n.errPortionExceedsBulk;
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    unitPicker(d.bulkUnit, (u) => d.bulkUnit = u),
                  ],
                ),
              ],
              if (d.costMode != null) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: Key('variant-$index-packaging'),
                  controller: d.packaging,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: money,
                  decoration: InputDecoration(
                    labelText: l10n.fieldPackagingCost,
                    prefixText: '₱ ',
                    helperText: l10n.packagingNote,
                    helperMaxLines: 4,
                  ),
                  validator: moneyOptional,
                ),
              ],
              const SizedBox(height: 8),
              if (estimate != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    estimate.belowCost
                        ? l10n.belowCostWarning
                        : l10n.profitSummary(
                            Centavos.formatPeso(estimate.costCentavos!),
                            Centavos.formatPeso(estimate.profitCentavos!),
                            estimate.marginBasisPoints == null
                                ? '—'
                                : formatBasisPoints(
                                    estimate.marginBasisPoints!,
                                  ),
                          ),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: estimate.belowCost
                          ? theme.colorScheme.error
                          : null,
                    ),
                  ),
                )
              else if (d.costMode == null)
                Text(l10n.profitUnknown, style: theme.textTheme.bodyMedium),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('variant-$index-calculator'),
                  onPressed: onCalculator,
                  icon: const Icon(Icons.calculate_outlined),
                  label: Text(l10n.openCalculator),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.text, super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
