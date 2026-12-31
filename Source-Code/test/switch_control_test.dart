import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';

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

    await tester.tap(find.text('Communication').last);
    await tester.pumpAndSettle();
    expect(find.text('Quick Contacts'), findsOneWidget);

    await tester.tap(find.text('Media').last);
    await tester.pumpAndSettle();
    expect(find.text('Volume Control'), findsOneWidget);

    await tester.tap(find.text('Smart Home').last);
    await tester.pumpAndSettle();
    expect(find.text('Quick Scenes'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Appearance & Readability'), findsOneWidget);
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
