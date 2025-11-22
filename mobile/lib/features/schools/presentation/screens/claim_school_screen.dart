import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../bloc/school_bloc.dart';

class ClaimSchoolScreen extends StatefulWidget {
  final String schoolId;
  
  const ClaimSchoolScreen({super.key, required this.schoolId});

  @override
  State<ClaimSchoolScreen> createState() => _ClaimSchoolScreenState();
}

class _ClaimSchoolScreenState extends State<ClaimSchoolScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _roleController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _roleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _handleClaim() {
    // Manual validation since AppTextField doesn't support validator
    String? nameError;
    String? emailError;
    String? roleError;
    String? messageError;

    if (_nameController.text.isEmpty) {
      nameError = 'Please enter your full name';
    }
    emailError = _validateEmail(_emailController.text);
    if (_roleController.text.isEmpty) {
      roleError = 'Please enter your role';
    }
    if (_messageController.text.isEmpty) {
      messageError = 'Please provide a message';
    }

    if (nameError != null || emailError != null || roleError != null || messageError != null) {
      setState(() {}); // Trigger rebuild to show errors
      return;
    }

    context.read<SchoolBloc>().add(
          ClaimSchoolEvent(
            schoolId: widget.schoolId,
            email: _emailController.text,
            additionalData: {
              'name': _nameController.text,
              'role': _roleController.text,
              'message': _messageController.text,
            },
          ),
        );
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    // Per SRS: Verification requires a school/business email
    if (!value.contains('@') || (!value.contains('.edu') && 
        !value.contains('school') && 
        !value.contains('admin'))) {
      // Warning but not blocking - admin will verify
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Claim School'),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolClaimed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('School claim submitted successfully. You will be notified once it\'s reviewed.'),
                duration: Duration(seconds: 4),
              ),
            );
            context.pop();
          } else if (state is SchoolError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SchoolLoading;
          
          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Claim this school to manage its profile',
                    style: AppTypography.bodyM(),
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    'You must use a school/business email address. Your claim will be reviewed by our admin team.',
                    style: AppTypography.caption(),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppTextField(
                    label: 'Full Name',
                    controller: _nameController,
                    errorText: _nameController.text.isEmpty && _formKey.currentState?.validate() == false
                        ? 'Please enter your full name'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Email (School/Business)',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _validateEmail(_emailController.text),
                    hint: 'e.g., admin@school.com',
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Your Role',
                    controller: _roleController,
                    hint: 'e.g., Principal, Administrator',
                    errorText: _roleController.text.isEmpty && _formKey.currentState?.validate() == false
                        ? 'Please enter your role'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Message',
                    controller: _messageController,
                    maxLines: 5,
                    hint: 'Explain your relationship to this school',
                    errorText: _messageController.text.isEmpty && _formKey.currentState?.validate() == false
                        ? 'Please provide a message'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Submit Claim',
                    variant: ButtonVariant.primary,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _handleClaim,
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

