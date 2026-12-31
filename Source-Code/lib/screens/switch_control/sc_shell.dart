import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/switch_control_constants.dart';
import '../../providers/switch_control_controller.dart';
import '../../routes/sc_routes.dart';
import '../../theme/switch_control_theme.dart';
import '../../widgets/sc_brand_mark.dart';
import 'sc_communication_screen.dart';
import 'sc_emergency_screen.dart';
import 'sc_home_screen.dart';
import 'sc_media_screen.dart';
import 'sc_profiles_screen.dart';
import 'sc_scan_screen.dart';
import 'sc_settings_screen.dart';
import 'sc_smart_home_screen.dart';
import 'sc_switches_screen.dart';

/// Responsive navigation shell for SwitchControl.
/// Primary tabs: Dashboard, Scan, Communication, Media, Smart Home, Settings.
/// Secondary workspaces (Switches, Profiles) stay accessible via sidebar & push routes.
class ScShell extends StatefulWidget {
  const ScShell({super.key, required this.controller});

  final SwitchControlController controller;

  @override
  State<ScShell> createState() => _ScShellState();
}

class _ScShellState extends State<ScShell> {
  int _selectedIndex = ScRoutes.dashboard;
  bool _coolingDown = false;

  static const _keyMap = <String, LogicalKeyboardKey>{
    'space': LogicalKeyboardKey.space,
    'enter': LogicalKeyboardKey.enter,
    'keyJ': LogicalKeyboardKey.keyJ,
    'keyK': LogicalKeyboardKey.keyK,
    'f8': LogicalKeyboardKey.f8,
    'arrowDown': LogicalKeyboardKey.arrowDown,
  };

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    super.dispose();
  }

  bool _isEditingText() {
    final focus = FocusManager.instance.primaryFocus;
    final ctx = focus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final settings = widget.controller.settings;
    if (!settings.masterEnabled || !settings.keyboardNavEnabled) return false;
    if (_isEditingText()) return false;

    final matches = settings.singleSwitchKeyIds.any(
      (id) => _keyMap[id] == event.logicalKey,
    );
    if (!matches) return false;

    _triggerUniversalSelect(source: 'Keyboard Switch');
    return true;
  }

  void _triggerUniversalSelect({String source = 'Single-Switch Button'}) {
    if (!widget.controller.trySingleSwitchSelect()) {
      setState(() => _coolingDown = true);
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _coolingDown = false);
      });
      return;
    }
    widget.controller.triggerQuickAction(
      'Single-switch selection',
      source: source,
    );
    _announce('Selection confirmed ($source)');
  }

  static const _destinations = [
    (route: ScRoutes.dashboard, label: 'Dashboard', icon: LucideIcons.layoutDashboard),
    (route: ScRoutes.scan, label: 'Scan', icon: LucideIcons.scan),
    (route: ScRoutes.communication, label: 'Communication', icon: LucideIcons.messageSquare),
    (route: ScRoutes.media, label: 'Media', icon: LucideIcons.music),
    (route: ScRoutes.smartHome, label: 'Smart Home', icon: LucideIcons.house),
    (route: ScRoutes.settings, label: 'Settings', icon: LucideIcons.settings),
  ];

  void _announce(String message) {
    if (!widget.controller.settings.visualFeedbackEnabled) return;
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

  void _navigateTo(int routeId) {
    if (routeId == ScRoutes.switches) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const Text('Switch Mapping'),
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SafeArea(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (_, _) => ScSwitchesScreen(
                  controller: widget.controller,
                  onAnnounce: _announce,
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    if (routeId == ScRoutes.profiles) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const Text('Adaptive Profiles'),
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SafeArea(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (_, _) => ScProfilesScreen(
                  controller: widget.controller,
                  onAnnounce: _announce,
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    if (routeId == ScRoutes.emergency) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const Text('Emergency Assistance'),
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: SafeArea(
              child: ListenableBuilder(
                listenable: widget.controller,
                builder: (_, _) => ScEmergencyScreen(
                  controller: widget.controller,
                  onAnnounce: _announce,
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }

    if (routeId >= 0 && routeId < _destinations.length) {
      if (_selectedIndex == routeId) return;
      setState(() => _selectedIndex = routeId);
    }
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
        onNavigate: _navigateTo,
        onAnnounce: _announce,
      ),
      ScScanScreen(controller: controller, onAnnounce: _announce),
      ScCommunicationScreen(controller: controller, onAnnounce: _announce),
      ScMediaScreen(controller: controller, onAnnounce: _announce),
      ScSmartHomeScreen(controller: controller, onAnnounce: _announce),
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

    return CallbackShortcuts(
      bindings: settings.keyboardNavEnabled
          ? <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
                  _navigateTo(ScRoutes.dashboard),
              const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
                  _navigateTo(ScRoutes.scan),
              const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
                  _navigateTo(ScRoutes.communication),
              const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
                  _navigateTo(ScRoutes.media),
              const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
                  _navigateTo(ScRoutes.smartHome),
              const SingleActivator(LogicalKeyboardKey.digit6, alt: true): () =>
                  _navigateTo(ScRoutes.settings),
            }
          : const <ShortcutActivator, VoidCallback>{},
      child: FocusTraversalGroup(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final useRail = width >= SwitchControlConstants.tabletBreakpoint;
            final extendedRail =
                width >= SwitchControlConstants.desktopBreakpoint;

            final fab = settings.masterEnabled
                ? Semantics(
                    button: true,
                    label: 'Universal single-switch selection button',
                    child: SizedBox(
                      height: 56,
                      child: FloatingActionButton.extended(
                        heroTag: 'universal_single_switch_btn',
                        onPressed: _triggerUniversalSelect,
                        backgroundColor: _coolingDown ? c.warning : c.purple,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        icon: Icon(
                          _coolingDown
                              ? LucideIcons.shield
                              : LucideIcons.pointer,
                          size: 20,
                        ),
                        label: Text(
                          _coolingDown ? 'Cooldown' : 'Select',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  )
                : null;

            if (useRail) {
              return Scaffold(
                floatingActionButton: fab,
                body: Row(
                  children: [
                    _buildNavySidebar(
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
              floatingActionButton: fab,
              body: SafeArea(child: pageBody),
              bottomNavigationBar: _MobileBottomNav(
                selectedIndex: _selectedIndex,
                destinations: _destinations,
                onSelected: _navigateTo,
                colors: c,
                disableAnim: disableAnim,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavySidebar(
    BuildContext context, {
    required bool extended,
    required bool active,
  }) {
    final c = context.scColors;

    return Container(
      width: extended ? 256 : 88,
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
            if (extended)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
                child: Text(
                  'WORKSPACE',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final dest in _destinations)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: _RailItem(
                        icon: dest.icon,
                        label: dest.label,
                        selected: _selectedIndex == dest.route,
                        extended: extended,
                        onTap: () => _navigateTo(dest.route),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Divider(
                      color: Colors.white.withValues(alpha: 0.12),
                      height: 1,
                    ),
                  ),
                  if (extended)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                      child: Text(
                        'TOOLS',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: _RailItem(
                      icon: LucideIcons.slidersHorizontal,
                      label: 'Switches',
                      selected: false,
                      extended: extended,
                      onTap: () => _navigateTo(ScRoutes.switches),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: _RailItem(
                      icon: LucideIcons.layers,
                      label: 'Profiles',
                      selected: false,
                      extended: extended,
                      onTap: () => _navigateTo(ScRoutes.profiles),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: _RailItem(
                      icon: LucideIcons.shield,
                      label: 'Emergency (Demo)',
                      selected: false,
                      extended: extended,
                      onTap: () => _navigateTo(ScRoutes.emergency),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                extended ? 16 : 12,
                10,
                extended ? 16 : 12,
                18,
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

class _MobileBottomNav extends StatelessWidget {
  const _MobileBottomNav({
    required this.selectedIndex,
    required this.destinations,
    required this.onSelected,
    required this.colors,
    required this.disableAnim,
  });

  final int selectedIndex;
  final List<({int route, String label, IconData icon})> destinations;
  final ValueChanged<int> onSelected;
  final SwitchControlColors colors;
  final bool disableAnim;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (final dest in destinations)
                Expanded(
                  child: _BottomNavItem(
                    icon: dest.icon,
                    label: dest.label,
                    selected: selectedIndex == dest.route,
                    colors: colors,
                    disableAnim: disableAnim,
                    onTap: () => onSelected(dest.route),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.colors,
    required this.disableAnim,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final SwitchControlColors colors;
  final bool disableAnim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? colors.purple : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: disableAnim
                    ? Duration.zero
                    : SwitchControlTheme.fastMotion,
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: selected ? colors.purpleSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(icon, size: 19, color: fg),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 11,
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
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
        ? const Color(0xFF7C3AED).withValues(alpha: 0.34)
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
              height: 48,
              padding: EdgeInsets.symmetric(horizontal: extended ? 14 : 0),
              decoration: selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFA78BFA).withValues(alpha: 0.55),
                      ),
                    )
                  : null,
              child: Row(
                mainAxisAlignment: extended
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  if (extended && selected) ...[
                    Container(
                      width: 4,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFFC4B5FD),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Icon(icon, size: 19, color: fg),
                  if (extended) ...[
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg,
                          fontSize: 14,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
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
