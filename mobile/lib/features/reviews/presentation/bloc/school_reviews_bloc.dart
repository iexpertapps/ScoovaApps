import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/review.dart';
import '../../domain/usecases/get_reviews_usecase.dart';

// Events
abstract class SchoolReviewsEvent extends Equatable {
  const SchoolReviewsEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadSchoolReviewsEvent extends SchoolReviewsEvent {
  final String schoolId;
  final int page;
  final int pageSize;
  final bool refresh;
  
  const LoadSchoolReviewsEvent({
    required this.schoolId,
    this.page = 1,
    this.pageSize = 20,
    this.refresh = false,
  });
  
  @override
  List<Object?> get props => [schoolId, page, pageSize, refresh];
}

class LoadMoreReviewsEvent extends SchoolReviewsEvent {
  final String schoolId;
  final int nextPage;
  final int pageSize;
  
  const LoadMoreReviewsEvent({
    required this.schoolId,
    required this.nextPage,
    this.pageSize = 20,
  });
  
  @override
  List<Object?> get props => [schoolId, nextPage, pageSize];
}

// States
abstract class SchoolReviewsState extends Equatable {
  const SchoolReviewsState();
  
  @override
  List<Object?> get props => [];
}

class SchoolReviewsInitial extends SchoolReviewsState {}

class SchoolReviewsLoading extends SchoolReviewsState {}

class SchoolReviewsLoaded extends SchoolReviewsState {
  final List<Review> reviews;
  final bool hasMore;
  final int currentPage;
  final String schoolId;
  
  const SchoolReviewsLoaded({
    required this.reviews,
    this.hasMore = true,
    this.currentPage = 1,
    required this.schoolId,
  });
  
  @override
  List<Object?> get props => [reviews, hasMore, currentPage, schoolId];
}

class SchoolReviewsLoadingMore extends SchoolReviewsState {
  final List<Review> reviews;
  final int currentPage;
  final String schoolId;
  
  const SchoolReviewsLoadingMore({
    required this.reviews,
    required this.currentPage,
    required this.schoolId,
  });
  
  @override
  List<Object?> get props => [reviews, currentPage, schoolId];
}

class SchoolReviewsError extends SchoolReviewsState {
  final String message;
  
  const SchoolReviewsError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class SchoolReviewsBloc extends Bloc<SchoolReviewsEvent, SchoolReviewsState> {
  final GetReviewsUseCase getReviewsUseCase;
  
  SchoolReviewsBloc({
    required this.getReviewsUseCase,
  }) : super(SchoolReviewsInitial()) {
    on<LoadSchoolReviewsEvent>(_onLoadSchoolReviews);
    on<LoadMoreReviewsEvent>(_onLoadMoreReviews);
  }
  
  Future<void> _onLoadSchoolReviews(
    LoadSchoolReviewsEvent event,
    Emitter<SchoolReviewsState> emit,
  ) async {
    if (event.refresh && state is SchoolReviewsLoaded) {
      // Keep existing data while refreshing
      final currentState = state as SchoolReviewsLoaded;
      emit(SchoolReviewsLoadingMore(
        reviews: currentState.reviews,
        currentPage: currentState.currentPage,
        schoolId: currentState.schoolId,
      ));
    } else {
      emit(SchoolReviewsLoading());
    }
    
    final result = await getReviewsUseCase.execute(
      schoolId: event.schoolId,
      page: event.page,
      pageSize: event.pageSize,
      status: 'approved', // Only show approved reviews
    );
    
    result.foldNamed(
      onSuccess: (reviews) {
        emit(SchoolReviewsLoaded(
          reviews: reviews,
          hasMore: reviews.length >= event.pageSize,
          currentPage: event.page,
          schoolId: event.schoolId,
        ));
      },
      onFailure: (failure) => emit(SchoolReviewsError(failure.message)),
    );
  }
  
  Future<void> _onLoadMoreReviews(
    LoadMoreReviewsEvent event,
    Emitter<SchoolReviewsState> emit,
  ) async {
    if (state is SchoolReviewsLoaded) {
      final currentState = state as SchoolReviewsLoaded;
      emit(SchoolReviewsLoadingMore(
        reviews: currentState.reviews,
        currentPage: currentState.currentPage,
        schoolId: currentState.schoolId,
      ));
      
      final result = await getReviewsUseCase.execute(
        schoolId: event.schoolId,
        page: event.nextPage,
        pageSize: event.pageSize,
        status: 'approved', // Only show approved reviews
      );
      
      result.foldNamed(
        onSuccess: (newReviews) {
          final allReviews = <Review>[...currentState.reviews, ...newReviews];
          emit(SchoolReviewsLoaded(
            reviews: allReviews,
            hasMore: newReviews.length >= event.pageSize,
            currentPage: event.nextPage,
            schoolId: event.schoolId,
          ));
        },
        onFailure: (failure) {
          // Revert to previous state on error
          emit(SchoolReviewsLoaded(
            reviews: currentState.reviews,
            hasMore: currentState.hasMore,
            currentPage: currentState.currentPage,
            schoolId: currentState.schoolId,
          ));
          emit(SchoolReviewsError(failure.message));
        },
      );
    }
  }
}

