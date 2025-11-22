import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/radius.dart';
import '../../../../../theme/motion.dart';
import '../../../../../features/reviews/presentation/bloc/review_bloc.dart';
import '../../../../core/validation/review_validator.dart';
import '../../../schools/presentation/bloc/school_bloc.dart';
import '../../../people/presentation/bloc/people_bloc.dart';
import '../../../schools/domain/entities/school.dart';
import '../../../schools/domain/entities/school_extensions.dart';
import '../../../people/domain/entities/person.dart';
import '../../../../../components/cards/school_card.dart';
import '../../../../../components/cards/people_card.dart';

enum ReviewWizardStep {
  reviewerType,
  reviewType,
  selection, // School/Person selection (if needed)
  reviewForm,
}

class ReviewSubmissionScreen extends StatefulWidget {
  final String? schoolId;
  final String? personId;
  final bool isPersonReview;

  const ReviewSubmissionScreen({
    super.key,
    this.schoolId,
    this.personId,
    this.isPersonReview = false,
  });

  @override
  State<ReviewSubmissionScreen> createState() => _ReviewSubmissionScreenState();
}

class _ReviewSubmissionScreenState extends State<ReviewSubmissionScreen> {
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _prosController = TextEditingController();
  final _consController = TextEditingController();
  final _searchController = TextEditingController();

  ReviewWizardStep _currentStep = ReviewWizardStep.reviewerType;
  int _rating = 0;
  String _reviewerType = 'parent';
  String _reviewForm = 'short';
  String? _selectedSchoolId;
  String? _selectedPersonId;
  String? _selectedSchoolName;
  String? _selectedPersonName;
  int? _academicsRating;
  int? _facilitiesRating;
  int? _staffRating;
  int? _valueRating;
  bool? _wouldRecommend;
  String? _attendanceYears;
  List<School> _searchResults = [];
  List<Person> _personSearchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // If schoolId or personId is provided, skip selection step
    _selectedSchoolId = widget.schoolId;
    _selectedPersonId = widget.personId;

    // Determine initial step
    if (_selectedSchoolId == null && _selectedPersonId == null) {
      _currentStep = ReviewWizardStep.reviewerType;
    } else {
      // Skip selection step if already provided
      _currentStep = ReviewWizardStep.reviewerType;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _prosController.dispose();
    _consController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  int get _totalSteps {
    // If school/person is already selected, skip selection step
    if (_selectedSchoolId != null || _selectedPersonId != null) {
      return 3; // reviewerType, reviewType, reviewForm
    }
    return 4; // reviewerType, reviewType, selection, reviewForm
  }

  int get _currentStepIndex {
    switch (_currentStep) {
      case ReviewWizardStep.reviewerType:
        return 0;
      case ReviewWizardStep.reviewType:
        return 1;
      case ReviewWizardStep.selection:
        return _selectedSchoolId != null || _selectedPersonId != null ? 1 : 2;
      case ReviewWizardStep.reviewForm:
        return _selectedSchoolId != null || _selectedPersonId != null ? 2 : 3;
    }
  }

  void _nextStep() {
    if (_currentStep == ReviewWizardStep.reviewerType) {
      setState(() {
        _currentStep = ReviewWizardStep.reviewType;
      });
      _pageController.nextPage(
        duration: AppMotion.motionDefault, // 250ms
        curve: AppMotion.motionDefaultCurve,
      );
    } else if (_currentStep == ReviewWizardStep.reviewType) {
      // Check if we need selection step
      if (_selectedSchoolId == null && _selectedPersonId == null) {
        setState(() {
          _currentStep = ReviewWizardStep.selection;
        });
        _pageController.nextPage(
          duration: AppMotion.motionDefault, // 250ms
          curve: AppMotion.motionDefaultCurve,
        );
      } else {
        setState(() {
          _currentStep = ReviewWizardStep.reviewForm;
        });
        _pageController.nextPage(
          duration: AppMotion.motionDefault, // 250ms
          curve: AppMotion.motionDefaultCurve,
        );
      }
    } else if (_currentStep == ReviewWizardStep.selection) {
      setState(() {
        _currentStep = ReviewWizardStep.reviewForm;
      });
      _pageController.nextPage(
        duration: AppMotion.motionDefault, // 250ms
        curve: AppMotion.motionDefaultCurve,
      );
    }
  }

  void _previousStep() {
    if (_currentStep == ReviewWizardStep.reviewForm) {
      if (_selectedSchoolId == null && _selectedPersonId == null) {
        setState(() {
          _currentStep = ReviewWizardStep.selection;
        });
      } else {
        setState(() {
          _currentStep = ReviewWizardStep.reviewType;
        });
      }
      _pageController.previousPage(
        duration: AppMotion.motionDefault, // 250ms
        curve: AppMotion.motionDefaultCurve,
      );
    } else if (_currentStep == ReviewWizardStep.selection) {
      setState(() {
        _currentStep = ReviewWizardStep.reviewType;
      });
      _pageController.previousPage(
        duration: AppMotion.motionDefault, // 250ms
        curve: AppMotion.motionDefaultCurve,
      );
    } else if (_currentStep == ReviewWizardStep.reviewType) {
      setState(() {
        _currentStep = ReviewWizardStep.reviewerType;
      });
      _pageController.previousPage(
        duration: AppMotion.motionDefault, // 250ms
        curve: AppMotion.motionDefaultCurve,
      );
    }
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.length < 2) return;

    setState(() {
      _isSearching = true;
    });

    if (widget.isPersonReview) {
      context.read<PeopleBloc>().add(
            SearchPeopleEvent(
              query: query,
              page: 1,
              pageSize: 20,
            ),
          );
    } else {
      context.read<SchoolBloc>().add(
            SearchSchoolsEvent(
              query: query,
              page: 1,
              pageSize: 20,
              refresh: true,
            ),
          );
    }
  }

