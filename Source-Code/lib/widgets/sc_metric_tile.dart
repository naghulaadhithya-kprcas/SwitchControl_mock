import 'package:material_ui/material_ui.dart';

import '../theme/switch_control_theme.dart';
import 'sc_card.dart';

/// Compact navy/purple executive metric card with icon badge and tabular value.
class ScMetricTile extends StatelessWidget {
  const ScMetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.accentBackground,
    this.highContrast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final Color accentBackground;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = context.scColors;

    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: ScCard(
        padding: const EdgeInsets.all(16),
        highContrast: highContrast,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accentBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accentColor, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
