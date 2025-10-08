// Login Screen with Google Sign-In, Email/Password, and Phone OTP.
// Fully integrated with AuthBloc for state management and error handling.

import 'package:carcode_eg/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/auth/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
   late AppLocalizations l10n ;

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  String? _verificationId;

  LoginMethod _selectedMethod = LoginMethod.google;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _signInWithGoogle() {
    context.read<AuthBloc>().add(const AuthSignInWithGoogle());
  }

  void _signInWithEmail() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthSignInWithEmailPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    }
  }

  void _signUpWithEmail() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthSignUpWithEmailPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          name: 'User', // TODO: Add name field
        ),
      );
    }
  }

  void _signInWithPhone() {
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الرجاء إدخال رقم الهاتف')));
      return;
    }

    context.read<AuthBloc>().add(
      AuthSignInWithPhone(
        phoneNumber: _phoneController.text.trim(),
        onCodeSent: (verificationId, resendToken) {
          setState(() {
            _verificationId = verificationId;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('تم إرسال رمز التحقق')));
        },
        onError: (error) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error)));
        },
      ),
    );
  }

  void _verifyOtp() {
    if (_verificationId == null || _otpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الرجاء إدخال رمز التحقق')));
      return;
    }

    context.read<AuthBloc>().add(
      AuthVerifyPhoneOtp(
        verificationId: _verificationId!,
        smsCode: _otpController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
 l10n = AppLocalizations.of(context)!;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          // Navigate to home on successful authentication
          context.go(
            '/vin-input',
            extra: l10n.enterVin,
          );
        } else if (state is AuthFailureState) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: theme.colorScheme.error,
              action: SnackBarAction(
                label: AppLocalizations.of(context)!.retry,
                textColor: Colors.white,
                onPressed: () {
                  // Retry based on selected method
                  if (_selectedMethod == LoginMethod.google) {
                    _signInWithGoogle();
                  }
                },
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: theme.colorScheme.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),

                  // App Logo/Title
                  Icon(
                    Icons.directions_car,
                    size: 80,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'CarCode EG',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.welcome,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onBackground.withValues(
                        alpha: 0.7,
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Google Sign-In Button
                  _GoogleSignInButton(
                    onPressed: isLoading ? null : _signInWithGoogle,
                    isLoading:
                        isLoading && _selectedMethod == LoginMethod.google,
                  ),

                  const SizedBox(height: 24),

                  // Divider with "OR"
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          AppLocalizations.of(context)!.or,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onBackground.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Method Selector
                  SegmentedButton<LoginMethod>(
                    segments: [
                      ButtonSegment(
                        value: LoginMethod.email,
                        label: Text(AppLocalizations.of(context)!.email),
                        icon: const Icon(Icons.email_outlined, size: 18),
                      ),
                      ButtonSegment(
                        value: LoginMethod.phone,
                        label: Text(AppLocalizations.of(context)!.phone),
                        icon: const Icon(Icons.phone_outlined, size: 18),
                      ),
                    ],
                    selected: {_selectedMethod},
                    onSelectionChanged: (Set<LoginMethod> newSelection) {
                      setState(() {
                        _selectedMethod = newSelection.first;
                        _verificationId = null; // Reset OTP state
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // Email/Password or Phone Form
                  if (_selectedMethod == LoginMethod.email)
                    _EmailPasswordForm(
                      formKey: _formKey,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscurePassword: _obscurePassword,
                      onObscureToggle: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      onSignIn: isLoading ? null : _signInWithEmail,
                      onSignUp: isLoading ? null : _signUpWithEmail,
                      isLoading: isLoading,
                    )
                  else
                    _PhoneOtpForm(
                      phoneController: _phoneController,
                      otpController: _otpController,
                      verificationId: _verificationId,
                      onSendOtp: isLoading ? null : _signInWithPhone,
                      onVerifyOtp: isLoading ? null : _verifyOtp,
                      isLoading: isLoading,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

enum LoginMethod { google, email, phone }

class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _GoogleSignInButton({required this.onPressed, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
 
    return SizedBox(
      height: 56,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: theme.colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              )
            : Image.asset(
                'assets/images/google_logo.png',
                width: 24,
                height: 24,
                errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata),
              ),
        label: Text(
           'Sign in with Google',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _EmailPasswordForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onObscureToggle;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignUp;
  final bool isLoading;

  const _EmailPasswordForm({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onObscureToggle,
    required this.onSignIn,
    required this.onSignUp,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return isArabic
                    ? 'الرجاء إدخال البريد الإلكتروني'
                    : 'Please enter email';
              }
              if (!value.contains('@')) {
                return isArabic ? 'بريد إلكتروني غير صالح' : 'Invalid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            decoration: InputDecoration(
              labelText: isArabic ? 'كلمة المرور' : 'Password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onObscureToggle,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return isArabic
                    ? 'الرجاء إدخال كلمة المرور'
                    : 'Please enter password';
              }
              if (value.length < 6) {
                return isArabic
                    ? 'كلمة المرور قصيرة جدًا'
                    : 'Password too short';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: onSignIn,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isArabic ? 'تسجيل الدخول' : 'Sign In',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 56,
            child: OutlinedButton(
              onPressed: onSignUp,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                isArabic ? 'إنشاء حساب جديد' : 'Create Account',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneOtpForm extends StatelessWidget {
  final TextEditingController phoneController;
  final TextEditingController otpController;
  final String? verificationId;
  final VoidCallback? onSendOtp;
  final VoidCallback? onVerifyOtp;
  final bool isLoading;

  const _PhoneOtpForm({
    required this.phoneController,
    required this.otpController,
    required this.verificationId,
    required this.onSendOtp,
    required this.onVerifyOtp,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: isArabic ? 'رقم الهاتف' : 'Phone Number',
            prefixIcon: const Icon(Icons.phone_outlined),
            hintText: '+20 1234567890',
          ),
          enabled: verificationId == null,
        ),
        const SizedBox(height: 16),
        if (verificationId != null) ...[
          TextField(
            controller: otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: isArabic ? 'رمز التحقق' : 'OTP Code',
              prefixIcon: const Icon(Icons.sms_outlined),
              hintText: '123456',
            ),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: verificationId == null ? onSendOtp : onVerifyOtp,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    verificationId == null
                        ? (isArabic ? 'إرسال رمز التحقق' : 'Send OTP')
                        : (isArabic ? 'تحقق' : 'Verify'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