  void _selectSchool(School school) {
    setState(() {
      _selectedSchoolId = school.id;
      _selectedSchoolName = school.name;
      _selectedPersonId = null;
      _selectedPersonName = null;
    });
    _nextStep();
  }

  void _selectPerson(Person person) {
    setState(() {
      _selectedPersonId = person.id;
      _selectedPersonName = person.name;
      _selectedSchoolId = null;
      _selectedSchoolName = null;
    });
    _nextStep();
  }

  void _submitReview() {
    if (_formKey.currentState!.validate() && _rating > 0) {
      final reviewForm = widget.isPersonReview ? 'short' : _reviewForm;

      final reviewData = {
        'school': _selectedSchoolId,
        'person': _selectedPersonId,
        'schoolName': _selectedSchoolName,
        'title': _titleController.text,
        'content': _contentController.text,
        'overall_rating': _rating,
        'reviewer_type': _reviewerType,
        'review_form': reviewForm,
        if (_prosController.text.isNotEmpty) 'pros': _prosController.text,
        if (_consController.text.isNotEmpty) 'cons': _consController.text,
        if (_wouldRecommend != null) 'would_recommend': _wouldRecommend,
        if (_academicsRating != null) 'academics_rating': _academicsRating,
        if (_facilitiesRating != null) 'facilities_rating': _facilitiesRating,
        if (_staffRating != null) 'staff_rating': _staffRating,
        if (_valueRating != null) 'value_rating': _valueRating,
        if (_attendanceYears != null) 'attendance_years': _attendanceYears,
      };

      final validationErrors = ReviewValidator.validateReviewData(
        reviewData: reviewData,
        isPersonReview: widget.isPersonReview,
      );

      if (validationErrors != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(validationErrors.values.first),
            backgroundColor: AppColors.error500,
          ),
        );
        return;
      }

