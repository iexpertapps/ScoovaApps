import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../models/search_filters.dart';
import 'search_results_screen.dart';

class FilterOptionsScreen extends StatefulWidget {
  final SearchTab tab;
  final String? query;
  final SearchFilters? initialFilters;

  const FilterOptionsScreen({
    super.key,
    required this.tab,
    this.query,
    this.initialFilters,
  });

  @override
  State<FilterOptionsScreen> createState() => _FilterOptionsScreenState();
}

class _FilterOptionsScreenState extends State<FilterOptionsScreen> {
  late SearchFilters _filters;
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _curriculumController = TextEditingController();
  final TextEditingController _schoolTypeController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();

  String? _selectedOrdering;
  bool? _isVerified;
  String? _selectedSchoolId;

  // Ordering options
  final List<Map<String, String>> _orderingOptions = [
    {'value': 'name', 'label': 'Name (A-Z)'},
    {'value': '-name', 'label': 'Name (Z-A)'},
    {'value': 'created_at', 'label': 'Newest First'},
    {'value': '-created_at', 'label': 'Oldest First'},
    {'value': 'total_students', 'label': 'Most Students'},
    {'value': '-total_students', 'label': 'Least Students'},
  ];

  @override
  void initState() {
    super.initState();
    _filters = widget.initialFilters ?? const SearchFilters();
    _countryController.text = _filters.country ?? '';
    _cityController.text = _filters.city ?? '';
    _curriculumController.text = _filters.curriculum ?? '';
    _schoolTypeController.text = _filters.schoolType ?? '';
    _positionController.text = _filters.position ?? '';
    _selectedOrdering = _filters.ordering;
    _isVerified = _filters.isVerified;
    _selectedSchoolId = _filters.schoolId;
  }

  @override
  void dispose() {
    _countryController.dispose();
    _cityController.dispose();
    _curriculumController.dispose();
    _schoolTypeController.dispose();
    _positionController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final updatedFilters = SearchFilters(
      country: _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      curriculum: _curriculumController.text.trim().isEmpty
          ? null
          : _curriculumController.text.trim(),
      schoolType: _schoolTypeController.text.trim().isEmpty
          ? null
          : _schoolTypeController.text.trim(),
      isVerified: _isVerified,
      ordering: _selectedOrdering,
      position: _positionController.text.trim().isEmpty
          ? null
          : _positionController.text.trim(),
      schoolId: _selectedSchoolId,
    );

    // Navigate back to search results with filters
    context.go(
      '/search',
      extra: {
        'query': widget.query,
        'tab': widget.tab,
        'filters': updatedFilters,
      },
    );
  }

  void _clearFilters() {
    setState(() {
      _countryController.clear();
      _cityController.clear();
      _curriculumController.clear();
      _schoolTypeController.clear();
      _positionController.clear();
      _selectedOrdering = null;
      _isVerified = null;
      _selectedSchoolId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Filter Options'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.tab == SearchTab.schools) ...[
                    _buildSchoolFilters(),
                  ] else ...[
                    _buildPeopleFilters(),
                  ],
                ],
              ),
            ),
          ),
          // Action Buttons
          Container(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            decoration: const BoxDecoration(
              color: AppColors.neutral0,
              border: Border(
                top: BorderSide(color: AppColors.neutral200, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Clear All',
                    variant: ButtonVariant.secondary,
                    onPressed: _clearFilters,
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing4),
                Expanded(
                  child: AppButton(
                    label: 'Apply Filters',
                    variant: ButtonVariant.primary,
                    onPressed: _applyFilters,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Location'),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'Country',
          controller: _countryController,
          hint: 'e.g., Singapore, UK, USA',
        ),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'City',
          controller: _cityController,
          hint: 'e.g., London, New York',
        ),
        const SizedBox(height: AppSpacing.spacing6),
        const SectionHeader(title: 'School Type'),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'Curriculum',
          controller: _curriculumController,
          hint: 'e.g., IB, British, American',
        ),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'School Type',
          controller: _schoolTypeController,
          hint: 'e.g., International, Local',
        ),
        const SizedBox(height: AppSpacing.spacing6),
        const SectionHeader(title: 'Verification'),
        const SizedBox(height: AppSpacing.spacing4),
        Row(
          children: [
            Expanded(
              child: _buildCheckboxOption(
                'Verified Only',
                _isVerified == true,
                (value) => setState(() {
                  _isVerified = value ? true : null;
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.spacing6),
        const SectionHeader(title: 'Sort By'),
        const SizedBox(height: AppSpacing.spacing4),
        ..._orderingOptions.map((option) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
            child: _buildRadioOption(
              option['label']!,
              _selectedOrdering == option['value'],
              () => setState(() {
                _selectedOrdering = option['value'];
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPeopleFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Position'),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'Position',
          controller: _positionController,
          hint: 'e.g., Principal, Admissions Director',
        ),
        const SizedBox(height: AppSpacing.spacing6),
        const SectionHeader(title: 'School'),
        const SizedBox(height: AppSpacing.spacing4),
        AppTextField(
          label: 'School ID',
          controller: TextEditingController(text: _selectedSchoolId ?? ''),
          hint: 'Filter by school ID',
          onChanged: (value) {
            setState(() {
              _selectedSchoolId = value.trim().isEmpty ? null : value.trim();
            });
          },
        ),
      ],
    );
  }

  Widget _buildCheckboxOption(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: (newValue) => onChanged(newValue ?? false),
            activeColor: AppColors.primary600,
          ),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyM(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Radio<String>(
              value: label,
              groupValue: selected ? label : null,
              onChanged: (_) => onTap(),
              activeColor: AppColors.primary600,
            ),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyM(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
