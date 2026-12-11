import 'package:material_ui/material_ui.dart';

/// Opens [builder] as a drawer sliding in from the right. Full width on
/// narrow phones, 480dp otherwise. With [dismissible] false the scrim does
/// not close it, so the content can confirm unsaved changes (PopScope).
Future<T?> showSideDrawer<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final l10n = MaterialLocalizations.of(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: l10n.modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) {
      final width = MediaQuery.sizeOf(context).width;
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: width < 600 ? width : 480,
          height: double.infinity,
          child: Material(
            elevation: 16,
            child: SafeArea(child: Builder(builder: builder)),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
      child: child,
    ),
  );
}

/// Heading row used at the top of every drawer: title + labeled close.
class DrawerHeaderBar extends StatelessWidget {
  const DrawerHeaderBar({
    required this.title,
    required this.closeLabel,
    required this.onClose,
    super.key,
  });

  final String title;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        IconButton(
          tooltip: closeLabel,
          icon: const Icon(Icons.close),
          onPressed: onClose,
        ),
      ],
    ),
  );
}
