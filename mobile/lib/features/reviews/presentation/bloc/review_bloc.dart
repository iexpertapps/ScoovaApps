import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/review.dart';
import '../../domain/entities/review_reply.dart';
import '../../domain/usecases/submit_anonymous_review_usecase.dart';
import '../../domain/usecases/get_reviews_usecase.dart';
import '../../domain/usecases/unlock_review_usecase.dart';
import '../../domain/usecases/reply_to_review_usecase.dart';
import '../../../admin/domain/usecases/moderate_review_usecase.dart';
import '../../domain/repositories/review_repository.dart';

// Events
abstract class ReviewEvent extends Equatable {
  const ReviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadReviewDetailEvent extends ReviewEvent {
  final String reviewId;

  const LoadReviewDetailEvent(this.reviewId);

  @override
  List<Object?> get props => [reviewId];
}

class LoadReviewsEvent extends ReviewEvent {
  final String? schoolId;
  final String? personId;
  final int page;
  final int pageSize;
  final String? status;
  final bool refresh;

  const LoadReviewsEvent({
    this.schoolId,
    this.personId,
    this.page = 1,
    this.pageSize = 20,
    this.status,
    this.refresh = false,
  });

  @override
  List<Object?> get props =>
      [schoolId, personId, page, pageSize, status, refresh];
}

class LoadMoreReviewsEvent extends ReviewEvent {
  const LoadMoreReviewsEvent();
}

class RetryLoadReviewsEvent extends ReviewEvent {
  const RetryLoadReviewsEvent();
}

class UnlockReviewEvent extends ReviewEvent {
  final String reviewId;

  const UnlockReviewEvent(this.reviewId);

  @override
  List<Object?> get props => [reviewId];
}

class ReplyToReviewEvent extends ReviewEvent {
  final String reviewId;
  final String replyText;

  const ReplyToReviewEvent({
    required this.reviewId,
    required this.replyText,
  });

  @override
  List<Object?> get props => [reviewId, replyText];
}

class ModerateReviewEvent extends ReviewEvent {
  final String reviewId;
  final String action; // 'approve' or 'reject'
  final String? moderationNotes;
  final String? rejectionReason;

  const ModerateReviewEvent({
    required this.reviewId,
    required this.action,
    this.moderationNotes,
    this.rejectionReason,
  });

  @override
  List<Object?> get props =>
      [reviewId, action, moderationNotes, rejectionReason];
}

class SubmitReviewEvent extends ReviewEvent {
  final String? schoolId;
  final String? personId;
  final String? schoolName;
  final String title;
  final String content;
  final int overallRating;
  final String reviewerType;
  final String reviewForm;
  final int? academicsRating;
  final int? facilitiesRating;
  final int? staffRating;
  final int? valueRating;
  final String? pros;
  final String? cons;
  final bool? wouldRecommend;
  final String? attendanceYears;
  final String? deviceId;

  const SubmitReviewEvent({
    this.schoolId,
    this.personId,
    this.schoolName,
    required this.title,
    required this.content,
    required this.overallRating,
    required this.reviewerType,
    required this.reviewForm,
    this.academicsRating,
    this.facilitiesRating,
    this.staffRating,
    this.valueRating,
    this.pros,
    this.cons,
    this.wouldRecommend,
    this.attendanceYears,
    this.deviceId,
  });

  @override
  List<Object?> get props => [
        schoolId,
        personId,
        schoolName,
        title,
        content,
        overallRating,
        reviewerType,
        reviewForm,
        academicsRating,
        facilitiesRating,
        staffRating,
        valueRating,
        pros,
        cons,
        wouldRecommend,
        attendanceYears,
        deviceId,
      ];
}

// States
abstract class ReviewState extends Equatable {
  const ReviewState();

  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewSubmitting extends ReviewState {}

class ReviewDetailLoaded extends ReviewState {
  final Review review;

