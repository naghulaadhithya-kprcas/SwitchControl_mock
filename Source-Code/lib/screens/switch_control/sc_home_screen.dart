import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../models/accessibility_models.dart';
import '../../providers/switch_control_controller.dart';
import '../../routes/sc_routes.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import '../../widgets/sc_connected_devices_card.dart';
import '../../widgets/sc_feature_cards_grid.dart';
import '../../widgets/sc_metric_tile.dart';
import '../../widgets/sc_quick_action_card.dart';
import '../../widgets/sc_recent_activity_card.dart';
import '../../widgets/sc_scanning_status_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

/// Professional SwitchControl accessibility dashboard.
class ScHomeScreen extends StatefulWidget {
  const ScHomeScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
    required this.onAnnounce,
  });

  final SwitchControlController controller;
  final ValueChanged<int> onNavigate;
  final ValueChanged<String> onAnnounce;

  @override
  State<ScHomeScreen> createState() => _ScHomeScreenState();
}

class _ScHomeScreenState extends State<ScHomeScreen> {
  String? _activeQuickAction;

  String _greetingForNow() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _runQuickAction(String id, String label, {String? announcement}) {
    setState(() => _activeQuickAction = id);
    widget.controller.triggerQuickAction(label);
    widget.onAnnounce(announcement ?? '$label triggered');
    Future.delayed(const Duration(milliseconds: 520), () {
      if (mounted && _activeQuickAction == id) {
        setState(() => _activeQuickAction = null);
      }
    });
  }

