import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money/centavos.dart';
import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../sales/presentation/sales_format.dart';
import '../domain/credit_models.dart';
import '../domain/customer_records.dart';
import 'credit_providers.dart';

/// Create or edit a customer. Only the name is required. The credit limit
/// is shown in owner mode only. Returns the customer ID when saved.
class CustomerFormDrawer extends ConsumerStatefulWidget {
  const CustomerFormDrawer({this.existing, this.initialName, super.key});

  final CustomerDetail? existing;

  /// Prefilled name (quick registration from the checkout).
  final String? initialName;

  @override
  ConsumerState<CustomerFormDrawer> createState() => _CustomerFormDrawerState();
}

class _CustomerFormDrawerState extends ConsumerState<CustomerFormDrawer> {
  late final _name = TextEditingController(
    text: widget.existing?.name ?? widget.initialName ?? '',
  );
  late final _alias = TextEditingController(text: widget.existing?.alias);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late final _limit = TextEditingController(
    text: widget.existing?.creditLimitCentavos == null
        ? ''
        : Centavos.toInputText(widget.existing!.creditLimitCentavos!),
  );
  late int? _term = widget.existing?.termDays;
  var _duplicates = 0;
  var _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkDuplicates();
  }

  @override
  void dispose() {
    for (final c in [_name, _alias, _phone, _notes, _limit]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _checkDuplicates() async {
    final n = await ref
        .read(customerRepositoryProvider)
        .sameNameCount(_name.text, excludeId: widget.existing?.id);
    if (mounted) setState(() => _duplicates = n);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final limitText = _limit.text.trim();
    final limit = limitText.isEmpty ? null : Centavos.tryParsePeso(limitText);
    if (limitText.isNotEmpty && limit == null) {
      return setState(
        () => _error = creditErrorText(l10n, CreditError.invalidLimit),
      );
    }
    final owner = ref.read(ownerModeProvider);
    final input = CustomerInput(
      name: _name.text,
      alias: _alias.text,
      phone: _phone.text,
      notes: _notes.text,
      // Attendant mode never changes the limit it cannot see.
      creditLimitCentavos: owner ? limit : widget.existing?.creditLimitCentavos,
      termDays: _term,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(customerRepositoryProvider);
    try {
      final e = widget.existing;
      final String id;
      if (e == null) {
        id = await repo.create(input);
      } else {
        await repo.update(e.id, e.version, input);
        id = e.id;
      }
      if (mounted) Navigator.of(context).pop(id);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = saleErrorText(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final owner = ref.watch(ownerModeProvider);
    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeaderBar(
            title: widget.existing == null
                ? l10n.custFormTitleNew
                : l10n.custFormTitleEdit,
            closeLabel: l10n.close,
            onClose: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              key: const Key('customer-form'),
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  key: const Key('customer-name'),
                  controller: _name,
                  maxLength: CustomerLimits.maxName,
                  textCapitalization: TextCapitalization.words,
                  style: theme.textTheme.titleLarge,
                  decoration: InputDecoration(labelText: l10n.custName),
                  onChanged: (_) => _checkDuplicates(),
                ),
                if (_duplicates > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.custDuplicate,
                            key: const Key('customer-duplicate'),
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                TextField(
                  key: const Key('customer-alias'),
                  controller: _alias,
                  maxLength: CustomerLimits.maxAlias,
                  decoration: InputDecoration(labelText: l10n.custAlias),
                ),
                TextField(
                  key: const Key('customer-phone'),
                  controller: _phone,
                  maxLength: CustomerLimits.maxPhone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: l10n.custPhone),
                ),
                TextField(
                  key: const Key('customer-notes'),
                  controller: _notes,
                  maxLength: CustomerLimits.maxNotes,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l10n.custNotes),
                ),
                const SizedBox(height: 8),
                Text(l10n.custTerm, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in const [null, 7, 15, 30])
                      ChoiceChip(
                        key: Key('customer-term-${d ?? 'none'}'),
                        padding: const EdgeInsets.all(10),
                        label: Text(
                          d == null ? l10n.custTermNone : l10n.custTermDays(d),
                        ),
                        selected: _term == d,
                        onSelected: (_) => setState(() => _term = d),
                      ),
                  ],
                ),
                if (owner) ...[
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('customer-limit'),
                    controller: _limit,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.custLimit,
                      helperText: l10n.custLimitHelp,
                      helperMaxLines: 3,
                      prefixText: '₱ ',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.custOwnerNote, style: theme.textTheme.bodyMedium),
                ],
                if (_error != null) SaleErrorText(_error!),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('customer-save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                  ),
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.custSave),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
