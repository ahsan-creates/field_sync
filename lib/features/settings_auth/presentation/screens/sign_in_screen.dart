import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/widgets/inputs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';

/// Signs in with a password, or sets one using an invite code.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  /// The server's rule, checked here so the invite code is not sent in vain.
  static const int _minPasswordLength = 12;
  static const double _maxWidth = 420;

  late final TextEditingController _email = TextEditingController(
    // Filled in when an ended session brought the researcher back.
    text: ref.read(authSessionProvider).value?.email,
  );
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _hasCode = false;
  bool _isBusy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: context.colors.background,
      // Only when opened over the app, to renew an ended session.
      appBar: context.canPop() ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'FieldSync',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _hasCode
                          ? 'Enter your invite code and choose a password.'
                          : 'Sign in to continue.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: 'Email',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (_hasCode) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Invite code',
                        hint: 'XXXX-XXXX-XXXX',
                        controller: _code,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: _hasCode ? 'New password' : 'Password',
                      hint: _hasCode
                          ? 'At least $_minPasswordLength characters'
                          : null,
                      controller: _password,
                      obscureText: true,
                    ),
                    if (_error case final error?) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.colors.error),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    FilledButton(
                      onPressed: _isBusy ? null : _submit,
                      child: _isBusy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_hasCode ? 'Set password' : 'Sign in'),
                    ),
                    TextButton(
                      onPressed: _isBusy
                          ? null
                          : () => setState(() {
                              _hasCode = !_hasCode;
                              _error = null;
                              _password.clear();
                            }),
                      child: Text(
                        _hasCode
                            ? 'I already have a password'
                            : 'I have an invite code',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validate() {
    if (!_email.text.contains('@')) return 'Enter your email address.';
    if (_hasCode && _code.text.trim().isEmpty) return 'Enter the invite code.';
    if (_password.text.isEmpty) return 'Enter a password.';
    if (_hasCode && _password.text.length < _minPasswordLength) {
      return 'Use at least $_minPasswordLength characters.';
    }
    return null;
  }

  Future<void> _submit() async {
    final invalid = _validate();
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });

    final session = ref.read(authSessionProvider.notifier);
    final email = _email.text.trim();
    String? error;
    try {
      if (_hasCode) {
        await session.acceptInvite(
          email,
          _code.text.trim(),
          _password.text,
          confirmReplace: _confirmReplace,
        );
      } else {
        await session.signIn(
          email,
          _password.text,
          confirmReplace: _confirmReplace,
        );
      }
    } on ApiFailure catch (failure) {
      error = _message(failure);
    } on Exception {
      error = 'Could not sign in on this device. Try again.';
    }

    // Gone already if signing in moved on to the app.
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _error = error;
    });
    if (ref.read(authSessionProvider).value?.isAuthenticated ?? false) {
      context.go('/');
    }
  }

  Future<bool> _confirmReplace(int unsent) async {
    if (!mounted) return false;
    return confirmAction(
      context,
      title: 'Delete the other account\'s data?',
      message:
          '$unsent entries from another account have not uploaded. '
          'Signing in permanently deletes them.',
      confirmLabel: 'Delete and sign in',
      cancelLabel: 'Cancel',
      isDestructive: true,
    );
  }

  String _message(ApiFailure failure) => switch (failure.code) {
    'invalid_credentials' => 'The email or password is wrong.',
    'invalid_invite' => 'The invite code cannot be used. Ask for a new one.',
    'too_many_requests' => 'Too many attempts. Wait a minute.',
    'validation_failed' => 'Check what you entered.',
    ApiFailure.unreachable => 'Cannot reach the server. Check your connection.',
    ApiFailure.notConfigured => 'This build has no server address.',
    _ => 'Something went wrong. Try again.',
  };
}
