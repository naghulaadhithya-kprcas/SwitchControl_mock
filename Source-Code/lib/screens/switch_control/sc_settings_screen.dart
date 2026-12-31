import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_section_header.dart';

/// Accessibility preferences, appearance, sensory feedback, and safety settings.
class ScSettingsScreen extends StatelessWidget {
  const ScSettingsScreen({
    super.key,
    required this.controller,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<String> onAnnounce;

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
      await controller.resetDemoData();
      onAnnounce('Default SwitchControl settings restored');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;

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
                Semantics(
                  header: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Settings', style: textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Personalize contrast, motion, text scale, and sensory cues.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const ScSectionHeader(
                  title: 'Appearance & Readability',
                  subtitle: 'Designed for effortless clarity day or night',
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
                            onAnnounce(
                              'Theme changed to ${selection.first.name}',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Text Size', style: textTheme.titleMedium),
                      const SizedBox(height: 10),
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
                              avatar: const Icon(LucideIcons.type, size: 16),
                              label: Text(option.$2),
                              selected:
                                  (settings.textScale - option.$1).abs() < 0.04,
                              onSelected: (_) {
                                controller.setTextScale(option.$1);
                                onAnnounce('Text size set to ${option.$2}');
                              },
                            ),
                        ],
                      ),
                      Divider(height: 28, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.contrast,
                        title: 'High Contrast Mode',
                        subtitle: 'Strengthen borders and text contrast everywhere',
                        value: settings.highContrast,
                        onChanged: controller.toggleHighContrast,
                      ),
                      Divider(height: 20, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.sparkles,
                        title: 'Reduce Motion',
                        subtitle: 'Minimize card scaling and transition animations',
                        value: settings.reduceMotion,
                        onChanged: controller.toggleReduceMotion,
                      ),
                      Divider(height: 20, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.focus,
                        title: 'Large Focus Border',
                        subtitle: 'Draw a bolder purple ring during auto-scanning',
                        value: settings.largeFocusBorder,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(largeFocusBorder: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Sensory Feedback',
                  subtitle: 'Combine audio, speech, and touch confirmation',
                ),
                const SizedBox(height: 12),
                ScCard(
                  highContrast: settings.highContrast,
                  child: Column(
                    children: [
                      _SettingToggleTile(
                        icon: LucideIcons.volume2,
                        title: 'Speech Readout',
                        subtitle: 'Announce focused item names while scanning',
                        value: settings.speechEnabled,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(speechEnabled: v),
                        ),
                      ),
                      Divider(height: 20, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.hand,
                        title: 'Haptic Feedback',
                        subtitle: 'Gentle vibration pulse on switch selection',
                        value: settings.hapticsEnabled,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(hapticsEnabled: v),
                        ),
                      ),
                      Divider(height: 20, color: c.border),
                      _SettingToggleTile(
                        icon: LucideIcons.bell,
                        title: 'Sound Cues',
                        subtitle: 'Subtle chime when moving focus or confirming',
                        value: settings.soundEnabled,
                        onChanged: (v) => controller.updateSettings(
                          (s) => s.copyWith(soundEnabled: v),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const ScSectionHeader(
                  title: 'Safety & Data',
                  subtitle: 'Offline-first preferences saved on this device',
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
                              onAnnounce('Activity history cleared');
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
