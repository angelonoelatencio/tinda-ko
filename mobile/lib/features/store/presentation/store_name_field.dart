import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/store_repository.dart';

/// Text of a refused store name.
String storeNameErrorText(AppLocalizations l10n, StoreNameException e) =>
    switch (e.code) {
      StoreNameError.blank => l10n.storeNameBlank,
      StoreNameError.tooLong => l10n.storeNameTooLong(
        StoreRepository.maxNameLength,
      ),
    };

class StoreNameField extends StatelessWidget {
  const StoreNameField({
    required this.controller,
    required this.onSubmitted,
    this.errorText,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('store-name'),
      controller: controller,
      autofocus: true,
      maxLength: StoreRepository.maxNameLength,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: l10n.storeNameLabel,
        errorText: errorText,
        errorMaxLines: 3,
      ),
    );
  }
}
