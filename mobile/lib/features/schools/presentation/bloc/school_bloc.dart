import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/school.dart';
import '../../domain/usecases/get_school_detail_usecase.dart';
import '../../domain/usecases/get_nearby_schools_usecase.dart';
import '../../domain/usecases/search_schools_usecase.dart';
import '../../domain/usecases/claim_school_usecase.dart';
import '../../domain/usecases/toggle_follow_school_usecase.dart';
import '../../domain/usecases/check_follow_status_usecase.dart';
import '../../domain/usecases/update_school_profile_usecase.dart';
import '../../domain/usecases/upload_school_image_usecase.dart';
import '../../domain/usecases/get_school_gallery_usecase.dart';
import '../../domain/usecases/remove_school_image_usecase.dart';
import '../../domain/usecases/get_followed_schools_usecase.dart';
import '../../../admin/domain/usecases/create_school_usecase.dart';
import '../../domain/entities/school_image.dart';

// Events
abstract class SchoolEvent extends Equatable {
  const SchoolEvent();

  @override
  List<Object?> get props => [];
}

class LoadSchoolProfileEvent extends SchoolEvent {
  final String schoolId;

  const LoadSchoolProfileEvent(this.schoolId);

  @override
  List<Object?> get props => [schoolId];
}

class LoadNearbySchoolsEvent extends SchoolEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final int limit;
  final String? country;
  final String? city;

  const LoadNearbySchoolsEvent({
    required this.latitude,
    required this.longitude,
    this.radiusKm = 50,
    this.limit = 20,
    this.country,
    this.city,
  });

  @override
  List<Object?> get props =>
      [latitude, longitude, radiusKm, limit, country, city];
}

class SearchSchoolsEvent extends SchoolEvent {
  final String query;
  final int page;
  final int pageSize;
  final bool refresh;

