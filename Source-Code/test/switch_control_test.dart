import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('SwitchControl renders mobile dashboard and navigation', (tester) async {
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
    expect(find.text('Switches'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Profiles'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('SwitchControl navigates to Live Scan tab on mobile', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SwitchControlApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scan').last);
    await tester.pumpAndSettle();

    expect(find.text('Live Scan'), findsOneWidget);
    expect(find.text('Start Auto-Scan'), findsOneWidget);
    expect(find.text('Timing Controls'), findsOneWidget);
  });

  testWidgets('SwitchControl renders extended navy rail on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SwitchControlApp());
    await tester.pumpAndSettle();

    expect(find.text('SwitchControl'), findsWidgets);
    expect(find.text('Profiles'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
