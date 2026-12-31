import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../routes/sc_routes.dart';
import '../theme/switch_control_theme.dart';
import 'sc_card.dart';

/// Feature navigation cards grid linking directly to core SwitchControl modules.
class ScFeatureCardsGrid extends StatelessWidget {
  const ScFeatureCardsGrid({
    super.key,
    required this.columns,
    required this.spacing,
    required this.highContrast,
    required this.reduceMotion,
    required this.onNavigate,
  });

  final int columns;
  final double spacing;
  final bool highContrast;
  final bool reduceMotion;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    final features = [
      (
        icon: LucideIcons.scan,
        title: 'Smart Scanning',
        subtitle: 'Auto, manual, or dwell modes with live timing control',
        badge: 'Interactive',
        tabIndex: ScRoutes.scan,
      ),
      (
        icon: LucideIcons.messageSquare,
        title: 'Communication',
        subtitle: 'Large quick-speak AAC phrase board & caregiver contacts',
        badge: 'Speech',
        tabIndex: ScRoutes.communication,
      ),
      (
        icon: LucideIcons.music,
        title: 'Media Controls',
        subtitle: 'Oversized playback and volume steppers for easy control',
        badge: 'Audio',
        tabIndex: ScRoutes.media,
      ),
      (
        icon: LucideIcons.house,
        title: 'Smart Home',
        subtitle: 'Manage lights, fan, thermostat, door lock & scenes',
        badge: 'Home',
        tabIndex: ScRoutes.smartHome,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1) - 0.5) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final feature in features)
              SizedBox(
                width: itemWidth,
                child: ScCard(
                  padding: const EdgeInsets.all(18),
                  highContrast: highContrast,
                  reduceMotion: reduceMotion,
                  onTap: () => onNavigate(feature.tabIndex),
                  semanticLabel:
                      '${feature.title}. ${feature.subtitle}. Open feature.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [c.heroMid, c.purple],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              feature.icon,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 18,
                            color: c.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        feature.badge.toUpperCase(),
                        style: textTheme.labelMedium?.copyWith(
                          color: c.purple,
                          fontSize: 11,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        feature.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        feature.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
