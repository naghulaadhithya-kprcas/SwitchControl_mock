import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/accessibility_models.dart';
import '../theme/switch_control_theme.dart';
import 'sc_card.dart';
import 'sc_icon_helpers.dart';
import 'sc_status_pill.dart';

/// Connected input devices card with status pills, battery telemetry, and test triggers.
class ScConnectedDevicesCard extends StatelessWidget {
  const ScConnectedDevicesCard({
    super.key,
    required this.switches,
    required this.highContrast,
    required this.onTestSwitch,
    required this.onManageAll,
  });

  final List<AccessibilitySwitch> switches;
  final bool highContrast;
  final ValueChanged<AccessibilitySwitch> onTestSwitch;
  final VoidCallback onManageAll;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final preview = switches.take(4).toList();
    final onlineCount = switches.where((s) => s.enabled).length;

    return ScCard(
      highContrast: highContrast,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.purpleSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  LucideIcons.keyboard,
                  size: 20,
                  color: c.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Connected Input Devices', style: textTheme.titleLarge),
                    Text(
                      '$onlineCount active • ${switches.length} total paired',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onManageAll,
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (preview.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No input devices paired yet. Tap Manage to add your first switch.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            for (var i = 0; i < preview.length; i++) ...[
              if (i > 0) Divider(height: 20, color: c.border),
              _DeviceRow(
                sw: preview[i],
                onTest: preview[i].enabled ? () => onTestSwitch(preview[i]) : null,
              ),
            ],
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.sw, required this.onTest});

  final AccessibilitySwitch sw;
  final VoidCallback? onTest;

  String _relative(DateTime? dt) {
    if (dt == null) return 'Not used yet';
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: sw.enabled ? c.surfaceSubtle : c.surfaceSubtle.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: c.border),
          ),
          child: Icon(
            switchSourceIcon(sw.source),
            size: 19,
            color: sw.enabled ? c.purple : c.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      sw.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (sw.batteryPercent != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '${sw.batteryPercent}%',
                      style: textTheme.bodySmall?.copyWith(
                        color: c.success,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ScStatusPill(
                    label: sw.enabled ? sw.connectionLabel : 'Paused',
                    showDot: true,
                    foreground: sw.enabled ? c.success : c.textSecondary,
                    background: sw.enabled ? c.successSoft : c.surfaceSubtle,
                  ),
                  Text(
                    '${sw.action.label} • ${_relative(sw.lastTriggered)}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          enabled: onTest != null,
          label: 'Test ${sw.name}',
          child: OutlinedButton(
            onPressed: onTest,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(56, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: const Text('Test'),
          ),
        ),
      ],
    );
  }
}
