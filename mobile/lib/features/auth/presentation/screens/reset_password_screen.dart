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
import '../bloc/auth_bloc.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String token;

  const ResetPasswordScreen({
    super.key,
    required this.token,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _passwordError;
  String? _confirmPasswordError;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validatePassword(String value) {
    setState(() {
      if (value.isEmpty) {
        _passwordError = 'Please enter a password';
      } else if (value.length < 8) {
        _passwordError = 'Password must be at least 8 characters';
      } else {
        _passwordError = null;
      }
    });
    _validateConfirmPassword(_confirmPasswordController.text);
  }

  void _validateConfirmPassword(String value) {
    setState(() {
      if (value.isEmpty) {
        _confirmPasswordError = 'Please confirm your password';
      } else if (value != _passwordController.text) {
        _confirmPasswordError = 'Passwords do not match';
      } else {
        _confirmPasswordError = null;
      }
    });
  }

  void _handleResetPassword() {
    _validatePassword(_passwordController.text);
    _validateConfirmPassword(_confirmPasswordController.text);

    if (_passwordError == null &&
        _confirmPasswordError == null &&
        _formKey.currentState?.validate() == true) {
      context.read<AuthBloc>().add(
            ResetPasswordEvent(
              token: widget.token,
              newPassword: _passwordController.text,
              newPassword2: _confirmPasswordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Reset Password',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Reset password is a root route, so back button will be hidden automatically
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is ResetPasswordSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success500,
              ),
            );
            // Navigate to login after showing success message
            Future.delayed(AppMotion.motionDefault, () {
              // 250ms
              if (context.mounted) {
                context.go('/login');
              }
            });
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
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
                    'Create New Password',
                    style: AppTypography.displayXL(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    'Please enter your new password below.',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
                  AppTextField(
                    label: 'New Password',
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    errorText: _passwordError,
                    onChanged: _validatePassword,
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: Semantics(
                      label:
                          _obscurePassword ? 'Show password' : 'Hide password',
                      button: true,
                      child: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Confirm Password',
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    errorText: _confirmPasswordError,
                    onChanged: _validateConfirmPassword,
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: Semantics(
                      label: _obscureConfirmPassword
                          ? 'Show confirm password'
                          : 'Hide confirm password',
                      button: true,
                      child: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Reset Password',
                    variant: ButtonVariant.primary,
                    isLoading: state is AuthLoading,
                    onPressed:
                        state is AuthLoading ? null : _handleResetPassword,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Back to Login',
                    variant: ButtonVariant.text,
                    onPressed: () => context.go('/login'),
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
