import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../people/presentation/bloc/people_bloc.dart';

/// Platform Admin version of Create Person Screen
/// Allows creating people without requiring a school association
class AdminCreatePersonScreen extends StatefulWidget {
  const AdminCreatePersonScreen({super.key});

  @override
  State<AdminCreatePersonScreen> createState() =>
      _AdminCreatePersonScreenState();
}

class _AdminCreatePersonScreenState extends State<AdminCreatePersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _bioController = TextEditingController();
  final _schoolIdController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    _schoolIdController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Name is required'),
            backgroundColor: AppColors.error500,
          ),
        );
        return;
      }

      final schoolId = _schoolIdController.text.trim();
      if (schoolId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('School ID is required'),
            backgroundColor: AppColors.error500,
          ),
        );
        return;
      }

      context.read<PeopleBloc>().add(
            CreatePersonEvent(
              name: _nameController.text.trim(),
              schoolId: schoolId,
              title: _titleController.text.trim().isNotEmpty
                  ? _titleController.text.trim()
                  : null,
              bio: _bioController.text.trim().isNotEmpty
                  ? _bioController.text.trim()
                  : null,
              imageFile: null, // Can be added later if needed
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Create Person'),
      body: BlocConsumer<PeopleBloc, PeopleState>(
        listener: (context, state) {
          if (state is PersonCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Person created successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
            context.pop();
          } else if (state is PeopleError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is PersonCreating;

          return SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Name *',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.person_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'School ID *',
                    controller: _schoolIdController,
                    prefixIcon: const Icon(Icons.school_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    'Enter the school ID this person belongs to',
                    style: AppTypography.caption(color: AppColors.neutral500),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Position/Title',
                    controller: _titleController,
                    prefixIcon: const Icon(Icons.work_outline),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 5,
                    prefixIcon: const Icon(Icons.description_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
                  AppButton(
                    label: 'Create Person',
                    variant: ButtonVariant.primary,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _handleSubmit,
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
