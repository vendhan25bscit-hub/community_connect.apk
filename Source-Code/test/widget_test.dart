import 'package:flutter_test/flutter_test.dart';

import 'package:volenta_community_connect/app.dart';

void main() {
  testWidgets('Volenta app shell renders navigation and feed', (tester) async {
    await tester.pumpWidget(const VolentaApp());
    await tester.pumpAndSettle();

    expect(find.text('Volenta'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Weekend Lakefront Cleanup'), findsOneWidget);
  });

  testWidgets('Volenta switches tabs to Events and Profile', (tester) async {
    await tester.pumpWidget(const VolentaApp());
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
