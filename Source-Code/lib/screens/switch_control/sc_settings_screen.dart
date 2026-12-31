import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';
import '../../widgets/sc_timing_stepper.dart';

/// Complete accessibility settings with local SharedPreferences persistence.
class ScSettingsScreen extends StatefulWidget {
  const ScSettingsScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScSettingsScreen> createState() => _ScSettingsScreenState();
}

class _ScSettingsScreenState extends State<ScSettingsScreen> {
  bool _pulseActive = false;

  void _triggerVisualPreview() {
    setState(() => _pulseActive = true);
    widget.onAnnounce('Visual feedback pulse previewed');
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _pulseActive = false);
    });
  }

  String _formatSavedTime(DateTime? dt) {
    if (dt == null) return 'Saved locally';
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return 'Saved $h:$m:$s';
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores default switches, profiles, timing preferences, and theme settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.resetDemoData();
      widget.onAnnounce('Default SwitchControl settings restored');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final disableAnim =
        settings.reduceMotion || MediaQuery.disableAnimationsOf(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                isWide ? 28 : 18,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Accessibility Settings',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'All preferences save automatically to this device.',
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ScStatusPill(
                      icon: LucideIcons.circleCheck,
                      label: _formatSavedTime(controller.lastSavedAt),
                      foreground: c.success,
                      background: c.successSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Scan Speed',
                  subtitle: 'Control how quickly the focus highlight moves',
                ),
                const SizedBox(height: 12),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScTimingStepper(
                        icon: LucideIcons.timer,
                        title: 'Scan Interval',
                        subtitle: 'Time each control stays highlighted',
                        value: settings.scanIntervalSec,
                        valueLabel:
                            '${settings.scanIntervalSec.toStringAsFixed(1)}s',
                        min: SwitchControlConstants.minScanIntervalSec,
                        max: SwitchControlConstants.maxScanIntervalSec,
                        step: 0.1,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(scanIntervalSec: v),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset in const [
                            (0.8, 'Fast (0.8s)'),
                            (1.4, 'Balanced (1.4s)'),
                            (2.5, 'Relaxed (2.5s)'),
                          ])
                            ChoiceChip(
                              label: Text(preset.$2),
                              selected: (settings.scanIntervalSec - preset.$1)
                                      .abs() <
                                  0.05,
                              onSelected: (_) {
                                controller.updateSettings(
                                  (s) => s.copyWith(scanIntervalSec: preset.$1),
                                );
                                widget.onAnnounce(
                                  'Scan speed set to ${preset.$2}',
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Display & Readability',
                  subtitle: 'High contrast, large text, theme, and reduced motion',
                ),
                const SizedBox(height: 12),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme Mode', style: textTheme.titleMedium),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(LucideIcons.monitor, size: 17),
                              label: Text('System'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(LucideIcons.sun, size: 17),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(LucideIcons.moon, size: 17),
                              label: Text('Dark'),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (selection) {
                            controller.setThemeMode(selection.first);
                            widget.onAnnounce(
                              'Theme changed to ${selection.first.name}',
                            );
                          },
                        ),
                      ),
                      Divider(height: 28, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.contrast,
                        title: 'High Contrast',
                        subtitle: 'Strengthen borders and text contrast everywhere',
                        value: settings.highContrast,
                        onChanged: (v) {
                          controller.toggleHighContrast(v);
                          widget.onAnnounce(
                            v ? 'High contrast enabled' : 'Standard contrast',
                          );
                        },
                      ),
                      Divider(height: 22, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.type,
                        title: 'Large Text',
                        subtitle: 'Enlarge labels and controls across all pages',
                        value: settings.largeTextEnabled,
                        onChanged: (v) {
                          controller.toggleLargeText(v);
                          widget.onAnnounce(
                            v ? 'Large text enabled' : 'Standard text size',
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in const [
                            (1.0, 'Standard (1.0×)'),
                            (1.15, 'Large (1.15×)'),
                            (1.3, 'Extra Large (1.3×)'),
                          ])
                            ChoiceChip(
                              label: Text(option.$2),
                              selected:
                                  (settings.textScale - option.$1).abs() < 0.04,
                              onSelected: (_) {
                                controller.setTextScale(option.$1);
                                widget.onAnnounce(
                                  'Text size set to ${option.$2}',
                                );
                              },
                            ),
                        ],
                      ),
                      Divider(height: 24, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.sparkles,
                        title: 'Reduced Motion',
                        subtitle:
                            'Minimize card scaling, pulsing, and slide transitions',
                        value: settings.reduceMotion,
                        onChanged: (v) {
                          controller.toggleReduceMotion(v);
                          widget.onAnnounce(
                            v ? 'Reduced motion enabled' : 'Full motion enabled',
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Sound & Visual Feedback',
                  subtitle: 'Clear confirmation every time a switch fires',
                ),
                const SizedBox(height: 12),
                AnimatedContainer(
                  duration: disableAnim
                      ? Duration.zero
                      : SwitchControlTheme.fastMotion,
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(SwitchControlTheme.radiusLg),
                    border: _pulseActive
                        ? Border.all(color: c.purple, width: 3)
                        : null,
                    boxShadow: _pulseActive ? c.purpleGlow : const [],
                  ),
                  child: ScCard(
                    highContrast: settings.highContrast,
                    child: Column(
                      children: [
                        _SettingToggleTile(
                          icon: LucideIcons.volume2,
                          title: 'Sound Feedback',
                          subtitle:
                              'Play a subtle audio click on switch actions',
                          value: settings.soundEnabled,
                          onChanged: (v) {
                            controller.updateSettings(
                              (s) => s.copyWith(soundEnabled: v),
                            );
                            if (v) controller.playTestSound();
                            widget.onAnnounce(
                              v
                                  ? 'Sound feedback enabled'
                                  : 'Sound feedback muted',
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              controller.playTestSound();
                              widget.onAnnounce('Test sound played');
                            },
                            icon: const Icon(LucideIcons.volume2, size: 17),
                            label: const Text('Test Sound Cue'),
                          ),
                        ),
                        Divider(height: 24, color: c.border),
                        _SettingToggleTile(
                          icon: LucideIcons.eye,
                          title: 'Visual Feedback',
                          subtitle:
                              'Show highlight banners and action confirmation cues',
                          value: settings.visualFeedbackEnabled,
                          onChanged: (v) {
                            controller.toggleVisualFeedback(v);
                          },
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton.icon(
                            onPressed: _triggerVisualPreview,
                            icon: const Icon(LucideIcons.sparkles, size: 17),
                            label: const Text('Preview Visual Pulse'),
                          ),
                        ),
                        Divider(height: 24, color: c.border),
                        _SettingToggleTile(
                          icon: LucideIcons.focus,
                          title: 'Large Focus Border',
                          subtitle:
                              'Draw a bolder purple ring during auto-scanning',
                          value: settings.largeFocusBorder,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(largeFocusBorder: v),
                          ),
                        ),
                        Divider(height: 22, color: c.border),
                        _SettingToggleTile(
                          icon: LucideIcons.bell,
                          title: 'Speech Readout',
                          subtitle: 'Announce focused item names while scanning',
                          value: settings.speechEnabled,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(speechEnabled: v),
                          ),
                        ),
                        Divider(height: 22, color: c.border),
                        _SettingToggleTile(
                          icon: LucideIcons.hand,
                          title: 'Haptic Feedback',
                          subtitle: 'Gentle vibration pulse on switch selection',
                          value: settings.hapticsEnabled,
                          onChanged: (v) => controller.updateSettings(
                            (s) => s.copyWith(hapticsEnabled: v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Keyboard Navigation',
                  subtitle: 'Navigate SwitchControl completely without a mouse',
                ),
                const SizedBox(height: 12),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SettingToggleTile(
                        icon: LucideIcons.keyboard,
                        title: 'Keyboard Navigation',
                        subtitle:
                            'Enable Tab traversal and Alt+1–6 page shortcuts',
                        value: settings.keyboardNavEnabled,
                        onChanged: (v) {
                          controller.toggleKeyboardNavigation(v);
                          widget.onAnnounce(
                            v
                                ? 'Keyboard shortcuts enabled'
                                : 'Keyboard shortcuts disabled',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Single-Switch Trigger Keys',
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose which keys trigger universal selection (with ${settings.repeatDelaySec.toStringAsFixed(1)}s repeat guard).',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final k in const [
                            ('space', 'Space'),
                            ('enter', 'Enter'),
                            ('keyJ', 'J Key'),
                            ('keyK', 'K Key'),
                            ('f8', 'F8'),
                            ('arrowDown', 'Down Arrow'),
                          ])
                            FilterChip(
                              label: Text(k.$2),
                              selected:
                                  settings.singleSwitchKeyIds.contains(k.$1),
                              onSelected: (_) {
                                controller.toggleSingleSwitchKey(k.$1);
                                widget.onAnnounce(
                                  'Updated single-switch key: ${k.$2}',
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ACTIVE SHORTCUTS',
                              style: textTheme.labelMedium?.copyWith(
                                color: c.purple,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const _ShortcutRow(
                              keys: 'Alt + 1 … 6',
                              description: 'Jump between the 6 main pages',
                            ),
                            const SizedBox(height: 6),
                            const _ShortcutRow(
                              keys: 'Space / Enter',
                              description: 'Trigger focused tile in Live Scan',
                            ),
                            const SizedBox(height: 6),
                            const _ShortcutRow(
                              keys: 'Right Arrow',
                              description: 'Step to next tile in Live Scan',
                            ),
                            const SizedBox(height: 6),
                            const _ShortcutRow(
                              keys: 'Tab / Shift+Tab',
                              description: 'Move focus across buttons & switches',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Safety & Local Storage',
                  subtitle: 'Saved offline using SharedPreferences',
                ),
                const SizedBox(height: 12),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    children: [
                      _SettingToggleTile(
                        icon: LucideIcons.shield,
                        title: 'Confirm Before Pausing',
                        subtitle: 'Ask before turning off the master switch',
                        value: settings.confirmBeforeDisable,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(confirmBeforeDisable: v),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              controller.clearHistory();
                              widget.onAnnounce('Activity history cleared');
                            },
                            icon: const Icon(LucideIcons.trash2, size: 17),
                            label: const Text('Clear Activity Log'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _confirmReset(context),
                            icon: const Icon(LucideIcons.rotateCcw, size: 17),
                            label: const Text('Reset Demo Data'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ScCard(
                  highContrast: settings.highContrast,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      const ScBrandMark(size: 46, showGlow: false),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${SwitchControlConstants.appName} v${SwitchControlConstants.appVersion}',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Offline-first adaptive switch accessibility UI built with Flutter, Material 3 & Lucide icons.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.keys, required this.description});

  final String keys;
  final String description;

  @override
  Widget build(BuildContext context) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: c.surfaceCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.border),
          ),
          child: Text(
            keys,
            style: textTheme.labelMedium?.copyWith(
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(description, style: textTheme.bodySmall)),
      ],
    );
  }
}

class _SettingToggleTile extends StatelessWidget {
  const _SettingToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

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
            color: value ? c.purpleSoft : c.surfaceSubtle,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            size: 19,
            color: value ? c.purple : c.textSecondary,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleMedium),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          label: title,
          toggled: value,
          child: Switch(value: value, onChanged: onChanged),
        ),
      ],
    );
  }
}
