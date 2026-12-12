import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/side_drawer.dart';
import '../../../l10n/app_localizations.dart';
import '../../inventory/presentation/inventory_providers.dart';
import '../data/sales_repository.dart';
import 'sales_format.dart';
import 'sales_providers.dart';

/// Bawiin: undo a whole sale ([refundId] null) or one deposit refund.
/// Needs a reason and both physical confirmations.
class SaleReversalDrawer extends ConsumerStatefulWidget {
  const SaleReversalDrawer({
    required this.saleId,
    required this.title,
    this.refundId,
    super.key,
  });

  final String saleId;
  final String? refundId;
  final String title;

  @override
  ConsumerState<SaleReversalDrawer> createState() => _SaleReversalDrawerState();
}

class _SaleReversalDrawerState extends ConsumerState<SaleReversalDrawer> {
  final _operationId = newOperationId();
  final _reason = TextEditingController();
  var _goods = false;
  var _money = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    final repo = ref.read(salesRepositoryProvider);
    final cmd = ReversalCommand(
      operationId: _operationId,
      targetId: widget.refundId ?? widget.saleId,
      reason: _reason.text,
      goodsReturned: _goods,
      moneyReturned: _money,
    );
    try {
      if (widget.refundId != null) {
        await repo.reverseRefund(cmd);
      } else {
        await repo.reverseSale(cmd);
      }
      if (mounted) Navigator.of(context).pop(true);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DrawerHeaderBar(
          title: widget.title,
          closeLabel: l10n.close,
          onClose: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: ListView(
            key: const Key('reversal-form'),
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.refundId == null)
                Text(l10n.reverseWarning, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                key: const Key('reversal-reason'),
                controller: _reason,
                maxLength: 200,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l10n.reverseReason),
              ),
              CheckboxListTile(
                key: const Key('reversal-goods'),
                value: _goods,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  widget.refundId == null
                      ? l10n.reverseGoods
                      : l10n.refundBottlesReceived,
                ),
                onChanged: (v) => setState(() => _goods = v ?? false),
              ),
              CheckboxListTile(
                key: const Key('reversal-money'),
                value: _money,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.reverseMoney),
                onChanged: (v) => setState(() => _money = v ?? false),
              ),
              if (_error != null) SaleErrorText(_error!),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            key: const Key('reversal-save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed:
                _saving || !_goods || !_money || _reason.text.trim().isEmpty
                ? null
                : _save,
            icon: const Icon(Icons.undo),
            label: Text(widget.title),
          ),
        ),
      ],
    );
  }
}
