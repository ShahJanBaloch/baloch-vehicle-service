import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/widgets/auth/auth_page_layout.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/utils/validators.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  Email _email = const Email.pure();
  Password _password = const Password.pure();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  void _onEmailChanged(String value) {
    setState(() => _email = Email.dirty(value));
  }

  void _onPasswordChanged(String value) {
    setState(() => _password = Password.dirty(value));
  }

  bool get _isValid => _email.isValid && _password.isValid;

  Future<void> _signIn() async {
    if (!_isValid) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    var authNotifier = ref.read(authStateProvider.notifier);
    var result = await authNotifier.signIn(
      email: _email.value,
      password: _password.value,
    );

    if (!mounted) return;
    result.when(
      success: (_) => context.go('/home'),
      failure: (e) => setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return AuthPageLayout(
      eyebrow: 'Customer account',
      heading: 'Welcome back',
      subtitle: 'Sign in to manage your vehicles and service activities.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormzInputWidget<Email>(
            input: _email,
            label: 'Email address',
            hint: 'name@example.com',
            onChanged: _onEmailChanged,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.mail_outline_rounded,
          ),
          FormzInputWidget<Password>(
            input: _password,
            label: 'Password',
            hint: 'Enter your password',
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go('/auth/forgot-password'),
              child: const Text('Forgot password?'),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            _AuthError(message: _errorMessage!),
          ],
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Sign in',
            isLoading: _isLoading,
            onPressed: _isValid && !_isLoading ? _signIn : null,
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("New to Baloch Vehicle? ",
                  style: theme.textTheme.bodyMedium),
              TextButton(
                onPressed: () => context.go('/auth/register'),
                child: const Text('Create account'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.go('/admin/login'),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: const Text('Administrator portal'),
          ),
        ],
      ),
    );
  }
}

class _AuthError extends StatelessWidget {
  const _AuthError({required this.message});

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