  Future<void> _handleMasterToggle(bool nextValue) async {
    final settings = widget.controller.settings;
    if (!nextValue && settings.confirmBeforeDisable) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pause SwitchControl?'),
          content: const Text(
            'Auto-scanning and external switch triggers will pause until you turn SwitchControl back on.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep Active'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Pause'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    widget.controller.setMasterEnabled(nextValue);
    widget.onAnnounce(
      nextValue ? 'SwitchControl is now active' : 'SwitchControl paused',
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim =
        settings.reduceMotion || MediaQuery.disableAnimationsOf(context);
    final profile = controller.activeProfile;
    final active = settings.masterEnabled;

    final quickActions = [
      (
        id: 'scan',
        icon: LucideIcons.scan,
        label: 'Live Scan',
        subtitle: 'Open scan sandbox',
      ),
      (
        id: 'switches',
        icon: LucideIcons.slidersHorizontal,
        label: 'Manage Switches',
        subtitle: 'Pair or test inputs',
      ),
      (
        id: 'speak',
        icon: LucideIcons.volume2,
        label: 'Speak Screen',
        subtitle: 'Read active content',
      ),
      (
        id: 'select',
        icon: LucideIcons.pointer,
        label: 'Select Item',
        subtitle: 'Confirm focused tile',
      ),
      (
        id: 'profiles',
        icon: LucideIcons.layers,
        label: 'Switch Profile',
        subtitle: profile.name,
      ),
      (
        id: 'pause',
        icon: active ? LucideIcons.pause : LucideIcons.play,
        label: active ? 'Pause Control' : 'Resume Control',
        subtitle: active ? 'Hold auto-scanning' : 'Start scanning again',
      ),
    ];

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: SwitchControlTheme.maxContentWidth),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isWide = width >= 860;
            final isSplitWide = width >= 960;
            final metricCols = isWide ? 4 : 2;
            final actionCols = width >= 920 ? 3 : 2;
            final featureCols = isWide ? 4 : 2;
            final gap = isWide ? 16.0 : 12.0;

            return ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                isWide ? 28 : 18,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                _buildWelcomeHeader(context, controller, isDark),
                const SizedBox(height: 20),
                _buildHeroCard(
                  context,
                  controller: controller,
                  profile: profile,
                  isWide: isWide,
                  disableAnim: disableAnim,
                ),
                const SizedBox(height: 20),
                _ResponsiveWrapGrid(
                  columns: metricCols,
                  spacing: gap,
                  children: [
                    ScMetricTile(
                      icon: LucideIcons.slidersHorizontal,
                      label: 'Active Switches',
                      value: '${controller.enabledSwitchCount}',
                      accentColor: c.purple,
                      accentBackground: c.purpleSoft,
                      highContrast: settings.highContrast,
                    ),
                    ScMetricTile(
                      icon: LucideIcons.timer,
                      label: 'Scan Speed',
                      value: '${settings.scanIntervalSec.toStringAsFixed(1)}s',
                      accentColor: isDark ? const Color(0xFF93C5FD) : c.indigo,
                      accentBackground: c.surfaceSubtle,
                      highContrast: settings.highContrast,
                    ),
                    ScMetricTile(
                      icon: LucideIcons.sparkles,
                      label: 'Active Profile',
                      value: profile.name.split(' ').first,
                      accentColor: c.success,
                      accentBackground: c.successSoft,
                      highContrast: settings.highContrast,
                    ),
                    ScMetricTile(
                      icon: LucideIcons.activity,
                      label: 'Actions Today',
                      value: '${controller.actionsToday}',
                      accentColor: c.warning,
                      accentBackground: c.warningSoft,
                      highContrast: settings.highContrast,
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                ScScanningStatusCard(
                  settings: settings,
                  onOpenScanner: () => widget.onNavigate(ScRoutes.scan),
                  onToggleMaster: _handleMasterToggle,
                ),
                const SizedBox(height: 28),
                ScSectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Large accessible targets with instant feedback',
                  actionLabel: 'Settings',
                  onAction: () => widget.onNavigate(ScRoutes.settings),
                ),
                const SizedBox(height: 14),
                _ResponsiveWrapGrid(
                  columns: actionCols,
                  spacing: gap,
                  children: [
                    for (final item in quickActions)
                      ScQuickActionCard(
                        icon: item.icon,
                        label: item.label,
                        subtitle: item.subtitle,
                        highlighted: _activeQuickAction == item.id,
                        highContrast: settings.highContrast,
                        reduceMotion: settings.reduceMotion,
                        onTap: () {
                          switch (item.id) {
                            case 'scan':
                              widget.onNavigate(ScRoutes.scan);
                            case 'switches':
                              widget.onNavigate(ScRoutes.switches);
                            case 'profiles':
                              widget.onNavigate(ScRoutes.profiles);
                            case 'pause':
                              _handleMasterToggle(!active);
                            case 'speak':
                              _runQuickAction(
                                item.id,
                                'Speak Screen activated',
                                announcement:
                                    'Reading screen aloud: ${profile.name} profile active.',
                              );
                            default:
                              _runQuickAction(item.id, item.label);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                if (isSplitWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: ScConnectedDevicesCard(
                          switches: controller.switches,
                          highContrast: settings.highContrast,
                          onManageAll: () => widget.onNavigate(ScRoutes.switches),
                          onTestSwitch: (sw) {
                            controller.triggerSwitch(sw.id);
                            widget.onAnnounce(
                              '${sw.name} triggered ${sw.action.label}',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ScRecentActivityCard(
                          entries: controller.history,
                          highContrast: settings.highContrast,
                          onClear: () {
                            controller.clearHistory();
                            widget.onAnnounce('Activity history cleared');
                          },
                        ),
                      ),
                    ],
                  )
                else ...[
                  ScConnectedDevicesCard(
                    switches: controller.switches,
                    highContrast: settings.highContrast,
                    onManageAll: () => widget.onNavigate(ScRoutes.switches),
                    onTestSwitch: (sw) {
                      controller.triggerSwitch(sw.id);
                      widget.onAnnounce(
                        '${sw.name} triggered ${sw.action.label}',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  ScRecentActivityCard(
                    entries: controller.history,
                    highContrast: settings.highContrast,
                    onClear: () {
                      controller.clearHistory();
                      widget.onAnnounce('Activity history cleared');
                    },
                  ),
                ],
                const SizedBox(height: 28),
                const ScSectionHeader(
                  title: 'Explore Features',
                  subtitle: 'Jump straight into every SwitchControl workspace',
                ),
                const SizedBox(height: 14),
                ScFeatureCardsGrid(
                  columns: featureCols,
                  spacing: gap,
                  highContrast: settings.highContrast,
                  reduceMotion: settings.reduceMotion,
                  onNavigate: widget.onNavigate,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Tip: Press Space or Enter in Live Scan to trigger your active switch.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(
    BuildContext context,
    SwitchControlController controller,
    bool isDark,
  ) {
    final c = context.scColors;
    final settings = controller.settings;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        const ScBrandMark(size: 46),
        const SizedBox(width: 14),
        Expanded(
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greetingForNow()}, welcome back',
                  style: textTheme.bodySmall?.copyWith(
                    color: c.purple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  SwitchControlConstants.appName,
                  style: textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: isDark ? 'Switch to light theme' : 'Switch to dark theme',
          child: Tooltip(
            message: isDark ? 'Light mode' : 'Dark mode',
            child: Material(
              color: c.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: c.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => controller.setThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                ),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    isDark ? LucideIcons.sun : LucideIcons.moon,
                    size: 20,
                    color: isDark ? c.purple : c.navy,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          toggled: settings.highContrast,
          label: 'Toggle high contrast mode',
          child: Tooltip(
            message:
                settings.highContrast ? 'Standard contrast' : 'High contrast',
            child: Material(
              color: settings.highContrast ? c.purple : c.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: settings.highContrast ? c.purple : c.border,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () =>
                    controller.toggleHighContrast(!settings.highContrast),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    LucideIcons.contrast,
                    size: 20,
                    color: settings.highContrast ? Colors.white : c.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(
    BuildContext context, {
    required SwitchControlController controller,
    required ControlProfile profile,
    required bool isWide,
    required bool disableAnim,
  }) {
    final settings = controller.settings;
    final c = context.scColors;
    final active = settings.masterEnabled;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: disableAnim ? Duration.zero : SwitchControlTheme.normalMotion,
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.all(isWide ? 28 : 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: active
              ? c.heroGradient
              : [
                  const Color(0xFF1E293B),
                  const Color(0xFF283449),
                  const Color(0xFF334155),
                ],
        ),
        borderRadius: BorderRadius.circular(SwitchControlTheme.radiusXl),
        boxShadow: active ? c.purpleGlow : c.softShadow,
        border: settings.highContrast
            ? Border.all(color: Colors.white, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScStatusPill(
                label: active ? 'ACTIVE & READY' : 'PAUSED',
                showDot: true,
                foreground:
                    active ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D),
                background: Colors.white.withValues(alpha: 0.14),
                borderColor: Colors.white.withValues(alpha: 0.18),
              ),
              const Spacer(),
              Semantics(
                toggled: active,
                label: 'Master SwitchControl toggle',
                child: Switch(
                  value: active,
                  activeThumbColor: const Color(0xFF0F172A),
                  activeTrackColor: Colors.white,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                  onChanged: _handleMasterToggle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            active
                ? 'Effortless control,\nshaped around you.'
                : 'SwitchControl is\ncurrently paused.',
            style: (isWide ? textTheme.displaySmall : textTheme.headlineMedium)
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            active
                ? 'Running "${profile.name}" in ${settings.scanMode.label} mode at ${settings.scanIntervalSec.toStringAsFixed(1)}s intervals with ${controller.enabledSwitchCount} switches ready.'
                : 'Toggle the switch above whenever you are ready to resume guided scanning and external inputs.',
            style: textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.84),
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => widget.onNavigate(ScRoutes.scan),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                ),
                icon: const Icon(LucideIcons.play, size: 18),
                label: const Text('Test Live Scan'),
              ),
              OutlinedButton.icon(
                onPressed: () => widget.onNavigate(ScRoutes.switches),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.4),
                    width: 1.4,
                  ),
                ),
                icon: const Icon(LucideIcons.slidersHorizontal, size: 18),
                label: const Text('Configure Switches'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResponsiveWrapGrid extends StatelessWidget {
  const _ResponsiveWrapGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalGap = spacing * (columns - 1);
        final itemWidth = (constraints.maxWidth - totalGap - 0.5) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: itemWidth, child: child),
          ],
        );
      },
    );
  }
}
