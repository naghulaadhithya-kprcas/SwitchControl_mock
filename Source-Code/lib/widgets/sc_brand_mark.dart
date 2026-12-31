import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/switch_control_theme.dart';

/// Rounded navy-to-purple emblem for SwitchControl branding.
class ScBrandMark extends StatelessWidget {
  const ScBrandMark({
    super.key,
    this.size = 44,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.heroMid, c.purple],
        ),
        borderRadius: BorderRadius.circular(size * 0.31),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: c.purple.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Icon(
        LucideIcons.accessibility,
        color: Colors.white,
        size: size * 0.52,
      ),
    );
  }
}
