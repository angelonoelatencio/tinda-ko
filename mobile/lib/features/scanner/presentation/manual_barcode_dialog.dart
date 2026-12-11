import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../products/domain/product_models.dart' show ProductNormalizer;
import '../domain/barcode_codes.dart';

/// Typed fallback when the camera is unavailable or a label will not scan.
/// Returns the code exactly as typed (trimmed; leading zeros kept).
Future<String?> showManualBarcodeDialog(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (_) => const _ManualBarcodeDialog(),
    );

class _ManualBarcodeDialog extends StatefulWidget {
  const _ManualBarcodeDialog();

  @override
  State<_ManualBarcodeDialog> createState() => _ManualBarcodeDialogState();
}

class _ManualBarcodeDialogState extends State<_ManualBarcodeDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = BarcodeCodes.normalize(_controller.text);
    if (code == null || code.contains(' ')) {
      setState(
        () => _error = AppLocalizations.of(context).errInvalidBarcodeText,
      );
      return;
    }
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.scanTypeManually),
      content: TextField(
        key: const Key('manual-barcode-field'),
        controller: _controller,
        autofocus: true,
        maxLength: ProductNormalizer.maxBarcodeLength,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
        keyboardType: TextInputType.visiblePassword, // digits + letters
        decoration: InputDecoration(
          labelText: l10n.fieldBarcode,
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('manual-barcode-ok'),
          onPressed: _submit,
          child: Text(l10n.scanUse),
        ),
      ],
    );
  }
}