      context.read<ReviewBloc>().add(
            SubmitReviewEvent(
              schoolId: _selectedSchoolId,
              personId: _selectedPersonId,
              schoolName: _selectedSchoolName,
              title: reviewData['title'] as String,
              content: reviewData['content'] as String,
              overallRating: reviewData['overall_rating'] as int,
              reviewerType: reviewData['reviewer_type'] as String,
              reviewForm: reviewData['review_form'] as String,
              academicsRating: _academicsRating,
              facilitiesRating: _facilitiesRating,
              staffRating: _staffRating,
              valueRating: _valueRating,
              pros:
                  _prosController.text.isNotEmpty ? _prosController.text : null,
              cons:
                  _consController.text.isNotEmpty ? _consController.text : null,
              wouldRecommend: _wouldRecommend,
              attendanceYears: _attendanceYears,
              deviceId: null,
            ),
          );
    } else if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: AppColors.error500,
        ),
      );
    }
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: AppSpacing.symmetricDirectional(horizontal: AppSpacing.space_16),
      child: Column(
        children: [
          Row(
            children: List.generate(_totalSteps, (index) {
              final isActive = index <= _currentStepIndex;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < _totalSteps - 1 ? AppSpacing.spacing2 : 0,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isActive ? AppColors.primary500 : AppColors.neutral200,
                    borderRadius: AppRadius.all(AppRadius.radius_4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            'Step ${_currentStepIndex + 1} of $_totalSteps',
            style: AppTypography.caption(color: AppColors.neutral500),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildReviewerTypeStep(),
        _buildReviewTypeStep(),
        if (_selectedSchoolId == null && _selectedPersonId == null)
          _buildSelectionStep(),
        _buildReviewFormStep(),
      ],
    );
  }

  Widget _buildReviewerTypeStep() {
    return SingleChildScrollView(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'I am a',
            style: AppTypography.titleL(),
          ),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            'Please select your relationship to this ${widget.isPersonReview ? 'person' : 'school'}',
            style: AppTypography.bodyM(color: AppColors.neutral500),
          ),
          const SizedBox(height: AppSpacing.spacing6),
          _buildReviewerTypeOption('parent', 'Parent', Icons.family_restroom),
          const SizedBox(height: AppSpacing.spacing4),
          _buildReviewerTypeOption('alumni', 'Alumni', Icons.school),
          const SizedBox(height: AppSpacing.spacing4),
          _buildReviewerTypeOption('educator', 'Educator', Icons.person),
        ],
      ),
    );
  }

  Widget _buildReviewerTypeOption(String value, String label, IconData icon) {
    final isSelected = _reviewerType == value;
    return Semantics(
      label: 'Select reviewer type: $value',
      button: true,
      selected: _reviewerType == value,
      child: InkWell(
        onTap: () {
          setState(() {
            _reviewerType = value;
          });
        },
        child: Container(
          padding: AppSpacing.allDirectional(AppSpacing.space_16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary50 : AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
            border: Border.all(
              color: isSelected ? AppColors.primary500 : AppColors.neutral200,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary500 : AppColors.neutral500,
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Text(
                label,
                style: AppTypography.bodyM(
                  fontWeight: isSelected
                      ? AppTypography.semiBold
                      : AppTypography.regular,
                  color:
                      isSelected ? AppColors.primary500 : AppColors.neutral800,
                ),
              ),
              const Spacer(),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary500,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewTypeStep() {
    if (widget.isPersonReview) {
      // Skip this step for people reviews, go directly to form
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _nextStep();
      });
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Review Type',
            style: AppTypography.titleL(),
          ),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            'Choose the type of review you want to submit',
            style: AppTypography.bodyM(color: AppColors.neutral500),
          ),
          const SizedBox(height: AppSpacing.spacing6),
          _buildReviewTypeOption(
              'short', 'Short Form', 'Quick review with essential information'),
          const SizedBox(height: AppSpacing.spacing4),
          _buildReviewTypeOption('long', 'Long Form',
              'Detailed review with comprehensive feedback'),
        ],
      ),
    );
  }

  Widget _buildReviewTypeOption(
      String value, String label, String description) {
    final isSelected = _reviewForm == value;
    return InkWell(
      onTap: () {
        setState(() {
          _reviewForm = value;
        });
      },
      child: Container(
        padding: AppSpacing.allDirectional(AppSpacing.space_16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.neutral0,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
          border: Border.all(
            color: isSelected ? AppColors.primary500 : AppColors.neutral200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodyM(
                fontWeight:
                    isSelected ? AppTypography.semiBold : AppTypography.regular,
                color: isSelected ? AppColors.primary500 : AppColors.neutral800,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing2),
            Text(
              description,
              style: AppTypography.caption(color: AppColors.neutral500),
            ),
            if (isSelected)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.spacing2),
                child: Icon(
                  Icons.check_circle,
                  color: AppColors.primary500,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionStep() {
    return BlocListener<SchoolBloc, SchoolState>(
      listener: (context, state) {
        if (state is SchoolsListLoaded) {
          setState(() {
            _searchResults = state.schools;
            _isSearching = false;
          });
        } else if (state is SchoolError) {
          setState(() {
            _isSearching = false;
          });
        }
      },
      child: BlocListener<PeopleBloc, PeopleState>(
        listener: (context, state) {
          if (state is PeopleListLoaded) {
            setState(() {
              _personSearchResults = state.people;
              _isSearching = false;
            });
          } else if (state is PeopleError) {
            setState(() {
              _isSearching = false;
            });
          }
        },
        child: SingleChildScrollView(
          padding: AppSpacing.allDirectional(AppSpacing.space_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isPersonReview ? 'Select Person' : 'Select School',
                style: AppTypography.titleL(),
              ),
              const SizedBox(height: AppSpacing.spacing2),
              Text(
                'Search and select the ${widget.isPersonReview ? 'person' : 'school'} you want to review',
                style: AppTypography.bodyM(color: AppColors.neutral500),
              ),
              const SizedBox(height: AppSpacing.spacing6),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.all(AppRadius.radius_8),
                  ),
                ),
                onChanged: (value) {
                  if (value.length >= 2) {
                    _performSearch();
                  }
                },
                onSubmitted: (_) => _performSearch(),
              ),
              const SizedBox(height: AppSpacing.spacing4),
              if (_isSearching)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.spacing8),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_searchController.text.length >= 2)
                ..._buildSearchResults(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSearchResults() {
    if (widget.isPersonReview) {
      if (_personSearchResults.isEmpty) {
        return [
          Center(
            child: Padding(
              padding: AppSpacing.allDirectional(AppSpacing.space_32),
              child: Text(
                'No people found',
                style: AppTypography.bodyM(color: AppColors.neutral500),
              ),
            ),
          ),
        ];
      }
      return _personSearchResults.map((person) {
        return Padding(
          padding: AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
          child: PeopleCard(
            name: person.name,
            role: person.title,
            imageUrl: person.imageUrl,
            schoolName: person.schoolName,
            onTap: () => _selectPerson(person),
          ),
        );
      }).toList();
    } else {
      if (_searchResults.isEmpty) {
        return [
          Center(
            child: Padding(
              padding: AppSpacing.allDirectional(AppSpacing.space_32),
              child: Text(
                'No schools found',
                style: AppTypography.bodyM(color: AppColors.neutral500),
              ),
            ),
          ),
        ];
      }
      return _searchResults.map((school) {
        return Padding(
          padding: AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
          child: SchoolCard(
            school: school.toModel(),
            onTap: () => _selectSchool(school),
          ),
        );
      }).toList();
    }
  }

  Widget _buildReviewFormStep() {
    final isLongForm = _reviewForm == 'long' && !widget.isPersonReview;

    return SingleChildScrollView(
      padding: AppSpacing.allDirectional(AppSpacing.space_16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selected school/person info
            if (_selectedSchoolName != null || _selectedPersonName != null)
              Container(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: AppRadius.all(AppRadius.radius_8),
                  border: Border.all(color: AppColors.primary100),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.primary500),
                    const SizedBox(width: AppSpacing.spacing4),
                    Expanded(
                      child: Text(
                        'Reviewing: ${_selectedSchoolName ?? _selectedPersonName}',
                        style: AppTypography.bodyM(
                          fontWeight: AppTypography.semiBold,
                          color: AppColors.primary700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.spacing6),

            // Overall Rating
            Text(
              'Overall Rating *',
              style: AppTypography.bodyM(fontWeight: AppTypography.semiBold),
            ),
            const SizedBox(height: AppSpacing.spacing2),
            Row(
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: AppColors.warning500,
                    size: 40,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                );
              }),
            ),
            if (_rating == 0)
              Padding(
                padding: AppSpacing.onlyDirectional(top: AppSpacing.space_8),
                child: Text(
                  'Please select a rating',
                  style: AppTypography.caption(color: AppColors.error500),
                ),
              ),
            const SizedBox(height: AppSpacing.spacing6),

            // Title
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Review Title *',
                border: OutlineInputBorder(
                  borderRadius: AppRadius.all(AppRadius.radius_8),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),

            // Content
            TextFormField(
              controller: _contentController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Review Content *',
                border: OutlineInputBorder(
                  borderRadius: AppRadius.all(AppRadius.radius_8),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Content is required';
                }
                if (value.trim().length < 50) {
                  return 'Content must be at least 50 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.spacing6),

            // Long form fields (only for school reviews)
            if (isLongForm) ...[
              Text(
                'Detailed Ratings',
                style: AppTypography.titleL(),
              ),
              const SizedBox(height: AppSpacing.spacing4),
              _buildRatingField('Academics', _academicsRating, (value) {
                setState(() {
                  _academicsRating = value;
                });
              }),
              const SizedBox(height: AppSpacing.spacing4),
              _buildRatingField('Facilities', _facilitiesRating, (value) {
                setState(() {
                  _facilitiesRating = value;
                });
              }),
              const SizedBox(height: AppSpacing.spacing4),
              _buildRatingField('Staff', _staffRating, (value) {
                setState(() {
                  _staffRating = value;
                });
              }),
              const SizedBox(height: AppSpacing.spacing4),
              _buildRatingField('Value', _valueRating, (value) {
                setState(() {
                  _valueRating = value;
                });
              }),
              const SizedBox(height: AppSpacing.spacing6),

              // Pros
              AppTextField(
                label: 'Pros',
                controller: _prosController,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.spacing4),

              // Cons
              AppTextField(
                label: 'Cons',
                controller: _consController,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.spacing4),

              // Would Recommend
              Row(
                children: [
                  Checkbox(
                    value: _wouldRecommend ?? false,
                    onChanged: (value) {
                      setState(() {
                        _wouldRecommend = value;
                      });
                    },
                  ),
                  Text(
                    'Would you recommend this school?',
                    style: AppTypography.bodyM(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacing4),

              // Attendance Years (for alumni)
              if (_reviewerType == 'alumni')
                AppTextField(
                  label: 'Years Attended',
                  controller: TextEditingController(text: _attendanceYears),
                  onChanged: (value) {
                    _attendanceYears = value;
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRatingField(String label, int? value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyM(),
        ),
        const SizedBox(height: AppSpacing.spacing2),
        Row(
          children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(
                index < (value ?? 0) ? Icons.star : Icons.star_border,
                color: AppColors.warning500,
              ),
              onPressed: () => onChanged(index + 1),
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Submit Review',
        actions: [
          if (_currentStep != ReviewWizardStep.reviewerType)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => context.pop(),
            ),
        ],
      ),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Review submitted successfully. It will be published after moderation (typically within 2 days).'),
                backgroundColor: AppColors.success500,
              ),
            );

            if (state.review.unlockEligible) {
              Future.delayed(AppMotion.motionSpring, () { // 400ms
                if (context.mounted) {
                  context.push(
                    '/reviews/unlock',
                    extra: {
                      'schoolId': _selectedSchoolId,
                      'personId': _selectedPersonId,
                    },
                  );
                }
              });
            } else {
              context.pop();
            }
          } else if (state is ReviewError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ReviewSubmitting;

          return Column(
            children: [
              _buildProgressIndicator(),
              const SizedBox(height: AppSpacing.spacing4),
              Expanded(
                child: _buildStepContent(),
              ),
              Container(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                decoration: const BoxDecoration(
                  color: AppColors.neutral0,
                  border: Border(
                    top: BorderSide(color: AppColors.neutral200),
                  ),
                ),
                child: Row(
                  children: [
                    if (_currentStep != ReviewWizardStep.reviewerType)
                      Expanded(
                        child: AppButton(
                          label: 'Back',
                          variant: ButtonVariant.secondary,
                          onPressed: isLoading ? null : _previousStep,
                        ),
                      ),
                    if (_currentStep != ReviewWizardStep.reviewerType)
                      const SizedBox(width: AppSpacing.spacing4),
                    Expanded(
                      flex:
                          _currentStep == ReviewWizardStep.reviewerType ? 1 : 1,
                      child: AppButton(
                        label: _currentStep == ReviewWizardStep.reviewForm
                            ? 'Submit Review'
                            : 'Next',
                        variant: ButtonVariant.primary,
                        isLoading: isLoading,
                        onPressed: isLoading
                            ? null
                            : _currentStep == ReviewWizardStep.reviewForm
                                ? _submitReview
                                : _nextStep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
