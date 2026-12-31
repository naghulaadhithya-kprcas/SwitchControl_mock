import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../models/accessibility_models.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import '../../widgets/sc_card.dart';
import '../../widgets/sc_icon_helpers.dart';
import '../../widgets/sc_metric_tile.dart';
import '../../widgets/sc_quick_action_card.dart';
import '../../widgets/sc_section_header.dart';
import '../../widgets/sc_status_pill.dart';

/// Primary accessibility dashboard for SwitchControl.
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

  void _runQuickAction(String id, String label) {
    setState(() => _activeQuickAction = id);
    widget.controller.triggerQuickAction(label);
    widget.onAnnounce('$label triggered');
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

    final quickActions = [
      (
        id: 'home',
        icon: LucideIcons.house,
        label: 'Home',
        subtitle: 'Return to start',
      ),
      (
        id: 'select',
        icon: LucideIcons.pointer,
        label: 'Select',
        subtitle: 'Confirm focused item',
      ),
      (
        id: 'back',
        icon: LucideIcons.arrowLeft,
        label: 'Back',
        subtitle: 'Previous screen',
      ),
      (
        id: 'speak',
        icon: LucideIcons.volume2,
        label: 'Speak Screen',
        subtitle: 'Read active content',
      ),
      (
        id: 'scroll',
        icon: LucideIcons.arrowDown,
        label: 'Scroll Down',
        subtitle: 'Advance page view',
      ),
      (
        id: 'scan',
        icon: LucideIcons.scan,
        label: 'Live Scan',
        subtitle: 'Open scan sandbox',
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
            final metricCols = width >= 860 ? 4 : 2;
            final actionCols = width >= 920 ? 3 : 2;
            final gap = isWide ? 16.0 : 12.0;

            return ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                isWide ? 28 : 18,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                _buildHeader(context, controller, isDark),
                const SizedBox(height: 22),
                _buildHeroCard(
                  context,
                  controller: controller,
                  profile: profile,
                  isWide: isWide,
                  disableAnim: disableAnim,
                ),
                const SizedBox(height: 22),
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
                const SizedBox(height: 28),
                ScSectionHeader(
                  title: 'Quick Actions',
                  subtitle: 'Large, high-clarity targets ready for one-tap control',
                  actionLabel: 'Live Scan',
                  onAction: () => widget.onNavigate(2),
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
                          if (item.id == 'scan') {
                            widget.onNavigate(2);
                          } else {
                            _runQuickAction(item.id, item.label);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildProfileSpotlight(context, profile),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _buildRecentActivity(context, controller),
                      ),
                    ],
                  )
                else ...[
                  _buildProfileSpotlight(context, profile),
                  const SizedBox(height: 16),
                  _buildRecentActivity(context, controller),
                ],
                const SizedBox(height: 8),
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

  Widget _buildHeader(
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
                  SwitchControlConstants.appName,
                  style: textTheme.headlineMedium,
                ),
                Text(
                  SwitchControlConstants.appTagline,
                  style: textTheme.bodySmall?.copyWith(
                    color: c.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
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
            message: settings.highContrast ? 'Standard contrast' : 'High contrast',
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
                foreground: active ? const Color(0xFF6EE7B7) : const Color(0xFFFCD34D),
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
                onPressed: () => widget.onNavigate(2),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                ),
                icon: const Icon(LucideIcons.play, size: 18),
                label: const Text('Test Live Scan'),
              ),
              OutlinedButton.icon(
                onPressed: () => widget.onNavigate(1),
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

  Widget _buildProfileSpotlight(BuildContext context, ControlProfile profile) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final settings = widget.controller.settings;

    return ScCard(
      highContrast: settings.highContrast,
      onTap: () => widget.onNavigate(3),
      semanticLabel: 'Active profile ${profile.name}. Tap to switch profiles.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: c.purpleSoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  profileIconForKey(profile.iconKey),
                  color: c.purple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVE PROFILE',
                      style: textTheme.labelMedium?.copyWith(
                        color: c.purple,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(profile.name, style: textTheme.titleLarge),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, color: c.textSecondary, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(profile.description, style: textTheme.bodyMedium),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ScStatusPill(
                icon: scanModeIcon(profile.scanMode),
                label: profile.scanMode.label,
                foreground: c.purple,
                background: c.purpleSoft,
              ),
              ScStatusPill(
                icon: LucideIcons.timer,
                label: '${profile.scanIntervalSec.toStringAsFixed(1)}s step',
                foreground: c.textPrimary,
                background: c.surfaceSubtle,
              ),
              ScStatusPill(
                icon: profile.speechEnabled
                    ? LucideIcons.volume2
                    : LucideIcons.volumeX,
                label: profile.speechEnabled ? 'Speech On' : 'Speech Off',
                foreground: profile.speechEnabled ? c.success : c.textSecondary,
                background:
                    profile.speechEnabled ? c.successSoft : c.surfaceSubtle,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(
    BuildContext context,
    SwitchControlController controller,
  ) {
    final c = context.scColors;
    final textTheme = Theme.of(context).textTheme;
    final entries = controller.history.take(3).toList();

    return ScCard(
      highContrast: controller.settings.highContrast,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.clock, size: 18, color: c.purple),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Recent Activity', style: textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Text(
              'No actions recorded yet. Try a quick action above.',
              style: textTheme.bodyMedium,
            )
          else
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) Divider(height: 18, color: c.border),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 7),
                    decoration: BoxDecoration(
                      color: i == 0 ? c.purple : c.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${entries[i].sourceLabel} • ${_formatRelative(entries[i].timestamp)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  String _formatRelative(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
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
