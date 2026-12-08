import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/widgets/auth/auth_page_layout.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/utils/validators.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  Name _name = const Name.pure();
  Email _email = const Email.pure();
  PhoneNumber _phone = const PhoneNumber.pure();
  Password _password = const Password.pure();
  ConfirmPassword _confirmPassword = const ConfirmPassword.pure();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onNameChanged(String v) => setState(() => _name = Name.dirty(v));
  void _onEmailChanged(String v) => setState(() => _email = Email.dirty(v));
  void _onPhoneChanged(String v) =>
      setState(() => _phone = PhoneNumber.dirty(v));
  void _onPasswordChanged(String v) {
    setState(() {
      _password = Password.dirty(v);
      _confirmPassword =
          ConfirmPassword.dirty(password: v, value: _confirmPassword.value);
    });
  }

  void _onConfirmChanged(String v) => setState(() => _confirmPassword =
      ConfirmPassword.dirty(password: _password.value, value: v));

  bool get _isValid =>
      _name.isValid &&
      _email.isValid &&
      _phone.isValid &&
      _password.isValid &&
      _confirmPassword.isValid;

  Future<void> _signUp() async {
    if (!_isValid) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    var authNotifier = ref.read(authStateProvider.notifier);
    var result = await authNotifier.signUp(
      email: _email.value,
      password: _password.value,
      fullName: _name.value,
      phone: _phone.value,
    );

    if (!mounted) return;
    result.when(
      success: (_) {
        if (ref.read(authStateProvider) is AuthAuthenticated) {
          context.go('/home');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Account created in Supabase Auth. Confirm your email, then '
                'sign in to finish saving your profile.',
              ),
            ),
          );
          context.go('/auth/login');
        }
      },
      failure: (e) => setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageLayout(
      eyebrow: 'Join Baloch Vehicle',
      heading: 'Create your account',
      subtitle: 'Keep your vehicle details and service bookings together.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormzInputWidget<Name>(
            input: _name,
            label: 'Full name',
            hint: 'Enter your full name',
            onChanged: _onNameChanged,
            prefixIcon: Icons.person_outline_rounded,
          ),
          FormzInputWidget<Email>(
            input: _email,
            label: 'Email address',
            hint: 'name@example.com',
            onChanged: _onEmailChanged,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
          ),
          FormzInputWidget<PhoneNumber>(
            input: _phone,
            label: 'Phone number',
            hint: 'Include your country code',
            onChanged: _onPhoneChanged,
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone_outlined,
          ),
          FormzInputWidget<Password>(
            input: _password,
            label: 'Password',
            hint: '8+ characters with upper/lowercase, number and symbol',
            onChanged: _onPasswordChanged,
            obscureText: _obscurePassword,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          FormzInputWidget<ConfirmPassword>(
            input: _confirmPassword,
            label: 'Confirm password',
            hint: 'Enter your password again',
            onChanged: _onConfirmChanged,
            obscureText: _obscureConfirmation,
            prefixIcon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              tooltip: _obscureConfirmation ? 'Show password' : 'Hide password',
              icon: Icon(
                _obscureConfirmation
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () => setState(
                () => _obscureConfirmation = !_obscureConfirmation,
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            _RegistrationError(message: _errorMessage!),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Create account',
            isLoading: _isLoading,
            onPressed: _isValid && !_isLoading ? _signUp : null,
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Already have an account? ',
                  style: Theme.of(context).textTheme.bodyMedium),
              TextButton(
                onPressed: () => context.go('/auth/login'),
                child: const Text('Sign in'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RegistrationError extends StatelessWidget {
  const _RegistrationError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: .36),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: .18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
