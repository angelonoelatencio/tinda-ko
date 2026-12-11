import 'package:material_ui/material_ui.dart';

/// A full-width notice with an icon and text, so meaning never depends on
/// color alone.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.icon,
    required this.text,
    this.emphasized = false,
  });

  final IconData icon;
  final String text;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = emphasized
        ? scheme.tertiaryContainer
        : scheme.secondaryContainer;
    final foreground = emphasized
        ? scheme.onTertiaryContainer
        : scheme.onSecondaryContainer;

    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: foreground.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(icon, color: foreground, size: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
