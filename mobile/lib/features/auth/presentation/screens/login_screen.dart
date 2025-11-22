import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/motion.dart';
import '../../../../../core/tokens/token_manager.dart';
import '../../../../../core/di/injection.dart' show getIt;
import '../bloc/auth_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateEmail(String value) {
    setState(() {
      if (value.isEmpty) {
        _emailError = 'Please enter your email';
      } else if (!value.contains('@')) {
        _emailError = 'Please enter a valid email';
      } else {
        _emailError = null;
      }
    });
  }

  void _validatePassword(String value) {
    setState(() {
      if (value.isEmpty) {
        _passwordError = 'Please enter your password';
      } else if (value.length < 8) {
        _passwordError = 'Password must be at least 8 characters';
      } else {
        _passwordError = null;
      }
    });
  }

  void _handleLogin() {
    // Validate all fields
    _validateEmail(_emailController.text);
    _validatePassword(_passwordController.text);

    // Check if validation passed (no errors)
    if (_emailError == null && _passwordError == null) {
      context.read<AuthBloc>().add(
            LoginEvent(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Login',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Login is a root route, so back button will be hidden automatically
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) async {
          if (state is AuthAuthenticated) {
            // Wait to ensure token is fully saved to storage
            // Token is saved in the data source, but storage might be async
            await Future.delayed(AppMotion.motionSpring * 2); // 800ms

            if (context.mounted) {
              // Double-check token is saved
              final tokenManager = getIt<TokenManager>();
              final token = await tokenManager.getAccessToken();

              if (token != null && token.isNotEmpty) {
                // Token confirmed - navigate directly
                // The redirect should allow this since we have a token
                context.go('/dashboard');
              } else {
                // Token still not saved, wait more
                debugPrint('Token not found, waiting more...');
                await Future.delayed(AppMotion.motionSpring); // 400ms
                final retryToken = await tokenManager.getAccessToken();
                if (retryToken != null &&
                    retryToken.isNotEmpty &&
                    context.mounted) {
                  context.go('/dashboard');
                } else {
                  debugPrint('Token still not found after retry');
                }
              }
            }
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
                duration: AppMotion.motionSpring * 2, // 800ms
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.spacing8),
                  Text(
                    'Welcome Back',
                    style: AppTypography.displayXL(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    'Sign in to continue',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
                  AppTextField(
                    label: 'Email',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _emailError,
                    onChanged: _validateEmail,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Password',
                    controller: _passwordController,
                    obscureText: true,
                    errorText: _passwordError,
                    onChanged: _validatePassword,
                    prefixIcon: const Icon(Icons.lock_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Login',
                    variant: ButtonVariant.primary,
                    isLoading: state is AuthLoading,
                    onPressed: state is AuthLoading ? null : _handleLogin,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      label: 'Forgot Password',
                      button: true,
                      child: TextButton(
                        onPressed: () => context.go('/forgot-password'),
                        child: Text(
                          'Forgot Password?',
                          style: AppTypography.caption(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Don\'t have an account? Register',
                    variant: ButtonVariant.text,
                    onPressed: () => context.go('/register'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
