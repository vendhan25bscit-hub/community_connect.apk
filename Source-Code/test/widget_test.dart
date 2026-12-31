import 'package:flutter_test/flutter_test.dart';

import 'package:volenta_community_connect/app.dart';

void main() {
  testWidgets('Splash screen displays Volenta and navigates to onboarding', (tester) async {
    await tester.pumpWidget(const VolentaApp());

    expect(find.text('Volenta'), findsOneWidget);
    expect(find.text('Community Connect'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('Connect With Your Neighborhood'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Weekend Lakefront Cleanup'), findsOneWidget);
  });

  testWidgets('Volenta shell switches tabs to Events and Profile', (tester) async {
    await tester.pumpWidget(const VolentaApp(home: VolentaShell()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Volunteer Events'), findsOneWidget);
    expect(find.text('Lakefront Trail & Shore Cleanup'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Impact'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
  });
}
