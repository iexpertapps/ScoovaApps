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
import '../../../../../core/utils/context_helper.dart';
import '../../../people/presentation/bloc/people_bloc.dart';
import '../../../people/domain/entities/person.dart';

class EditStaffScreen extends StatefulWidget {
  final String schoolId;
  final String personId;
  final Person? person; // Optional pre-loaded person data

  const EditStaffScreen({
    super.key,
    required this.schoolId,
    required this.personId,
    this.person,
  });

  @override
  State<EditStaffScreen> createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends State<EditStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _bioController;
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  Person? _currentPerson;

  @override
  void initState() {
    super.initState();
    _currentPerson = widget.person;
    _nameController = TextEditingController(text: _currentPerson?.name ?? '');
    _titleController = TextEditingController(text: _currentPerson?.title ?? '');
    _bioController = TextEditingController(text: _currentPerson?.bio ?? '');

    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load person if not provided
    if (_currentPerson == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ContextHelper.safeWithBloc<PeopleBloc>(
            context,
            (bloc) => bloc.add(LoadPersonProfileEvent(widget.personId)),
          );
        }
      });
    }
  }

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
            UpdatePersonEvent(
              personId: widget.personId,
              name: _nameController.text.trim(),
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
      appBar: const AppAppBar(title: 'Edit Staff Member'),
      body: BlocConsumer<PeopleBloc, PeopleState>(
        listener: (context, state) {
          if (state is PersonLoaded && _currentPerson == null) {
            setState(() {
              _currentPerson = state.person;
              _nameController.text = state.person.name;
              _titleController.text = state.person.title ?? '';
              _bioController.text = state.person.bio ?? '';
            });
          } else if (state is PersonUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Staff member updated successfully'),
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
          final isLoading = state is PeopleLoading || state is PersonUpdating;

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
                          onPressed: isLoading
                              ? null
                              : () => _pickImage(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: AppButton(
                          label: 'Gallery',
                          variant: ButtonVariant.secondary,
                          icon: const Icon(Icons.photo_library_outlined,
                              size: 20),
                          onPressed: isLoading
                              ? null
                              : () => _pickImage(ImageSource.gallery),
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
                      onPressed: isLoading
                          ? null
                          : () {
                              setState(() {
                                _selectedImage = null;
                              });
                            },
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ] else if (_currentPerson?.imageUrl != null) ...[
                    Container(
                      height: 150,
                      width: 150,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: ClipRRect(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        child: Image.network(
                          _currentPerson!.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              size: 64,
                              color: AppColors.neutral500,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Name (Required)
                  AppTextField(
                    label: 'Name *',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.person_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Title/Position
                  AppTextField(
                    label: 'Position/Title',
                    controller: _titleController,
                    prefixIcon: const Icon(Icons.work_outline),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),

                  // Bio
                  AppTextField(
                    label: 'Bio',
                    controller: _bioController,
                    maxLines: 5,
                    prefixIcon: const Icon(Icons.description_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing8),

                  // Submit Button
                  AppButton(
                    label: 'Save Changes',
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
