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
import '../bloc/school_bloc.dart';

class UploadSchoolImageScreen extends StatefulWidget {
  final String schoolId;

  const UploadSchoolImageScreen({super.key, required this.schoolId});

  @override
  State<UploadSchoolImageScreen> createState() =>
      _UploadSchoolImageScreenState();
}

class _UploadSchoolImageScreenState extends State<UploadSchoolImageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  int? _order;

  @override
  void dispose() {
    _captionController.dispose();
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

  void _handleUpload() {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image to upload'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<SchoolBloc>().add(
          UploadSchoolImageEvent(
            schoolId: widget.schoolId,
            imageFile: _selectedImage!,
            caption: _captionController.text.trim().isNotEmpty
                ? _captionController.text.trim()
                : null,
            order: _order,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Upload Image'),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolImageUploaded) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image uploaded successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
            context.pop();
          } else if (state is SchoolError) {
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
                    'Select Image',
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
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: ClipRRect(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    AppButton(
                      label: 'Remove Image',
                      variant: ButtonVariant.text,
                      onPressed: () {
                        setState(() {
                          _selectedImage = null;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ] else ...[
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 48,
                              color: AppColors.neutral500,
                            ),
                            const SizedBox(height: AppSpacing.spacing2),
                            Text(
                              'No image selected',
                              style: AppTypography.bodyM(
                                color: AppColors.neutral500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Caption
                  AppTextField(
                    label: 'Caption (Optional)',
                    controller: _captionController,
                    maxLines: 2,
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Upload Button
                  AppButton(
                    label: 'Upload Image',
                    variant: ButtonVariant.primary,
                    isLoading: state is SchoolImageUploading,
                    onPressed:
                        state is SchoolImageUploading ? null : _handleUpload,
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
