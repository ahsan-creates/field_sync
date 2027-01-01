import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/auth_session_provider.dart';
import 'package:field_sync/shared/domain/models/api_failure.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/widgets/inputs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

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
                      context.l10n.appName,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _hasCode
                          ? context.l10n.enterCodePrompt
                          : context.l10n.signInPrompt,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppTextField(
                      label: context.l10n.email,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (_hasCode) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: context.l10n.inviteCode,
                        hint: context.l10n.inviteCodeHint,
                        controller: _code,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: _hasCode
                          ? context.l10n.newPassword
                          : context.l10n.password,
                      hint: _hasCode
                          ? context.l10n.minPasswordHint(_minPasswordLength)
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
                          : Text(
                              _hasCode
                                  ? context.l10n.setPassword
                                  : context.l10n.signIn,
                            ),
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
                            ? context.l10n.havePassword
                            : context.l10n.haveCode,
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
    final l10n = context.l10n;
    if (!_email.text.contains('@')) return l10n.needEmail;
    if (_hasCode && _code.text.trim().isEmpty) return l10n.needCode;
    if (_password.text.isEmpty) return l10n.needPassword;
    if (_hasCode && _password.text.length < _minPasswordLength) {
      return l10n.passwordTooShort(_minPasswordLength);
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
    final l10n = context.l10n;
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
      error = _message(l10n, failure);
    } on Exception {
      error = l10n.couldNotSignIn;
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
      title: context.l10n.deleteOtherTitle,
      message: context.l10n.otherAccountUnsent(unsent),
      confirmLabel: context.l10n.deleteAndSignIn,
      cancelLabel: context.l10n.cancel,
      isDestructive: true,
    );
  }

  String _message(AppLocalizations l10n, ApiFailure failure) =>
      switch (failure.code) {
        'invalid_credentials' => l10n.wrongPassword,
        'invalid_invite' => l10n.badInvite,
        'too_many_requests' => l10n.tooManyAttempts,
        'validation_failed' => l10n.checkInput,
        ApiFailure.unreachable => l10n.unreachable,
        ApiFailure.notConfigured => l10n.notConfigured,
        _ => l10n.somethingWrong,
      };
}
