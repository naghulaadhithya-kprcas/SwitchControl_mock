import 'package:material_ui/material_ui.dart';

import 'core/switch_control_constants.dart';
import 'providers/switch_control_controller.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/switch_control/sc_shell.dart';
import 'theme/app_theme.dart';
import 'theme/switch_control_theme.dart';

/// SwitchControl accessibility application root.
class SwitchControlApp extends StatefulWidget {
  const SwitchControlApp({super.key, this.controller});

  final SwitchControlController? controller;

  @override
  State<SwitchControlApp> createState() => _SwitchControlAppState();
}

class _SwitchControlAppState extends State<SwitchControlApp> {
  late final SwitchControlController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SwitchControlController();
    _controller.hydrate();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final settings = _controller.settings;
        return MaterialApp(
          title: SwitchControlConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: SwitchControlTheme.light(highContrast: settings.highContrast),
          darkTheme:
              SwitchControlTheme.dark(highContrast: settings.highContrast),
          themeMode: settings.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
                disableAnimations:
                    settings.reduceMotion || mq.disableAnimations,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: ScShell(controller: _controller),
        );
      },
    );
  }
}

/// Preserved starter template app shell (kept intact for backwards compatibility).
class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'RainWater Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
