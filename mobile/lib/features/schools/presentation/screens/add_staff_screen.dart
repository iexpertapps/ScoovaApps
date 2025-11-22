import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../people/presentation/bloc/people_bloc.dart';

class AddStaffScreen extends StatefulWidget {
  final String schoolId;

  const AddStaffScreen({super.key, required this.schoolId});

  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _bioController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    }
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

      context.read<PeopleBloc>().add(
            CreatePersonEvent(
              name: _nameController.text.trim(),
              schoolId: widget.schoolId,
              title: _titleController.text.trim().isNotEmpty
                  ? _titleController.text.trim()
                  : null,
              bio: _bioController.text.trim().isNotEmpty
                  ? _bioController.text.trim()
                  : null,
              imageFile: _selectedImage,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Add Staff Member'),
      body: BlocConsumer<PeopleBloc, PeopleState>(
        listener: (context, state) {
          if (state is PersonCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Staff member added successfully'),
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
          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image Selection
                  Text(
                    'Profile Photo',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Camera',
                          variant: ButtonVariant.secondary,
                          icon: const Icon(Icons.camera_alt_outlined, size: 20),
                          onPressed: () => _pickImage(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: AppButton(
                          label: 'Gallery',
                          variant: ButtonVariant.secondary,
                          icon: const Icon(Icons.photo_library_outlined,
                              size: 20),
                          onPressed: () => _pickImage(ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Image Preview
                  if (_selectedImage != null) ...[
                    Container(
                      height: 150,
                      width: 150,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: ClipRRect(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    AppButton(
                      label: 'Remove Photo',
                      variant: ButtonVariant.text,
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Name (Required)
                  AppTextField(
                    label: 'Name *',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.person_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Title/Position
                  AppTextField(
                    label: 'Position/Title',
                    controller: _titleController,
                    prefixIcon: const Icon(Icons.work_outline),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Bio
                  AppTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 5,
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing8),

                  // Submit Button
                  AppButton(
                    label: 'Add Staff Member',
                    variant: ButtonVariant.primary,
                    isLoading: state is PersonCreating,
                    onPressed: state is PersonCreating ? null : _handleSubmit,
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
