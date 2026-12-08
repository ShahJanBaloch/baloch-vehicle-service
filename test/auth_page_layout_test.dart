import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/widgets/auth/auth_page_layout.dart';

void main() {
  testWidgets('desktop auth page fits short browser windows', (tester) async {
    tester.view.physicalSize = const Size(900, 620);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AuthPageLayout(
          eyebrow: 'Customer account',
          heading: 'Welcome back',
          subtitle: 'Manage your vehicle services.',
          child: Text('Sign in form'),
        ),
      ),
    );

    expect(find.text('Sign in form'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Baloch Automobiles showroom and vehicles'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile auth page stays within the viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: AuthPageLayout(
          eyebrow: 'Customer account',
          heading: 'Welcome back',
          subtitle: 'Manage your vehicle services.',
          child: Text('Sign in form'),
        ),
      ),
    );

    expect(find.text('Sign in form'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