  const ReviewDetailLoaded(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewsLoaded extends ReviewState {
  final List<Review> reviews;
  final bool hasMore;
  final int currentPage;
  final int totalCount;

  const ReviewsLoaded({
    required this.reviews,
    this.hasMore = false,
    this.currentPage = 1,
    this.totalCount = 0,
  });

  @override
  List<Object?> get props => [reviews, hasMore, currentPage, totalCount];

  ReviewsLoaded copyWith({
    List<Review>? reviews,
    bool? hasMore,
    int? currentPage,
    int? totalCount,
  }) {
    return ReviewsLoaded(
      reviews: reviews ?? this.reviews,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class ReviewSubmitted extends ReviewState {
  final Review review;

  const ReviewSubmitted(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewError extends ReviewState {
  final String message;
  final bool canRetry;

  const ReviewError(this.message, {this.canRetry = false});

  @override
  List<Object?> get props => [message, canRetry];
}

class ReviewUnlocking extends ReviewState {}

class ReviewUnlocked extends ReviewState {
  final Review review;

  const ReviewUnlocked(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewReplying extends ReviewState {}

class ReviewReplied extends ReviewState {
  final ReviewReply reply;

  const ReviewReplied(this.reply);

  @override
  List<Object?> get props => [reply];
}

class ReviewModerating extends ReviewState {}

class ReviewModerated extends ReviewState {
  final String reviewId;
  final String action;

  const ReviewModerated({
    required this.reviewId,
    required this.action,
  });

  @override
  List<Object?> get props => [reviewId, action];
}

// BLoC
class ReviewBloc extends Bloc<ReviewEvent, ReviewState> {
  final SubmitAnonymousReviewUseCase submitReviewUseCase;
  final GetReviewsUseCase getReviewsUseCase;
  final UnlockReviewUseCase unlockReviewUseCase;
  final ReplyToReviewUseCase replyToReviewUseCase;
  final ModerateReviewUseCase moderateReviewUseCase;
  final ReviewRepository reviewRepository;

  // Pagination state
  int _currentPage = 1;
  bool _hasMore = false;
  List<Review> _cachedReviews = [];
  String? _lastSchoolId;
  String? _lastPersonId;
  String? _lastStatus;

  ReviewBloc({
    required this.submitReviewUseCase,
    required this.getReviewsUseCase,
    required this.unlockReviewUseCase,
    required this.replyToReviewUseCase,
    required this.moderateReviewUseCase,
    required this.reviewRepository,
  }) : super(ReviewInitial()) {
    on<LoadReviewDetailEvent>(_onLoadReviewDetail);
    on<LoadReviewsEvent>(_onLoadReviews);
    on<LoadMoreReviewsEvent>(_onLoadMoreReviews);
    on<RetryLoadReviewsEvent>(_onRetryLoadReviews);
    on<SubmitReviewEvent>(_onSubmitReview);
    on<UnlockReviewEvent>(_onUnlockReview);
    on<ReplyToReviewEvent>(_onReplyToReview);
    on<ModerateReviewEvent>(_onModerateReview);
  }

  Future<void> _onLoadReviewDetail(
    LoadReviewDetailEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewLoading());

    final result = await reviewRepository.getReviewById(event.reviewId);

    result.foldNamed(
      onSuccess: (review) => emit(ReviewDetailLoaded(review)),
      onFailure: (failure) =>
          emit(ReviewError(failure.message, canRetry: true)),
    );
  }

  Future<void> _onLoadReviews(
    LoadReviewsEvent event,
    Emitter<ReviewState> emit,
  ) async {
    // If refresh, reset pagination
    if (event.refresh) {
      _currentPage = 1;
      _cachedReviews = [];
    }

    emit(ReviewLoading());

    final result = await getReviewsUseCase.execute(
      schoolId: event.schoolId,
      personId: event.personId,
      page: event.page,
      pageSize: event.pageSize,
      status: event.status,
    );

    result.foldNamed(
      onSuccess: (reviews) {
        // Update pagination state
        _currentPage = event.page;
        _lastSchoolId = event.schoolId;
        _lastPersonId = event.personId;
        _lastStatus = event.status;

        // Determine if there are more pages (assuming 20 items per page)
        _hasMore = reviews.length >= event.pageSize;

        // Update cached reviews
        if (event.page == 1 || event.refresh) {
          _cachedReviews = reviews;
        } else {
          _cachedReviews.addAll(reviews);
        }

        emit(ReviewsLoaded(
          reviews: _cachedReviews,
          hasMore: _hasMore,
          currentPage: _currentPage,
          totalCount: _cachedReviews.length,
        ));
      },
      onFailure: (failure) => emit(ReviewError(
        failure.message,
        canRetry: true,
      )),
    );
  }

  Future<void> _onLoadMoreReviews(
    LoadMoreReviewsEvent event,
    Emitter<ReviewState> emit,
  ) async {
    // Only load more if we have more pages
    if (!_hasMore) return;

    // Don't emit loading if we already have reviews
    if (_cachedReviews.isNotEmpty) {
      // Keep current state but show loading indicator in UI
    }

    final nextPage = _currentPage + 1;

    final result = await getReviewsUseCase.execute(
      schoolId: _lastSchoolId,
      personId: _lastPersonId,
      page: nextPage,
      pageSize: 20,
      status: _lastStatus,
    );

    result.foldNamed(
      onSuccess: (reviews) {
        _currentPage = nextPage;
        _hasMore = reviews.length >= 20;
        _cachedReviews.addAll(reviews);

        emit(ReviewsLoaded(
          reviews: _cachedReviews,
          hasMore: _hasMore,
          currentPage: _currentPage,
          totalCount: _cachedReviews.length,
        ));
      },
      onFailure: (failure) => emit(ReviewError(
        failure.message,
        canRetry: true,
      )),
    );
  }

  Future<void> _onRetryLoadReviews(
    RetryLoadReviewsEvent event,
    Emitter<ReviewState> emit,
  ) async {
    // Retry with last known parameters
    if (_lastSchoolId != null || _lastPersonId != null) {
      add(LoadReviewsEvent(
        schoolId: _lastSchoolId,
        personId: _lastPersonId,
        page: _currentPage,
        status: _lastStatus,
        refresh: false,
      ));
    }
  }

  Future<void> _onSubmitReview(
    SubmitReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewSubmitting());

    // Retry logic: up to 3 attempts
    int attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      final result = await submitReviewUseCase.execute(
        schoolId: event.schoolId,
        personId: event.personId,
        schoolName: event.schoolName,
        title: event.title,
        content: event.content,
        overallRating: event.overallRating,
        reviewerType: event.reviewerType,
        reviewForm: event.reviewForm,
        academicsRating: event.academicsRating,
        facilitiesRating: event.facilitiesRating,
        staffRating: event.staffRating,
        valueRating: event.valueRating,
        pros: event.pros,
        cons: event.cons,
        wouldRecommend: event.wouldRecommend,
        attendanceYears: event.attendanceYears,
        deviceId: event.deviceId,
      );

      result.foldNamed(
        onSuccess: (review) {
          emit(ReviewSubmitted(review));
          return; // Success, exit retry loop
        },
        onFailure: (failure) async {
          attempts++;
          if (attempts >= maxAttempts) {
            emit(ReviewError(failure.message, canRetry: false));
          } else {
            // Wait before retry (exponential backoff)
            await Future.delayed(Duration(seconds: attempts));
            // Continue loop to retry
          }
        },
      );
    }
  }

  Future<void> _onUnlockReview(
    UnlockReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewUnlocking());

    final result = await unlockReviewUseCase.execute(reviewId: event.reviewId);

    result.foldNamed(
      onSuccess: (review) => emit(ReviewUnlocked(review)),
      onFailure: (failure) =>
          emit(ReviewError(failure.message, canRetry: true)),
    );
  }

  Future<void> _onReplyToReview(
    ReplyToReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewReplying());

    final result = await replyToReviewUseCase.execute(
      reviewId: event.reviewId,
      replyText: event.replyText,
    );

    result.foldNamed(
      onSuccess: (reply) => emit(ReviewReplied(reply)),
      onFailure: (failure) =>
          emit(ReviewError(failure.message, canRetry: true)),
    );
  }

  Future<void> _onModerateReview(
    ModerateReviewEvent event,
    Emitter<ReviewState> emit,
  ) async {
    emit(ReviewModerating());

    final result = await moderateReviewUseCase.execute(
      reviewId: event.reviewId,
      action: event.action,
      moderationNotes: event.moderationNotes,
      rejectionReason: event.rejectionReason,
    );

    result.foldNamed(
      onSuccess: (_) => emit(ReviewModerated(
        reviewId: event.reviewId,
        action: event.action,
      )),
      onFailure: (failure) =>
          emit(ReviewError(failure.message, canRetry: true)),
    );
  }
}
