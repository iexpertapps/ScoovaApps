import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../schools/presentation/bloc/school_bloc.dart';

class AdminCreateSchoolScreen extends StatefulWidget {
  const AdminCreateSchoolScreen({super.key});

  @override
  State<AdminCreateSchoolScreen> createState() =>
      _AdminCreateSchoolScreenState();
}

class _AdminCreateSchoolScreenState extends State<AdminCreateSchoolScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _shortDescriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _curriculumController = TextEditingController();
  final _schoolTypeController = TextEditingController();
  final _totalStudentsController = TextEditingController();
  final _ageRangeMinController = TextEditingController();
  final _ageRangeMaxController = TextEditingController();
  final _foundedYearController = TextEditingController();
  final _websiteController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String? _status;
  bool _isVerified = false;
  final List<String> _languagesOffered = [];
  final List<String> _facilities = [];
  final TextEditingController _languageController = TextEditingController();
  final TextEditingController _facilityController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _shortDescriptionController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _curriculumController.dispose();
    _schoolTypeController.dispose();
    _totalStudentsController.dispose();
    _ageRangeMinController.dispose();
    _ageRangeMaxController.dispose();
    _foundedYearController.dispose();
    _websiteController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _languageController.dispose();
    _facilityController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('School name is required'),
            backgroundColor: AppColors.error500,
          ),
        );
        return;
      }

      // Parse numeric fields
      double? latitude;
      double? longitude;
      int? totalStudents;
      int? ageRangeMin;
      int? ageRangeMax;
      int? foundedYear;

      if (_latitudeController.text.trim().isNotEmpty) {
        latitude = double.tryParse(_latitudeController.text.trim());
      }
      if (_longitudeController.text.trim().isNotEmpty) {
        longitude = double.tryParse(_longitudeController.text.trim());
      }
      if (_totalStudentsController.text.trim().isNotEmpty) {
        totalStudents = int.tryParse(_totalStudentsController.text.trim());
      }
      if (_ageRangeMinController.text.trim().isNotEmpty) {
        ageRangeMin = int.tryParse(_ageRangeMinController.text.trim());
      }
      if (_ageRangeMaxController.text.trim().isNotEmpty) {
        ageRangeMax = int.tryParse(_ageRangeMaxController.text.trim());
      }
      if (_foundedYearController.text.trim().isNotEmpty) {
        foundedYear = int.tryParse(_foundedYearController.text.trim());
      }

      context.read<SchoolBloc>().add(
            CreateSchoolEvent(
              name: _nameController.text.trim(),
              description: _descriptionController.text.trim().isNotEmpty
                  ? _descriptionController.text.trim()
                  : null,
              shortDescription:
                  _shortDescriptionController.text.trim().isNotEmpty
                      ? _shortDescriptionController.text.trim()
                      : null,
              city: _cityController.text.trim().isNotEmpty
                  ? _cityController.text.trim()
                  : null,
              country: _countryController.text.trim().isNotEmpty
                  ? _countryController.text.trim()
                  : null,
              state: _stateController.text.trim().isNotEmpty
                  ? _stateController.text.trim()
                  : null,
              address: _addressController.text.trim().isNotEmpty
                  ? _addressController.text.trim()
                  : null,
              postalCode: _postalCodeController.text.trim().isNotEmpty
                  ? _postalCodeController.text.trim()
                  : null,
              latitude: latitude,
              longitude: longitude,
              curriculum: _curriculumController.text.trim().isNotEmpty
                  ? _curriculumController.text.trim()
                  : null,
              schoolType: _schoolTypeController.text.trim().isNotEmpty
                  ? _schoolTypeController.text.trim()
                  : null,
              totalStudents: totalStudents,
              ageRangeMin: ageRangeMin,
              ageRangeMax: ageRangeMax,
              foundedYear: foundedYear,
              website: _websiteController.text.trim().isNotEmpty
                  ? _websiteController.text.trim()
                  : null,
              phone: _phoneController.text.trim().isNotEmpty
                  ? _phoneController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              languagesOffered:
                  _languagesOffered.isNotEmpty ? _languagesOffered : null,
              facilities: _facilities.isNotEmpty ? _facilities : null,
              isVerified: _isVerified,
              status: _status,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Create School'),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('School created successfully'),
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
          final isLoading = state is SchoolCreating;

          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Basic Information
                  Text(
                    'Basic Information',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'School Name *',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.school_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Short Description',
                    controller: _shortDescriptionController,
                    maxLines: 2,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Full Description',
                    controller: _descriptionController,
                    maxLines: 5,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Location
                  Text(
                    'Location',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'City',
                    controller: _cityController,
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Country',
                    controller: _countryController,
                    prefixIcon: const Icon(Icons.public_outlined),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'State/Province',
                    controller: _stateController,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Address',
                    controller: _addressController,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Postal Code',
                    controller: _postalCodeController,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Latitude',
                          controller: _latitudeController,
                          keyboardType: TextInputType.number,
                          enabled: !isLoading,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: AppTextField(
                          label: 'Longitude',
                          controller: _longitudeController,
                          keyboardType: TextInputType.number,
                          enabled: !isLoading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // School Details
                  Text(
                    'School Details',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Curriculum',
                    controller: _curriculumController,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'School Type',
                    controller: _schoolTypeController,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Total Students',
                    controller: _totalStudentsController,
                    keyboardType: TextInputType.number,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Age Range Min',
                          controller: _ageRangeMinController,
                          keyboardType: TextInputType.number,
                          enabled: !isLoading,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: AppTextField(
                          label: 'Age Range Max',
                          controller: _ageRangeMaxController,
                          keyboardType: TextInputType.number,
                          enabled: !isLoading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Founded Year',
                    controller: _foundedYearController,
                    keyboardType: TextInputType.number,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Contact Information
                  Text(
                    'Contact Information',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Website',
                    controller: _websiteController,
                    prefixIcon: const Icon(Icons.language_outlined),
                    keyboardType: TextInputType.url,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Email',
                    controller: _emailController,
                    prefixIcon: const Icon(Icons.email_outlined),
                    keyboardType: TextInputType.emailAddress,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Phone',
                    controller: _phoneController,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    keyboardType: TextInputType.phone,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Admin Options
                  Text(
                    'Admin Options',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(
                          value: 'inactive', child: Text('Inactive')),
                      DropdownMenuItem(
                          value: 'pending', child: Text('Pending')),
                    ],
                    onChanged: isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _status = value;
                            });
                          },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  CheckboxListTile(
                    title: const Text('Verified'),
                    value: _isVerified,
                    onChanged: isLoading
                        ? null
                        : (value) {
                            setState(() {
                              _isVerified = value ?? false;
                            });
                          },
                  ),
                  const SizedBox(height: AppSpacing.spacing8),

                  // Submit Button
                  AppButton(
                    label: 'Create School',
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
