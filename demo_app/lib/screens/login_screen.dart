import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/contacts_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialSignUp = false});

  final bool initialSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late bool _isSignUp = widget.initialSignUp;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _rememberMe = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String name = _nameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    final String confirm = _confirmPasswordController.text;

    if ((_isSignUp && name.isEmpty) ||
        email.isEmpty ||
        password.isEmpty ||
        (_isSignUp && confirm.isEmpty)) {
      setState(() => _error = l10n.fillAllFieldsError);
      return;
    }

    if (!email.contains('@')) {
      setState(() => _error = l10n.invalidEmailError);
      return;
    }

    if (password.length < 6) {
      setState(() => _error = l10n.shortPasswordError);
      return;
    }

    if (_isSignUp && password != confirm) {
      setState(() => _error = l10n.passwordMismatchError);
      return;
    }

    setState(() {
      _error = null;
      _isSubmitting = true;
    });

    final ContactsModel model = context.read<ContactsModel>();
    try {
      final AuthUser user = _isSignUp
          ? await model.signup(
              name: name,
              email: email,
              password: password,
              rememberMe: _rememberMe,
            )
          : await model.login(
              email: email,
              password: password,
              rememberMe: _rememberMe,
            );
      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              _isSignUp ? l10n.signupSuccessTitle : l10n.loginSuccessTitle,
              style: const TextStyle(color: AppPalette.texte),
            ),
            content: Text(
              l10n.welcomeUser(user.name.isEmpty ? user.email : user.name),
              style: const TextStyle(color: AppPalette.texteDoux),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.pushReplacementNamed(context, '/home');
                },
                child: Text(
                  l10n.okButton,
                  style: const TextStyle(color: AppPalette.principal),
                ),
              ),
            ],
          );
        },
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Erreur inattendue');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final ContactsModel model = context.watch<ContactsModel>();

    return Scaffold(
      body: Container(
        decoration: AppTheme.backgroundDecoration,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, right: 12, left: 12),
                  child: TextButton.icon(
                    onPressed: model.toggleLocale,
                    icon: const Icon(Icons.language, color: Colors.white),
                    label: Text(
                      model.locale.languageCode.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Scrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                _isSignUp
                                    ? l10n.createAccountTitle
                                    : l10n.welcomeBack,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _isSignUp
                                    ? l10n.signupSubtitle
                                    : l10n.loginSubtitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppPalette.principalClair,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: AppTheme.cardDecoration,
                                child: Column(
                                  children: <Widget>[
                                    if (_isSignUp) ...<Widget>[
                                      TextField(
                                        controller: _nameController,
                                        style: const TextStyle(
                                          color: AppPalette.texte,
                                        ),
                                        decoration: AppTheme.inputDecoration(
                                          l10n.fullNameLabel,
                                          Icons.person_outline,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    TextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: const TextStyle(
                                        color: AppPalette.texte,
                                      ),
                                      decoration: AppTheme.inputDecoration(
                                        l10n.emailLabel,
                                        Icons.email_outlined,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    TextField(
                                      controller: _passwordController,
                                      obscureText: _hidePassword,
                                      style: const TextStyle(
                                        color: AppPalette.texte,
                                      ),
                                      decoration: AppTheme.inputDecoration(
                                        l10n.passwordLabel,
                                        Icons.lock_outline,
                                        suffix: IconButton(
                                          icon: Icon(
                                            _hidePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                            color: AppPalette.texteDoux,
                                          ),
                                          onPressed: () => setState(
                                            () =>
                                                _hidePassword = !_hidePassword,
                                          ),
                                        ),
                                      ),
                                      onSubmitted: (_) {
                                        if (!_isSignUp) {
                                          _submit();
                                        }
                                      },
                                    ),
                                    if (_isSignUp) ...<Widget>[
                                      const SizedBox(height: 16),
                                      TextField(
                                        controller: _confirmPasswordController,
                                        obscureText: _hideConfirmPassword,
                                        style: const TextStyle(
                                          color: AppPalette.texte,
                                        ),
                                        decoration: AppTheme.inputDecoration(
                                          l10n.confirmPasswordLabel,
                                          Icons.lock_reset,
                                          suffix: IconButton(
                                            icon: Icon(
                                              _hideConfirmPassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                        .visibility_off_outlined,
                                              color: AppPalette.texteDoux,
                                            ),
                                            onPressed: () => setState(
                                              () => _hideConfirmPassword =
                                                  !_hideConfirmPassword,
                                            ),
                                          ),
                                        ),
                                        onSubmitted: (_) => _submit(),
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      children: <Widget>[
                                        Checkbox(
                                          value: _rememberMe,
                                          activeColor: AppPalette.principal,
                                          onChanged: (bool? value) => setState(
                                            () => _rememberMe = value ?? true,
                                          ),
                                        ),
                                        Text(
                                          l10n.rememberMe,
                                          style: const TextStyle(
                                            color: AppPalette.texteDoux,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_error != null)
                                      Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(
                                          bottom: 12,
                                          top: 4,
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0x1AE29578),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          _error!,
                                          style: const TextStyle(
                                            color: AppPalette.accent,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 54,
                                      child: ElevatedButton(
                                        onPressed: _isSubmitting
                                            ? null
                                            : _submit,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppPalette.principal,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                        ),
                                        child: _isSubmitting
                                            ? const SizedBox(
                                                width: 22,
                                                height: 22,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : Text(
                                                _isSignUp
                                                    ? l10n.signupButton
                                                    : l10n.loginButton,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          _isSignUp
                                              ? l10n.hasAccountPrompt
                                              : l10n.noAccountPrompt,
                                          style: const TextStyle(
                                            color: AppPalette.texteDoux,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() {
                                              _isSignUp = !_isSignUp;
                                              _error = null;
                                            });
                                          },
                                          child: Text(
                                            _isSignUp
                                                ? l10n.loginButton
                                                : l10n.signupButton,
                                            style: const TextStyle(
                                              color: AppPalette.principal,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
