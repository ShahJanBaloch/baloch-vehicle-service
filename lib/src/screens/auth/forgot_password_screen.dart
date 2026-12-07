import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:baloch_vehicle_service/src/widgets/widgets.dart';
import 'package:baloch_vehicle_service/src/providers/providers.dart';
import 'package:baloch_vehicle_service/src/utils/validators.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  Email _email = const Email.pure();
  bool _isLoading = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onEmailChanged(String v) => setState(() => _email = Email.dirty(v));

  Future<void> _resetPassword() async {
    if (!_email.isValid) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    var authNotifier = ref.read(authStateProvider.notifier);
    var result = await authNotifier.resetPassword(_email.value);

    if (!mounted) return;
    result.when(
      success: (_) => setState(() {
        _emailSent = true;
        _isLoading = false;
      }),
      failure: (e) => setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/auth/login')),
          title: const Text('Reset Password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: _emailSent
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    Center(
                        child: Icon(Icons.mark_email_read_outlined,
                            size: 80, color: theme.colorScheme.primary)),
                    const SizedBox(height: 24),
                    Center(
                        child: Text('Email Sent',
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700))),
                    const SizedBox(height: 8),
                    Center(
                        child: Text(
                            'We\'ve sent password reset instructions to\n${_email.value}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                            textAlign: TextAlign.center)),
                    const SizedBox(height: 40),
                    PrimaryButton(
                        label: 'Back to Login',
                        onPressed: () => context.go('/auth/login')),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    Center(
                        child: Icon(Icons.lock_reset,
                            size: 80, color: theme.colorScheme.primary)),
                    const SizedBox(height: 24),
                    Center(
                        child: Text('Forgot Password?',
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700))),
                    const SizedBox(height: 8),
                    Center(
                        child: Text(
                            'Enter your email and we\'ll send you reset instructions',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                            textAlign: TextAlign.center)),
                    const SizedBox(height: 40),
                    FormzInputWidget<Email>(
                        input: _email,
                        label: 'Email',
                        hint: 'Enter your email',
                        onChanged: _onEmailChanged,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer
                                  .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8)),
                          child: Row(children: [
                            Icon(Icons.error_outline,
                                color: theme.colorScheme.error, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(_errorMessage!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.error)))
                          ])),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                        label: 'Send Reset Link',
                        isLoading: _isLoading,
                        onPressed: _email.isValid && !_isLoading
                            ? _resetPassword
                            : null),
                  ],
                ),
        ),
      ),
    );
  }
}