  const SearchSchoolsEvent({
    required this.query,
    this.page = 1,
    this.pageSize = 20,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [query, page, pageSize, refresh];
}

class LoadMoreSchoolsEvent extends SchoolEvent {
  const LoadMoreSchoolsEvent();
}

class RetryLoadSchoolsEvent extends SchoolEvent {
  const RetryLoadSchoolsEvent();
}

class ClaimSchoolEvent extends SchoolEvent {
  final String schoolId;
  final String email;
  final Map<String, dynamic>? additionalData;

  const ClaimSchoolEvent({
    required this.schoolId,
    required this.email,
    this.additionalData,
  });

  @override
  List<Object?> get props => [schoolId, email, additionalData];
}

class ToggleFollowSchoolEvent extends SchoolEvent {
  final String schoolId;
  final bool follow;

  const ToggleFollowSchoolEvent({
    required this.schoolId,
    required this.follow,
  });

  @override
  List<Object?> get props => [schoolId, follow];
}

class CheckFollowStatusEvent extends SchoolEvent {
  final String schoolId;

  const CheckFollowStatusEvent(this.schoolId);

  @override
  List<Object?> get props => [schoolId];
}

class UpdateSchoolProfileEvent extends SchoolEvent {
  final String schoolId;
  final String? name;
  final String? description;
  final String? city;
  final String? country;
  final String? website;
  final String? email;
  final String? phone;
  final List<String>? programs;
  final List<String>? facilities;
  final double? latitude;
  final double? longitude;

  const UpdateSchoolProfileEvent({
    required this.schoolId,
    this.name,
    this.description,
    this.city,
    this.country,
    this.website,
    this.email,
    this.phone,
    this.programs,
    this.facilities,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        schoolId,
        name,
        description,
        city,
        country,
        website,
        email,
        phone,
        programs,
        facilities,
        latitude,
        longitude,
      ];
}

class UploadSchoolImageEvent extends SchoolEvent {
  final String schoolId;
  final File imageFile;
  final String? caption;
  final int? order;

  const UploadSchoolImageEvent({
    required this.schoolId,
    required this.imageFile,
    this.caption,
    this.order,
  });

  @override
  List<Object?> get props => [schoolId, imageFile, caption, order];
}

class LoadSchoolGalleryEvent extends SchoolEvent {
  final String schoolId;

  const LoadSchoolGalleryEvent(this.schoolId);

  @override
  List<Object?> get props => [schoolId];
}

class RemoveSchoolImageEvent extends SchoolEvent {
  final String schoolId;
  final String imageId;

  const RemoveSchoolImageEvent({
    required this.schoolId,
    required this.imageId,
  });

  @override
  List<Object?> get props => [schoolId, imageId];
}

class LoadFollowedSchoolsEvent extends SchoolEvent {
  final int page;
  final int pageSize;

  const LoadFollowedSchoolsEvent({
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [page, pageSize];
}

class CreateSchoolEvent extends SchoolEvent {
  final String name;
  final String? description;
  final String? shortDescription;
  final String? city;
  final String? country;
  final String? state;
  final String? address;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final String? curriculum;
  final String? schoolType;
  final int? totalStudents;
  final int? ageRangeMin;
  final int? ageRangeMax;
  final int? foundedYear;
  final String? website;
  final String? phone;
  final String? email;
  final List<String>? languagesOffered;
  final List<String>? facilities;
  final bool? isVerified;
  final String? status;

  const CreateSchoolEvent({
    required this.name,
    this.description,
    this.shortDescription,
    this.city,
    this.country,
    this.state,
    this.address,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.curriculum,
    this.schoolType,
    this.totalStudents,
    this.ageRangeMin,
    this.ageRangeMax,
    this.foundedYear,
    this.website,
    this.phone,
    this.email,
    this.languagesOffered,
    this.facilities,
    this.isVerified,
    this.status,
  });

  @override
  List<Object?> get props => [
        name,
        description,
        shortDescription,
        city,
        country,
        state,
        address,
        postalCode,
        latitude,
        longitude,
        curriculum,
        schoolType,
        totalStudents,
        ageRangeMin,
        ageRangeMax,
        foundedYear,
        website,
        phone,
        email,
        languagesOffered,
        facilities,
        isVerified,
        status,
      ];
}

// States
abstract class SchoolState extends Equatable {
  const SchoolState();

  @override
  List<Object?> get props => [];
}

class SchoolInitial extends SchoolState {}

class SchoolLoading extends SchoolState {}

class SchoolLoaded extends SchoolState {
  final School school;

  const SchoolLoaded(this.school);

  @override
  List<Object?> get props => [school];
}

class SchoolsListLoaded extends SchoolState {
  final List<School> schools;
  final bool hasMore;
  final int currentPage;
  final int totalCount;
  final String? searchQuery;

  const SchoolsListLoaded({
    required this.schools,
    this.hasMore = false,
    this.currentPage = 1,
    this.totalCount = 0,
    this.searchQuery,
  });

  @override
  List<Object?> get props =>
      [schools, hasMore, currentPage, totalCount, searchQuery];

  SchoolsListLoaded copyWith({
    List<School>? schools,
    bool? hasMore,
    int? currentPage,
    int? totalCount,
    String? searchQuery,
  }) {
    return SchoolsListLoaded(
      schools: schools ?? this.schools,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class SchoolClaimed extends SchoolState {
  final Map<String, dynamic> result;

  const SchoolClaimed(this.result);

  @override
  List<Object?> get props => [result];
}

class SchoolError extends SchoolState {
  final String message;
  final bool canRetry;

  const SchoolError(this.message, {this.canRetry = false});

  @override
  List<Object?> get props => [message, canRetry];
}

class SchoolFollowToggled extends SchoolState {
  final String schoolId;
  final bool isFollowing;

  const SchoolFollowToggled({
    required this.schoolId,
    required this.isFollowing,
  });

  @override
  List<Object?> get props => [schoolId, isFollowing];
}

class FollowStatusChecked extends SchoolState {
  final String schoolId;
  final bool isFollowing;

  const FollowStatusChecked({
    required this.schoolId,
    required this.isFollowing,
  });

  @override
  List<Object?> get props => [schoolId, isFollowing];
}

class SchoolUpdating extends SchoolState {}

class SchoolProfileUpdated extends SchoolState {
  final School school;

  const SchoolProfileUpdated(this.school);

  @override
  List<Object?> get props => [school];
}

class SchoolImageUploading extends SchoolState {}

class SchoolImageUploaded extends SchoolState {
  final String imageUrl;

  const SchoolImageUploaded(this.imageUrl);

  @override
  List<Object?> get props => [imageUrl];
}

class SchoolGalleryLoaded extends SchoolState {
  final List<SchoolImage> images;

  const SchoolGalleryLoaded(this.images);

  @override
  List<Object?> get props => [images];
}

class SchoolImageRemoved extends SchoolState {
  final String imageId;

  const SchoolImageRemoved(this.imageId);

  @override
  List<Object?> get props => [imageId];
}

class SchoolCreating extends SchoolState {}

class SchoolCreated extends SchoolState {
  final School school;

  const SchoolCreated(this.school);

  @override
  List<Object?> get props => [school];
}

// BLoC
class SchoolBloc extends Bloc<SchoolEvent, SchoolState> {
  final GetSchoolDetailUseCase getSchoolDetailUseCase;
  final GetNearbySchoolsUseCase getNearbySchoolsUseCase;
  final SearchSchoolsUseCase searchSchoolsUseCase;
  final ClaimSchoolUseCase claimSchoolUseCase;
  final ToggleFollowSchoolUseCase toggleFollowSchoolUseCase;
  final CheckFollowStatusUseCase checkFollowStatusUseCase;
  final UpdateSchoolProfileUseCase updateSchoolProfileUseCase;
  final UploadSchoolImageUseCase uploadSchoolImageUseCase;
  final GetSchoolGalleryUseCase getSchoolGalleryUseCase;
  final RemoveSchoolImageUseCase removeSchoolImageUseCase;
  final GetFollowedSchoolsUseCase getFollowedSchoolsUseCase;
  final CreateSchoolUseCase createSchoolUseCase;

  // Pagination state for search
  int _currentSearchPage = 1;
  bool _hasMoreSearchResults = false;
  List<School> _cachedSearchResults = [];
  String? _lastSearchQuery;
  School? _cachedSchoolDetail;

  SchoolBloc({
    required this.getSchoolDetailUseCase,
    required this.getNearbySchoolsUseCase,
    required this.searchSchoolsUseCase,
    required this.claimSchoolUseCase,
    required this.toggleFollowSchoolUseCase,
    required this.checkFollowStatusUseCase,
    required this.updateSchoolProfileUseCase,
    required this.uploadSchoolImageUseCase,
    required this.getSchoolGalleryUseCase,
    required this.removeSchoolImageUseCase,
    required this.getFollowedSchoolsUseCase,
    required this.createSchoolUseCase,
  }) : super(SchoolInitial()) {
    on<LoadSchoolProfileEvent>(_onLoadSchoolProfile);
    on<LoadNearbySchoolsEvent>(_onLoadNearbySchools);
    on<SearchSchoolsEvent>(_onSearchSchools);
    on<LoadMoreSchoolsEvent>(_onLoadMoreSchools);
    on<RetryLoadSchoolsEvent>(_onRetryLoadSchools);
    on<ClaimSchoolEvent>(_onClaimSchool);
    on<ToggleFollowSchoolEvent>(_onToggleFollowSchool);
    on<CheckFollowStatusEvent>(_onCheckFollowStatus);
    on<UpdateSchoolProfileEvent>(_onUpdateSchoolProfile);
    on<UploadSchoolImageEvent>(_onUploadSchoolImage);
    on<LoadSchoolGalleryEvent>(_onLoadSchoolGallery);
    on<RemoveSchoolImageEvent>(_onRemoveSchoolImage);
    on<LoadFollowedSchoolsEvent>(_onLoadFollowedSchools);
    on<CreateSchoolEvent>(_onCreateSchool);
  }

  Future<void> _onLoadSchoolProfile(
    LoadSchoolProfileEvent event,
    Emitter<SchoolState> emit,
  ) async {
    // Return cached school if available and same ID
    if (_cachedSchoolDetail != null &&
        _cachedSchoolDetail!.id == event.schoolId) {
      emit(SchoolLoaded(_cachedSchoolDetail!));
      // Still fetch in background to refresh
    } else {
      emit(SchoolLoading());
    }

    // Retry logic: up to 3 attempts
    int attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      final result = await getSchoolDetailUseCase.execute(event.schoolId);

      result.foldNamed(
        onSuccess: (school) {
          _cachedSchoolDetail = school;
          emit(SchoolLoaded(school));
          return; // Success, exit retry loop
        },
        onFailure: (failure) async {
          attempts++;
          if (attempts >= maxAttempts) {
            emit(SchoolError(failure.message, canRetry: true));
          } else {
            // Wait before retry (exponential backoff)
            await Future.delayed(Duration(seconds: attempts));
            // Continue loop to retry
          }
        },
      );
    }
  }

  Future<void> _onLoadNearbySchools(
    LoadNearbySchoolsEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolLoading());

    final result = await getNearbySchoolsUseCase.execute(
      latitude: event.latitude,
      longitude: event.longitude,
      radiusKm: event.radiusKm,
      limit: event.limit,
      country: event.country,
      city: event.city,
    );

    result.foldNamed(
      onSuccess: (schools) => emit(SchoolsListLoaded(
        schools: schools,
        hasMore: false,
      )),
      onFailure: (failure) =>
          emit(SchoolError(failure.message, canRetry: true)),
    );
  }

  Future<void> _onSearchSchools(
    SearchSchoolsEvent event,
    Emitter<SchoolState> emit,
  ) async {
    // If refresh or new query, reset pagination
    if (event.refresh || event.query != _lastSearchQuery) {
      _currentSearchPage = 1;
      _cachedSearchResults = [];
      _lastSearchQuery = event.query;
    }

    emit(SchoolLoading());

    final result = await searchSchoolsUseCase.execute(
      event.query,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (schools) {
        _currentSearchPage = event.page;
        _hasMoreSearchResults = schools.length >= event.pageSize;

        // Update cached results
        if (event.page == 1 || event.refresh) {
          _cachedSearchResults = schools;
        } else {
          _cachedSearchResults.addAll(schools);
        }

        emit(SchoolsListLoaded(
          schools: _cachedSearchResults,
          hasMore: _hasMoreSearchResults,
          currentPage: _currentSearchPage,
          totalCount: _cachedSearchResults.length,
          searchQuery: event.query,
        ));
      },
      onFailure: (failure) => emit(SchoolError(
        failure.message,
        canRetry: true,
      )),
    );
  }

  Future<void> _onLoadMoreSchools(
    LoadMoreSchoolsEvent event,
    Emitter<SchoolState> emit,
  ) async {
    // Only load more if we have more pages and a search query
    if (!_hasMoreSearchResults || _lastSearchQuery == null) return;

    final nextPage = _currentSearchPage + 1;

    final result = await searchSchoolsUseCase.execute(
      _lastSearchQuery!,
      page: nextPage,
      pageSize: 20,
    );

    result.foldNamed(
      onSuccess: (schools) {
        _currentSearchPage = nextPage;
        _hasMoreSearchResults = schools.length >= 20;
        _cachedSearchResults.addAll(schools);

        if (state is SchoolsListLoaded) {
          final currentState = state as SchoolsListLoaded;
          emit(currentState.copyWith(
            schools: _cachedSearchResults,
            hasMore: _hasMoreSearchResults,
            currentPage: _currentSearchPage,
            totalCount: _cachedSearchResults.length,
          ));
        }
      },
      onFailure: (failure) => emit(SchoolError(
        failure.message,
        canRetry: true,
      )),
    );
  }

  Future<void> _onRetryLoadSchools(
    RetryLoadSchoolsEvent event,
    Emitter<SchoolState> emit,
  ) async {
    // Retry with last known search query
    if (_lastSearchQuery != null) {
      add(SearchSchoolsEvent(
        query: _lastSearchQuery!,
        page: _currentSearchPage,
        refresh: false,
      ));
    }
  }

  Future<void> _onClaimSchool(
    ClaimSchoolEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolLoading());

    final result = await claimSchoolUseCase.execute(
      schoolId: event.schoolId,
      email: event.email,
      additionalData: event.additionalData,
    );

    result.foldNamed(
      onSuccess: (data) => emit(SchoolClaimed(data)),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onToggleFollowSchool(
    ToggleFollowSchoolEvent event,
    Emitter<SchoolState> emit,
  ) async {
    final result = await toggleFollowSchoolUseCase.execute(
      schoolId: event.schoolId,
      follow: event.follow,
    );

    result.foldNamed(
      onSuccess: (_) => emit(SchoolFollowToggled(
        schoolId: event.schoolId,
        isFollowing: event.follow,
      )),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onCheckFollowStatus(
    CheckFollowStatusEvent event,
    Emitter<SchoolState> emit,
  ) async {
    final result = await checkFollowStatusUseCase.execute(
      schoolId: event.schoolId,
    );

    result.foldNamed(
      onSuccess: (isFollowing) => emit(FollowStatusChecked(
        schoolId: event.schoolId,
        isFollowing: isFollowing,
      )),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onUpdateSchoolProfile(
    UpdateSchoolProfileEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolUpdating());

    final result = await updateSchoolProfileUseCase.execute(
      schoolId: event.schoolId,
      name: event.name,
      description: event.description,
      city: event.city,
      country: event.country,
      website: event.website,
      email: event.email,
      phone: event.phone,
      programs: event.programs,
      facilities: event.facilities,
      latitude: event.latitude,
      longitude: event.longitude,
    );

    result.foldNamed(
      onSuccess: (school) => emit(SchoolProfileUpdated(school)),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onUploadSchoolImage(
    UploadSchoolImageEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolImageUploading());

    final result = await uploadSchoolImageUseCase.execute(
      schoolId: event.schoolId,
      imageFile: event.imageFile,
      caption: event.caption,
      order: event.order,
    );

    result.foldNamed(
      onSuccess: (imageUrl) => emit(SchoolImageUploaded(imageUrl)),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onLoadSchoolGallery(
    LoadSchoolGalleryEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolLoading());

    final result = await getSchoolGalleryUseCase.execute(event.schoolId);

    result.foldNamed(
      onSuccess: (images) => emit(SchoolGalleryLoaded(images)),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onRemoveSchoolImage(
    RemoveSchoolImageEvent event,
    Emitter<SchoolState> emit,
  ) async {
    final result = await removeSchoolImageUseCase.execute(
      schoolId: event.schoolId,
      imageId: event.imageId,
    );

    result.foldNamed(
      onSuccess: (_) {
        emit(SchoolImageRemoved(event.imageId));
        // Reload gallery after removal
        add(LoadSchoolGalleryEvent(event.schoolId));
      },
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onLoadFollowedSchools(
    LoadFollowedSchoolsEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolLoading());

    final result = await getFollowedSchoolsUseCase.execute(
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (schools) => emit(SchoolsListLoaded(
        schools: schools,
        hasMore: schools.length == event.pageSize,
        currentPage: event.page,
        totalCount: schools.length,
      )),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }

  Future<void> _onCreateSchool(
    CreateSchoolEvent event,
    Emitter<SchoolState> emit,
  ) async {
    emit(SchoolCreating());

    final result = await createSchoolUseCase.execute(
      name: event.name,
      description: event.description,
      shortDescription: event.shortDescription,
      city: event.city,
      country: event.country,
      state: event.state,
      address: event.address,
      postalCode: event.postalCode,
      latitude: event.latitude,
      longitude: event.longitude,
      curriculum: event.curriculum,
      schoolType: event.schoolType,
      totalStudents: event.totalStudents,
      ageRangeMin: event.ageRangeMin,
      ageRangeMax: event.ageRangeMax,
      foundedYear: event.foundedYear,
      website: event.website,
      phone: event.phone,
      email: event.email,
      languagesOffered: event.languagesOffered,
      facilities: event.facilities,
      isVerified: event.isVerified,
      status: event.status,
    );

    result.foldNamed(
      onSuccess: (school) => emit(SchoolCreated(school)),
      onFailure: (failure) => emit(SchoolError(failure.message)),
    );
  }
}
