import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/accessibility_models.dart';
import 'package:rainwater_calculator/providers/switch_control_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SwitchControl renders mobile dashboard and 6-tab navigation', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SwitchControlApp());
    await tester.pumpAndSettle();

    expect(find.text('SwitchControl'), findsWidgets);
    expect(find.text('Scanning Status'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Connected Input Devices'), findsOneWidget);
    expect(find.text('Recent Activities'), findsOneWidget);
    expect(find.text('Explore Features'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Communication'), findsWidgets);
    expect(find.text('Media'), findsOneWidget);
    expect(find.text('Smart Home'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('SwitchControl navigates across all 6 pages on mobile', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SwitchControlApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan').last);
    await tester.pumpAndSettle();
    expect(find.text('Start Auto-Scan'), findsOneWidget);
    expect(find.text('Select'), findsWidgets);
    expect(find.text('Scanning Customization'), findsOneWidget);

    await tester.tap(find.text('Start Auto-Scan'));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(find.text('Start Auto-Scan'), findsOneWidget);

    await tester.tap(find.text('Communication').last);
    await tester.pumpAndSettle();
    expect(find.text('Quick Contacts'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(find.text('Help'), findsOneWidget);
    expect(find.text('Thank you'), findsOneWidget);
    expect(find.text('I need assistance'), findsOneWidget);

    await tester.tap(find.text('Hello'));
    await tester.pump();
    expect(find.text('MESSAGE (1)'), findsOneWidget);
    expect(find.text('Word Suggestions'), findsOneWidget);
    expect(find.text('Speech Controls'), findsOneWidget);
    expect(find.text('Repeat'), findsOneWidget);
    expect(find.text('Stop'), findsWidgets);

    await tester.tap(find.text('Media').last);
    await tester.pumpAndSettle();
    expect(find.text('Volume Control'), findsOneWidget);
    expect(find.text('Play'), findsWidgets);
    expect(find.text('Pause'), findsWidgets);
    expect(find.text('Previous'), findsWidgets);
    expect(find.text('Next'), findsWidgets);
    expect(find.text('Volume Up'), findsOneWidget);
    expect(find.text('Volume Down'), findsOneWidget);
    expect(find.text('Play'), findsWidgets);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Next'), findsWidgets);
    expect(find.text('Previous'), findsWidgets);
    expect(find.text('Volume Up'), findsOneWidget);
    expect(find.text('Volume Down'), findsOneWidget);

    await tester.tap(find.text('Smart Home').last);
    await tester.pumpAndSettle();
    expect(find.text('Quick Scenes (Demo)'), findsOneWidget);
    expect(find.text('SIMULATED'), findsWidgets);
    expect(find.text('Lights — Living Room'), findsOneWidget);
    expect(find.text('Fan — Ceiling'), findsOneWidget);
    expect(find.text('Temperature — Thermostat'), findsOneWidget);
    expect(find.text('Door — Front Entrance'), findsOneWidget);
    expect(find.text('TV — Living Room'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Accessibility Settings'), findsOneWidget);
    expect(find.text('Scan Speed'), findsWidgets);
    expect(find.text('Sound & Visual Feedback'), findsOneWidget);
    expect(find.text('Keyboard Navigation'), findsWidgets);
  });

  test('SwitchControl persists accessibility settings locally', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = SwitchControlController();
    controller.updateSettings(
      (s) => s.copyWith(
        scanIntervalSec: 2.2,
        highContrast: true,
        textScale: 1.3,
        soundEnabled: true,
        visualFeedbackEnabled: false,
        reduceMotion: true,
        keyboardNavEnabled: false,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final restored = SwitchControlController();
    await restored.hydrate();
    expect(restored.settings.scanIntervalSec, 2.2);
    expect(restored.settings.highContrast, isTrue);
    expect(restored.settings.largeTextEnabled, isTrue);
    expect(restored.settings.soundEnabled, isTrue);
    expect(restored.settings.visualFeedbackEnabled, isFalse);
    expect(restored.settings.reduceMotion, isTrue);
    expect(restored.settings.keyboardNavEnabled, isFalse);

    controller.dispose();
    restored.dispose();
  });

  test('SwitchControlSettings JSON defaults stay backwards-compatible', () {
    final parsed = SwitchControlSettings.fromJson(const {});
    expect(parsed.visualFeedbackEnabled, isTrue);
    expect(parsed.keyboardNavEnabled, isTrue);
    expect(parsed.largeTextEnabled, isFalse);
    expect(parsed.singleSwitchKeyIds, containsAll(['space', 'enter']));
    expect(parsed.scanSpeedMultiplier, 1.0);
    expect(parsed.autoRestartScan, isTrue);
    expect(parsed.selectionDelaySec, 0.2);
    expect(parsed.showVisualCountdown, isTrue);
    expect(parsed.ttsPitch, 1.0);
    expect(parsed.ttsRate, 1.0);
    expect(parsed.ttsVolume, 1.0);
  });

  test('Single-switch repeat delay prevents accidental double selection', () {
    SharedPreferences.setMockInitialValues({});
    final controller = SwitchControlController();
    final t0 = DateTime(2026, 12, 31, 12, 0, 0);

    expect(controller.trySingleSwitchSelect(now: t0), isTrue);
    // Within 0.6s default repeatDelaySec -> blocked.
    expect(
      controller.trySingleSwitchSelect(
        now: t0.add(const Duration(milliseconds: 200)),
      ),
      isFalse,
    );
    // After cooldown -> allowed.
    expect(
      controller.trySingleSwitchSelect(
        now: t0.add(const Duration(milliseconds: 700)),
      ),
      isTrue,
    );
    controller.dispose();
  });

  testWidgets('SwitchControl renders extended navy sidebar on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SwitchControlApp());
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Communication'), findsWidgets);
    expect(find.text('Media'), findsOneWidget);
    expect(find.text('Smart Home'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Switches'), findsOneWidget);
    expect(find.text('Profiles'), findsOneWidget);
  });
}
