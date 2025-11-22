import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../bloc/survey_bloc.dart';

class SurveyInvitationScreen extends StatefulWidget {
  final String surveyId;

  const SurveyInvitationScreen({
    super.key,
    required this.surveyId,
  });

  @override
  State<SurveyInvitationScreen> createState() => _SurveyInvitationScreenState();
}

class _SurveyInvitationScreenState extends State<SurveyInvitationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailsController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _emailsController.dispose();
    super.dispose();
  }

  void _handleSendInvitation() {
    if (_formKey.currentState!.validate()) {
      final emailList = <String>[];
      
      // Add single email if provided
      if (_emailController.text.trim().isNotEmpty) {
        emailList.add(_emailController.text.trim());
      }
      
      // Add bulk emails if provided
      if (_emailsController.text.trim().isNotEmpty) {
        final bulkEmails = _emailsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
        emailList.addAll(bulkEmails);
      }
      
      if (emailList.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter at least one email address')),
        );
        return;
      }
      
      // Validate email format
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
      final invalidEmails = emailList.where((e) => !emailRegex.hasMatch(e)).toList();
      if (invalidEmails.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid email addresses: ${invalidEmails.join(', ')}')),
        );
        return;
      }
      
      context.read<SurveyBloc>().add(
            SendInvitationsEvent(
              surveyId: widget.surveyId,
              emailList: emailList,
              subject: 'Survey Invitation',
              message: 'Please complete this survey',
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Send Survey Invitation'),
      body: BlocConsumer<SurveyBloc, SurveyState>(
        listener: (context, state) {
          if (state is InvitationsSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Invitations sent successfully'),
              ),
            );
            // Clear form
            _emailController.clear();
            _emailsController.clear();
          } else if (state is SurveyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is SurveyLoading) {
            return const Center(child: AppLoader());
          }

          return SingleChildScrollView(
            padding: AppSpacing.all(AppSpacing.spacing4),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Single Invitation'),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Email Address',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    hint: 'Enter email address',
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  const SectionHeader(title: 'Bulk Invitation'),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Email Addresses (comma-separated)',
                    controller: _emailsController,
                    keyboardType: TextInputType.text,
                    maxLines: 5,
                    hint: 'email1@example.com, email2@example.com',
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Send Invitations',
                    variant: ButtonVariant.primary,
                    onPressed: _handleSendInvitation,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Upload CSV',
                    variant: ButtonVariant.secondary,
                    icon: const Icon(Icons.upload_file, size: 20),
                    onPressed: () {
                      context.go('/surveys/${widget.surveyId}/upload-csv');
                    },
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

