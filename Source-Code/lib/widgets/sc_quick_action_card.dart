import 'package:material_ui/material_ui.dart';

import '../theme/switch_control_theme.dart';
import 'sc_card.dart';

/// Tactile large-target accessibility quick action card with Lucide icon.
class ScQuickActionCard extends StatelessWidget {
  const ScQuickActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
    this.highContrast = false,
    this.reduceMotion = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;
  final bool highContrast;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 112),
      child: ScCard(
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        selected: highlighted,
        highContrast: highContrast,
        reduceMotion: reduceMotion,
        semanticLabel: '$label. $subtitle',
        semanticHint: 'Double tap to run this accessibility action',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: highlighted ? c.purple : c.purpleSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: highlighted ? Colors.white : c.purple,
                size: 22,
              ),
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
