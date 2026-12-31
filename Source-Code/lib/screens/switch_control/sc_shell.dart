import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../providers/switch_control_controller.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import 'sc_home_screen.dart';
import 'sc_profiles_screen.dart';
import 'sc_scan_screen.dart';
import 'sc_settings_screen.dart';
import 'sc_switches_screen.dart';

/// Responsive navigation shell for SwitchControl (bottom bar on mobile, navy rail on tablet/desktop).
class ScShell extends StatefulWidget {
  const ScShell({super.key, required this.controller});

  final SwitchControlController controller;

  @override
  State<ScShell> createState() => _ScShellState();
}

class _ScShellState extends State<ScShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    (label: 'Home', icon: LucideIcons.house),
    (label: 'Switches', icon: LucideIcons.slidersHorizontal),
    (label: 'Scan', icon: LucideIcons.scan),
    (label: 'Profiles', icon: LucideIcons.layers),
    (label: 'Settings', icon: LucideIcons.settings),
  ];

  void _announce(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 1900),
        content: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const Icon(
                LucideIcons.circleCheck,
                color: Color(0xFF6EE7B7),
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final settings = controller.settings;
    final c = context.scColors;
    final disableAnim =
        settings.reduceMotion || MediaQuery.disableAnimationsOf(context);

    final pages = [
      ScHomeScreen(
        controller: controller,
        onNavigate: _selectTab,
        onAnnounce: _announce,
      ),
      ScSwitchesScreen(controller: controller, onAnnounce: _announce),
      ScScanScreen(controller: controller, onAnnounce: _announce),
      ScProfilesScreen(controller: controller, onAnnounce: _announce),
      ScSettingsScreen(controller: controller, onAnnounce: _announce),
    ];

    final pageBody = AnimatedSwitcher(
      duration: disableAnim ? Duration.zero : SwitchControlTheme.normalMotion,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        if (disableAnim) return child;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.015),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_selectedIndex),
        child: pages[_selectedIndex],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final useRail = width >= SwitchControlConstants.tabletBreakpoint;
        final extendedRail = width >= SwitchControlConstants.desktopBreakpoint;

        if (useRail) {
          return Scaffold(
            body: Row(
              children: [
                _buildNavyRail(
                  context,
                  extended: extendedRail,
                  active: settings.masterEnabled,
                ),
                Expanded(child: SafeArea(child: pageBody)),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: pageBody),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: c.surfaceCard,
              border: Border(top: BorderSide(color: c.border)),
              boxShadow: [
                BoxShadow(
                  color: c.shadow.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                for (final dest in _destinations)
                  NavigationDestination(
                    icon: Icon(dest.icon),
                    selectedIcon: Icon(dest.icon),
                    label: dest.label,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavyRail(
    BuildContext context, {
    required bool extended,
    required bool active,
  }) {
    final c = context.scColors;

    return Container(
      width: extended ? 248 : 88,
      color: c.railBackground,
      child: SafeArea(
        child: Column(
          crossAxisAlignment:
              extended ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                extended ? 22 : 12,
                24,
                extended ? 22 : 12,
                20,
              ),
              child: Row(
                mainAxisAlignment: extended
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  const ScBrandMark(size: 40),
                  if (extended) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SwitchControlConstants.appName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            active ? 'Active & Ready' : 'Paused',
                            style: TextStyle(
                              color: active
                                  ? const Color(0xFF6EE7B7)
                                  : const Color(0xFFFCD34D),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var i = 0; i < _destinations.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _RailItem(
                        icon: _destinations[i].icon,
                        label: _destinations[i].label,
                        selected: _selectedIndex == i,
                        extended: extended,
                        onTap: () => _selectTab(i),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                extended ? 18 : 12,
                12,
                extended ? 18 : 12,
                20,
              ),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: extended ? 14 : 10,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: extended
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xFF34D399)
                            : const Color(0xFFFBBF24),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (extended) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${widget.controller.enabledSwitchCount} switches ready',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? const Color(0xFF7C3AED).withValues(alpha: 0.30)
        : Colors.transparent;
    final fg = selected ? Colors.white : const Color(0xFFCBD5E1);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: extended ? '' : label,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 50,
              padding: EdgeInsets.symmetric(horizontal: extended ? 16 : 0),
              decoration: selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFA78BFA).withValues(alpha: 0.45),
                      ),
                    )
                  : null,
              child: Row(
                mainAxisAlignment: extended
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: fg),
                  if (extended) ...[
                    const SizedBox(width: 14),
                    Text(
                      label,
                      style: TextStyle(
                        color: fg,
                        fontSize: 14.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
