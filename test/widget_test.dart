import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:baloch_vehicle_service/src/utils/validators.dart';
import 'package:baloch_vehicle_service/src/widgets/forms/form_widgets.dart';

void main() {
  group('Email validation', () {
    test('accepts a valid email', () {
      const email = Email.dirty('driver@example.com');
      expect(email.isValid, isTrue);
    });

    test('rejects an invalid email', () {
      const email = Email.dirty('not-an-email');
      expect(email.isValid, isFalse);
    });
  });

  group('Password validation', () {
    test('requires length, cases, number, and special character', () {
      const password = Password.dirty('Strong1!');
      expect(password.isValid, isTrue);
      expect(const Password.dirty('weak').isValid, isFalse);
    });
  });

  test('phone validation accepts an international number', () {
    const phone = PhoneNumber.dirty('+92 300 1234567');
    expect(phone.isValid, isTrue);
  });

  testWidgets('invalid name displays validation without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormzInputWidget<Name>(
            input: const Name.dirty('A'),
            label: 'Full Name',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Too short'), findsWidgets);
  });

  testWidgets('invalid email displays validation without throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FormzInputWidget<Email>(
            input: const Email.dirty('invalid-email'),
            label: 'Email',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Invalid format'), findsWidgets);
  });
}
