import 'package:flutter/material.dart';

import 'package:prosis_pro/core/app_services.dart';
import 'package:prosis_pro/core/input_validators.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/l10n/l10n_extensions.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/theme/app_theme.dart';
import 'package:prosis_pro/widgets/widgets.dart';

/// Login uses brand blue for [ColorScheme.primary] and filled buttons so the
/// global red CTA ([AppTheme.primaryButton]) does not appear on this screen.
ThemeData _loginScreenTheme(ThemeData base) {
  final blue = AppTheme.primaryBlue;
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: blue,
      onPrimary: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          base.filledButtonTheme.style?.merge(
            FilledButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: Colors.white,
            ),
          ) ??
          FilledButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style:
          base.textButtonTheme.style?.merge(
            TextButton.styleFrom(foregroundColor: blue),
          ) ??
          TextButton.styleFrom(foregroundColor: blue),
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController(
    text: 'sagar@partsconnect.us',
  );
  final _passwordController = TextEditingController(text: '123456789');

  bool isChecked = true;
  bool _obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final loginTheme = _loginScreenTheme(Theme.of(context));
    final scheme = loginTheme.colorScheme;

    return Theme(
      data: loginTheme,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: scheme.primary)),
            Align(
              alignment: Alignment.center,
              child: Container(
                margin: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.all(Radius.circular(5)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 40,
                      spreadRadius: 5,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 10, 30, 30),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Center(
                            child: Image.asset(
                              'assets/images/prosis_pro_logo.png',
                              height: 80,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.image_not_supported,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            l.loginScreenHeading,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D2D2D),
                            ),
                          ),
                          Container(
                            width: 50,
                            height: 3,
                            margin: const EdgeInsets.only(top: 8, bottom: 30),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Text(
                            l.loginUsernameLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppTextFormField(
                            controller: _usernameController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            hintText: appText(context, 'email@example.com'),
                            prefixIcon: Icon(
                              Icons.person_rounded,
                              size: 20,
                              color: scheme.primary,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            validator: (value) => InputValidators.email(
                              value,
                              emptyMessage: l.loginValidatorUsernameEmpty,
                              invalidMessage: l.loginValidatorEmailInvalid,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l.loginPasswordLb,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppTextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            hintText: l.loginPasswordFieldHint,
                            prefixIcon: Icon(
                              Icons.lock,
                              size: 20,
                              color: scheme.primary,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: scheme.primary,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                            validator: (value) => InputValidators.password(
                              value,
                              emptyMessage: l.loginValidatorPasswordEmpty,
                              tooShortMessage: l.loginValidatorPasswordLength,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: _showForgotPasswordBottomSheet,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  l.loginForgetPassword,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              SizedBox(
                                height: 20,
                                width: 20,
                                child: Checkbox(
                                  value: isChecked,
                                  onChanged: (value) {
                                    setState(() {
                                      isChecked = value ?? false;
                                    });
                                  },
                                  fillColor: WidgetStateProperty.resolveWith((
                                    Set<WidgetState> states,
                                  ) {
                                    if (states.contains(WidgetState.selected)) {
                                      return scheme.primary;
                                    }
                                    return Colors.white;
                                  }),
                                  checkColor: scheme.onPrimary,
                                  side: BorderSide(color: Colors.grey.shade400),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l.loginPrivacyPolicy,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          AppFilledButton(
                            label: l.loginBtnLb,
                            isLoading: isLoading,
                            onPressed: _handleSignIn,
                            height: 52,
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignIn() async {
    if (!isChecked) {
      context.showAppSnackBar(
        context.l10n.loginSnackAcceptPrivacy,
        variant: AppSnackBarVariant.error,
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    final result = await AppServices.authRepository.login(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });

    if (result.isSuccess) {
      context.showAppSnackBar(
        (result.successMessage != null &&
                result.successMessage!.trim().isNotEmpty)
            ? result.successMessage!
            : context.l10n.loginSnackSuccess,
        variant: AppSnackBarVariant.success,
      );
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      context.showAppSnackBar(
        result.errorMessage ?? context.l10n.loginSnackFailed,
        variant: AppSnackBarVariant.error,
      );
    }
  }

  void _showForgotPasswordBottomSheet() {
    final parentContext = context;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Theme(
          data: _loginScreenTheme(Theme.of(parentContext)),
          child: _ForgotPasswordSheet(parentContext: parentContext),
        );
      },
    );
  }
}

class _ForgotPasswordSheet extends StatefulWidget {
  const _ForgotPasswordSheet({required this.parentContext});

  final BuildContext parentContext;

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _usernameController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _usernameController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await AppServices.authRepository.requestForgotPassword(
      username: _usernameController.text,
      email: _emailController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    final l = widget.parentContext.l10n;
    if (result.isSuccess) {
      Navigator.pop(context);
      if (widget.parentContext.mounted) {
        widget.parentContext.showAppSnackBar(
          result.successMessage ?? l.loginResetLinkSent,
          variant: AppSnackBarVariant.success,
        );
      }
    } else if (widget.parentContext.mounted) {
      widget.parentContext.showAppSnackBar(
        result.errorMessage ?? l.loginSnackFailed,
        variant: AppSnackBarVariant.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sl.loginResetPasswordTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  sl.loginResetPasswordSubtitle,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                AppTextFormField(
                  controller: _usernameController,
                  labelText: sl.loginUsernameLabel,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icon(Icons.person_rounded, color: scheme.primary),
                  validator: (value) => InputValidators.email(
                    value,
                    emptyMessage: sl.loginValidatorUsernameEmpty,
                    invalidMessage: sl.loginValidatorEmailInvalid,
                  ),
                ),
                const SizedBox(height: 16),
                AppTextFormField(
                  controller: _emailController,
                  labelText: sl.myAcPersonTabEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  prefixIcon: Icon(Icons.email_rounded, color: scheme.primary),
                  validator: (value) => InputValidators.email(
                    value,
                    emptyMessage: sl.loginValidatorEmailEmpty,
                    invalidMessage: sl.loginValidatorEmailInvalid,
                  ),
                ),
                const SizedBox(height: 28),
                AppFilledButton(
                  label: sl.loginResetSendLink,
                  height: 48,
                  isLoading: _loading,
                  onPressed: _loading ? null : _handleSubmit,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _loading ? null : () => Navigator.pop(context),
                  child: Text(
                    sl.dialogCancel,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
