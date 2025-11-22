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
import '../../../../../core/utils/context_helper.dart';
import '../bloc/review_bloc.dart';
import '../../domain/entities/review.dart';

class ReplyToReviewScreen extends StatefulWidget {
  final String reviewId;
  final Review? review;

  const ReplyToReviewScreen({
    super.key,
    required this.reviewId,
    this.review,
  });

  @override
  State<ReplyToReviewScreen> createState() => _ReplyToReviewScreenState();
}

class _ReplyToReviewScreenState extends State<ReplyToReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _replyController = TextEditingController();
  int _characterCount = 0;
  static const int _maxCharacters = 2000;
  static const int _minCharacters = 10;

  @override
  void initState() {
    super.initState();
    _replyController.addListener(() {
      setState(() {
        _characterCount = _replyController.text.length;
      });
    });

    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load review detail if not provided
    if (widget.review == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ContextHelper.safeWithBloc<ReviewBloc>(
            context,
            (bloc) => bloc.add(LoadReviewDetailEvent(widget.reviewId)),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      if (_replyController.text.trim().length < _minCharacters) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Reply must be at least $_minCharacters characters long'),
            backgroundColor: AppColors.error500,
          ),
        );
        return;
      }

      context.read<ReviewBloc>().add(
            ReplyToReviewEvent(
              reviewId: widget.reviewId,
              replyText: _replyController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = widget.review;

    return Scaffold(
      appBar: const AppAppBar(title: 'Reply to Review'),
      body: BlocConsumer<ReviewBloc, ReviewState>(
        listener: (context, state) {
          if (state is ReviewReplied) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Reply submitted successfully. It will be reviewed before being published.'),
                backgroundColor: AppColors.success500,
              ),
            );
            context.pop();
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
          // Show review details if available
          final displayReview =
              review ?? (state is ReviewDetailLoaded ? state.review : null);

          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Review Preview Section
                  if (displayReview != null) ...[
                    Text(
                      'Review',
                      style: AppTypography.titleL(),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Container(
                      padding: AppSpacing.allDirectional(AppSpacing.space_16),
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border: Border.all(color: AppColors.neutral200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  displayReview.title,
                                  style: AppTypography.titleL(),
                                ),
                              ),
                              Row(
                                children: List.generate(5, (index) {
                                  return Icon(
                                    index < displayReview.overallRating
                                        ? Icons.star
                                        : Icons.star_border,
                                    size: 16,
                                    color: AppColors.warning500,
                                  );
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            displayReview.content,
                            style: AppTypography.bodyM(),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            'By ${displayReview.reviewerTypeFormatted}',
                            style: AppTypography.caption(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing6),
                  ],

                  // Reply Section
                  Text(
                    'Your Reply',
                    style: AppTypography.titleL(),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Reply',
                    controller: _replyController,
                    maxLines: 8,
                    prefixIcon: const Icon(Icons.reply_outlined),
                    errorText: _characterCount < _minCharacters &&
                            _characterCount > 0
                        ? 'Reply must be at least $_minCharacters characters'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_characterCount < _minCharacters ? _minCharacters - _characterCount : 0} more characters required',
                        style: AppTypography.caption(
                          color: _characterCount < _minCharacters
                              ? AppColors.error500
                              : AppColors.neutral500,
                        ),
                      ),
                      Text(
                        '$_characterCount / $_maxCharacters',
                        style: AppTypography.caption(
                          color: _characterCount > _maxCharacters
                              ? AppColors.error500
                              : AppColors.neutral500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing6),

                  // Info Box
                  Container(
                    padding: AppSpacing.allDirectional(AppSpacing.space_16),
                    decoration: BoxDecoration(
                      color: AppColors.primary100,
                      borderRadius: AppRadius.all(AppRadius.radius_8),
                      border: Border.all(color: AppColors.primary500),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 20,
                          color: AppColors.primary600,
                        ),
                        const SizedBox(width: AppSpacing.spacing2),
                        Expanded(
                          child: Text(
                            'Your reply will be reviewed by our moderation team before being published. You cannot edit your reply after submission.',
                            style: AppTypography.caption(
                              color: AppColors.primary700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing8),

                  // Submit Button
                  AppButton(
                    label: 'Submit Reply',
                    variant: ButtonVariant.primary,
                    isLoading: state is ReviewReplying,
                    onPressed: state is ReviewReplying
                        ? null
                        : (_characterCount >= _minCharacters &&
                                _characterCount <= _maxCharacters)
                            ? _handleSubmit
                            : null,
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
