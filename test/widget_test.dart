import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:metro_ahmedabed/journey_planner.dart';

void main() {
  testWidgets('Journey planner shows line change for a cross-line trip', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(720, 2400));
    // Default route is Vastral Gam (East-West) -> Motera Stadium (North-South).
    await tester.pumpWidget(const MaterialApp(home: JourneyPlannerView()));
    await tester.tap(find.text('Plan Journey'));
    await tester.pumpAndSettle();

    expect(find.text('Change line at'), findsOneWidget);
    expect(find.textContaining('Old High Court'), findsOneWidget);
    expect(find.text('17 stops'), findsOneWidget);
    expect(find.text('23.8 km'), findsOneWidget);
  });
}
