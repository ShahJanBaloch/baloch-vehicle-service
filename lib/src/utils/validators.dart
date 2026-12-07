// Input Validation Utilities

import 'package:formz/formz.dart';

/// Email validation
class Email extends FormzInput<String, EmailValidationError> {
  const Email.pure() : super.pure('');
  const Email.dirty([super.value = '']) : super.dirty();

  static final _emailRegExp = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  @override
  EmailValidationError? validator(String value) {
    return _emailRegExp.hasMatch(value) ? null : EmailValidationError.invalid;
  }
}

enum EmailValidationError { invalid }

/// Password validation
class Password extends FormzInput<String, PasswordValidationError> {
  const Password.pure() : super.pure('');
  const Password.dirty([super.value = '']) : super.dirty();

  @override
  PasswordValidationError? validator(String value) {
    if (value.length < 8) return PasswordValidationError.tooShort;
    if (!value.contains(RegExp('[A-Z]'))) {
      return PasswordValidationError.noUppercase;
    }
    if (!value.contains(RegExp('[a-z]'))) {
      return PasswordValidationError.noLowercase;
    }
    if (!value.contains(RegExp('[0-9]'))) {
      return PasswordValidationError.noDigit;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return PasswordValidationError.noSpecialChar;
    }
    return null;
  }
}

enum PasswordValidationError {
  tooShort,
  noUppercase,
  noLowercase,
  noDigit,
  noSpecialChar,
}

/// Confirm Password validation
class ConfirmPassword
    extends FormzInput<String, ConfirmPasswordValidationError> {
  const ConfirmPassword.pure({this.password = ''}) : super.pure('');
  const ConfirmPassword.dirty({required this.password, String value = ''})
      : super.dirty(value);

  final String password;

  @override
  ConfirmPasswordValidationError? validator(String value) {
    return value == password ? null : ConfirmPasswordValidationError.mismatch;
  }
}

enum ConfirmPasswordValidationError { mismatch }

/// Name validation
class Name extends FormzInput<String, NameValidationError> {
  const Name.pure() : super.pure('');
  const Name.dirty([super.value = '']) : super.dirty();

  static final _nameRegExp = RegExp(r"^[a-zA-Z\s\-'.]{2,50}$");

  @override
  NameValidationError? validator(String value) {
    if (value.trim().isEmpty) return NameValidationError.empty;
    if (value.trim().length < 2) return NameValidationError.tooShort;
    if (!_nameRegExp.hasMatch(value.trim())) {
      return NameValidationError.invalidCharacters;
    }
    return null;
  }
}

enum NameValidationError { empty, tooShort, invalidCharacters }

/// Phone number validation
class PhoneNumber extends FormzInput<String, PhoneValidationError> {
  const PhoneNumber.pure() : super.pure('');
  const PhoneNumber.dirty([super.value = '']) : super.dirty();

  static final _phoneRegExp = RegExp(r'^\+?[0-9\s\-\(\)]{10,15}$');

  @override
  PhoneValidationError? validator(String value) {
    var digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 10) return PhoneValidationError.tooShort;
    if (digitsOnly.length > 15) return PhoneValidationError.tooLong;
    if (!_phoneRegExp.hasMatch(value)) {
      return PhoneValidationError.invalidFormat;
    }
    return null;
  }
}

enum PhoneValidationError { tooShort, tooLong, invalidFormat }

/// Vehicle registration number validation
class RegistrationNumber
    extends FormzInput<String, RegistrationValidationError> {
  const RegistrationNumber.pure() : super.pure('');
  const RegistrationNumber.dirty([super.value = '']) : super.dirty();

  @override
  RegistrationValidationError? validator(String value) {
    var cleaned = value.replaceAll(RegExp(r'[\s\-]'), '').toUpperCase();
    if (cleaned.length < 4) return RegistrationValidationError.tooShort;
    if (cleaned.length > 15) return RegistrationValidationError.tooLong;
    if (!RegExp(r'^[A-Z0-9]+$').hasMatch(cleaned)) {
      return RegistrationValidationError.invalidCharacters;
    }
    return null;
  }
}

enum RegistrationValidationError { tooShort, tooLong, invalidCharacters }

/// Mileage validation
class Mileage extends FormzInput<String, MileageValidationError> {
  const Mileage.pure() : super.pure('');
  const Mileage.dirty([super.value = '']) : super.dirty();

  @override
  MileageValidationError? validator(String value) {
    if (value.isEmpty) return null; // Optional field
    var mileage = int.tryParse(value);
    if (mileage == null) return MileageValidationError.notANumber;
    if (mileage < 0) return MileageValidationError.negative;
    if (mileage > 9999999) return MileageValidationError.tooLarge;
    return null;
  }
}

enum MileageValidationError { notANumber, negative, tooLarge }

/// Year validation
class Year extends FormzInput<String, YearValidationError> {
  const Year.pure() : super.pure('');
  const Year.dirty([super.value = '']) : super.dirty();

  @override
  YearValidationError? validator(String value) {
    if (value.isEmpty) return YearValidationError.empty;
    var year = int.tryParse(value);
    var currentYear = DateTime.now().year;
    if (year == null) return YearValidationError.notANumber;
    if (year < 1900) return YearValidationError.tooOld;
    if (year > currentYear + 1) return YearValidationError.futureYear;
    return null;
  }
}

enum YearValidationError { empty, notANumber, tooOld, futureYear }

/// Required field validation
class RequiredField extends FormzInput<String, RequiredFieldValidationError> {
  const RequiredField.pure() : super.pure('');
  const RequiredField.dirty([super.value = '']) : super.dirty();

  @override
  RequiredFieldValidationError? validator(String value) {
    return value.trim().isEmpty ? RequiredFieldValidationError.empty : null;
  }
}

enum RequiredFieldValidationError { empty }

/// Generic string length validation
class StringLength extends FormzInput<String, StringLengthValidationError> {
  const StringLength.pure({this.min = 0, this.max = 1000}) : super.pure('');
  const StringLength.dirty(
      {required this.min, required this.max, String value = ''})
      : super.dirty(value);

  final int min;
  final int max;

  @override
  StringLengthValidationError? validator(String value) {
    if (value.length < min) return StringLengthValidationError.tooShort;
    if (value.length > max) return StringLengthValidationError.tooLong;
    return null;
  }
}

enum StringLengthValidationError { tooShort, tooLong }
