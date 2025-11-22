import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../bloc/auth_bloc.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _validateFirstName(String value) {
    setState(() {
      _firstNameError = value.isEmpty ? 'Please enter your first name' : null;
    });
  }

  void _validateLastName(String value) {
    setState(() {
      _lastNameError = value.isEmpty ? 'Please enter your last name' : null;
    });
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

  void _handleRegister() {
    _validateFirstName(_firstNameController.text);
    _validateLastName(_lastNameController.text);
    _validateEmail(_emailController.text);
    _validatePassword(_passwordController.text);

    if (_firstNameError == null &&
        _lastNameError == null &&
        _emailError == null &&
        _passwordError == null) {
      context.read<AuthBloc>().add(
            RegisterEvent(
              email: _emailController.text,
              password: _passwordController.text,
              firstName: _firstNameController.text,
              lastName: _lastNameController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Register',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Registration is a root route, so back button will be hidden automatically
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go('/dashboard');
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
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
                    'Create Account',
                    style: AppTypography.displayXL(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
                  AppTextField(
                    label: 'First Name',
                    controller: _firstNameController,
                    errorText: _firstNameError,
                    onChanged: _validateFirstName,
                    prefixIcon: const Icon(Icons.person_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Last Name',
                    controller: _lastNameController,
                    errorText: _lastNameError,
                    onChanged: _validateLastName,
                    prefixIcon: const Icon(Icons.person_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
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
                    label: 'Register',
                    variant: ButtonVariant.primary,
                    isLoading: state is AuthLoading,
                    onPressed: state is AuthLoading ? null : _handleRegister,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Already have an account? Login',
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
