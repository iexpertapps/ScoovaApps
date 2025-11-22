import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/school_bloc.dart';

class EditSchoolProfileScreen extends StatefulWidget {
  final String schoolId;

  const EditSchoolProfileScreen({super.key, required this.schoolId});

  @override
  State<EditSchoolProfileScreen> createState() =>
      _EditSchoolProfileScreenState();
}

class _EditSchoolProfileScreenState extends State<EditSchoolProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;
  late TextEditingController _websiteController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  List<String> _programs = [];
  List<String> _facilities = [];
  final TextEditingController _programController = TextEditingController();
  final TextEditingController _facilityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _descriptionController = TextEditingController();
    _cityController = TextEditingController();
    _countryController = TextEditingController();
    _websiteController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();

    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load school data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<SchoolBloc>(
          context,
          (bloc) => bloc.add(LoadSchoolProfileEvent(widget.schoolId)),
        );
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _programController.dispose();
    _facilityController.dispose();
    super.dispose();
  }

  void _populateForm(school) {
    _nameController.text = school.name ?? '';
    _descriptionController.text = school.description ?? '';
    _cityController.text = school.city ?? '';
    _countryController.text = school.country ?? '';
    _websiteController.text = school.website ?? '';
    _emailController.text = school.email ?? '';
    _phoneController.text = school.phone ?? '';
    _programs = List<String>.from(school.programs ?? []);
    _facilities = List<String>.from(school.facilities ?? []);
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      context.read<SchoolBloc>().add(
            UpdateSchoolProfileEvent(
              schoolId: widget.schoolId,
              name: _nameController.text.trim().isNotEmpty
                  ? _nameController.text.trim()
                  : null,
              description: _descriptionController.text.trim().isNotEmpty
                  ? _descriptionController.text.trim()
                  : null,
              city: _cityController.text.trim().isNotEmpty
                  ? _cityController.text.trim()
                  : null,
              country: _countryController.text.trim().isNotEmpty
                  ? _countryController.text.trim()
                  : null,
              website: _websiteController.text.trim().isNotEmpty
                  ? _websiteController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              phone: _phoneController.text.trim().isNotEmpty
                  ? _phoneController.text.trim()
                  : null,
              programs: _programs.isNotEmpty ? _programs : null,
              facilities: _facilities.isNotEmpty ? _facilities : null,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Edit School Profile'),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Profile updated successfully. Changes are pending approval.'),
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
          if (state is SchoolLoading) {
            return const Center(child: AppLoader());
          } else if (state is SchoolLoaded) {
            if (_nameController.text.isEmpty) {
              _populateForm(state.school);
            }
          }

          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Basic Info Section
                  Text(
                    'Basic Information',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'School Name',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.school_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Description',
                    controller: _descriptionController,
                    maxLines: 5,
                    prefixIcon: const Icon(Icons.description_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Location Section
                  Text(
                    'Location',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'City',
                    controller: _cityController,
                    prefixIcon: const Icon(Icons.location_city_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Country',
                    controller: _countryController,
                    prefixIcon: const Icon(Icons.public_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Contact Section
                  Text(
                    'Contact Details',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Website',
                    controller: _websiteController,
                    keyboardType: TextInputType.url,
                    prefixIcon: const Icon(Icons.language_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Email',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Phone',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Programs Section
                  Text(
                    'Programs',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildListSection(
                    items: _programs,
                    controller: _programController,
                    label: 'Add Program',
                    onAdd: () {
                      if (_programController.text.trim().isNotEmpty) {
                        setState(() {
                          _programs.add(_programController.text.trim());
                          _programController.clear();
                        });
                      }
                    },
                    onRemove: (index) {
                      setState(() {
                        _programs.removeAt(index);
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Facilities Section
                  Text(
                    'Facilities',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  _buildListSection(
                    items: _facilities,
                    controller: _facilityController,
                    label: 'Add Facility',
                    onAdd: () {
                      if (_facilityController.text.trim().isNotEmpty) {
                        setState(() {
                          _facilities.add(_facilityController.text.trim());
                          _facilityController.clear();
                        });
                      }
                    },
                    onRemove: (index) {
                      setState(() {
                        _facilities.removeAt(index);
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Additional Actions
                  Text(
                    'Additional Actions',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Upload Images',
                    variant: ButtonVariant.secondary,
                    icon: const Icon(Icons.image_outlined, size: 20),
                    onPressed: () {
                      context.push('/schools/${widget.schoolId}/upload-image');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Add Staff Member',
                    variant: ButtonVariant.secondary,
                    icon: const Icon(Icons.person_add_outlined, size: 20),
                    onPressed: () {
                      context.push('/schools/${widget.schoolId}/add-staff');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing8),

                  // Save Button
                  AppButton(
                    label: 'Save Changes',
                    variant: ButtonVariant.primary,
                    isLoading: state is SchoolUpdating,
                    onPressed: state is SchoolUpdating ? null : _handleSave,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListSection({
    required List<String> items,
    required TextEditingController controller,
    required String label,
    required VoidCallback onAdd,
    required Function(int) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: label,
                controller: controller,
                prefixIcon: const Icon(Icons.add_outlined),
              ),
            ),
            const SizedBox(width: AppSpacing.spacing2),
            AppButton(
              label: 'Add',
              variant: ButtonVariant.secondary,
              onPressed: onAdd,
            ),
          ],
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.spacing4),
          ...items.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: AppSpacing.allDirectional(AppSpacing.space_12),
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                      ),
                      child: Text(
                        entry.value,
                        style: AppTypography.bodyM(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing2),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: AppColors.error500,
                    onPressed: () => onRemove(entry.key),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}
