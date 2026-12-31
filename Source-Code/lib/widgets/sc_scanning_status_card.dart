import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/accessibility_models.dart';
import '../theme/switch_control_theme.dart';
import 'sc_card.dart';
import 'sc_icon_helpers.dart';
import 'sc_status_pill.dart';

/// Dashboard live scanning status card with animated mini-preview strip.
class ScScanningStatusCard extends StatefulWidget {
  const ScScanningStatusCard({
    super.key,
    required this.settings,
    required this.onOpenScanner,
    required this.onToggleMaster,
  });

  final SwitchControlSettings settings;
  final VoidCallback onOpenScanner;
  final ValueChanged<bool> onToggleMaster;

  @override
  State<ScScanningStatusCard> createState() => _ScScanningStatusCardState();
}

class _ScScanningStatusCardState extends State<ScScanningStatusCard> {
  static const _previewItems = [
    (label: 'Home', icon: LucideIcons.house),
    (label: 'Speak', icon: LucideIcons.volume2),
    (label: 'Next', icon: LucideIcons.arrowRight),
    (label: 'Select', icon: LucideIcons.circleCheck),
  ];

  Timer? _timer;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant ScScanningStatusCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.masterEnabled != widget.settings.masterEnabled ||
        oldWidget.settings.scanIntervalSec != widget.settings.scanIntervalSec ||
        oldWidget.settings.reduceMotion != widget.settings.reduceMotion) {
      _syncTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!widget.settings.masterEnabled) return;
    final intervalMs =
        (widget.settings.scanIntervalSec * 1000).round().clamp(600, 4500);
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      setState(() => _activeIndex = (_activeIndex + 1) % _previewItems.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final settings = widget.settings;
    final active = settings.masterEnabled;
    final disableAnim =
        settings.reduceMotion || MediaQuery.disableAnimationsOf(context);

    return ScCard(
      highContrast: settings.highContrast,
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
                  color: active ? c.purpleSoft : c.warningSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  scanModeIcon(settings.scanMode),
                  color: active ? c.purple : c.warning,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Scanning Status', style: textTheme.titleLarge),
                    Text(
                      active
                          ? '${settings.scanMode.label} rhythm running smoothly'
                          : 'Scanning is paused — resume anytime',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ScStatusPill(
                label: active ? 'Live' : 'Paused',
                showDot: true,
                foreground: active ? c.success : c.warning,
                background: active ? c.successSoft : c.warningSoft,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surfaceSubtle,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LIVE FOCUS PREVIEW',
                  style: textTheme.labelMedium?.copyWith(
                    color: c.textSecondary,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < _previewItems.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: AnimatedContainer(
                          duration: disableAnim
                              ? Duration.zero
                              : SwitchControlTheme.fastMotion,
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: active && i == _activeIndex
                                ? c.purpleSoft
                                : c.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: active && i == _activeIndex
                                  ? c.purple
                                  : c.border,
                              width: active && i == _activeIndex ? 2.2 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _previewItems[i].icon,
                                size: 18,
                                color: active && i == _activeIndex
                                    ? c.purple
                                    : c.textSecondary,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _previewItems[i].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: active && i == _activeIndex
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: active && i == _activeIndex
                                      ? c.purple
                                      : c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              ScStatusPill(
                icon: LucideIcons.timer,
                label: 'Scan ${settings.scanIntervalSec.toStringAsFixed(1)}s',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
              ScStatusPill(
                icon: LucideIcons.focus,
                label: 'Dwell ${settings.dwellSec.toStringAsFixed(1)}s',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
              ScStatusPill(
                icon: LucideIcons.clock,
                label: 'Repeat ${settings.repeatDelaySec.toStringAsFixed(1)}s',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: widget.onOpenScanner,
                icon: const Icon(LucideIcons.scan, size: 18),
                label: const Text('Open Full Scanner'),
              ),
              OutlinedButton.icon(
                onPressed: () => widget.onToggleMaster(!active),
                icon: Icon(
                  active ? LucideIcons.pause : LucideIcons.play,
                  size: 18,
                ),
                label: Text(active ? 'Pause Scanning' : 'Resume Scanning'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
