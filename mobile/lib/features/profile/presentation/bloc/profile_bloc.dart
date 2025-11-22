import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/get_notification_preferences_usecase.dart';
import '../../domain/usecases/update_notification_preferences_usecase.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadProfileEvent extends ProfileEvent {}

class UpdateProfileEvent extends ProfileEvent {
  final Map<String, dynamic> data;
  
  const UpdateProfileEvent(this.data);
  
  @override
  List<Object?> get props => [data];
}

class ChangePasswordEvent extends ProfileEvent {
  final String oldPassword;
  final String newPassword;
  final String newPassword2;
  
  const ChangePasswordEvent({
    required this.oldPassword,
    required this.newPassword,
    required this.newPassword2,
  });
  
  @override
  List<Object?> get props => [oldPassword, newPassword, newPassword2];
}

class LoadNotificationPreferencesEvent extends ProfileEvent {}

class UpdateNotificationPreferencesEvent extends ProfileEvent {
  final NotificationPreferences preferences;
  
  const UpdateNotificationPreferencesEvent(this.preferences);
  
  @override
  List<Object?> get props => [preferences];
}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();
  
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final UserProfile profile;
  
  const ProfileLoaded(this.profile);
  
  @override
  List<Object?> get props => [profile];
}

class ProfileUpdated extends ProfileState {
  final UserProfile profile;
  
  const ProfileUpdated(this.profile);
  
  @override
  List<Object?> get props => [profile];
}

class PasswordChanged extends ProfileState {}

class NotificationPreferencesLoaded extends ProfileState {
  final NotificationPreferences preferences;
  
  const NotificationPreferencesLoaded(this.preferences);
  
  @override
  List<Object?> get props => [preferences];
}

class NotificationPreferencesUpdated extends ProfileState {
  final NotificationPreferences preferences;
  
  const NotificationPreferencesUpdated(this.preferences);
  
  @override
  List<Object?> get props => [preferences];
}

class ProfileError extends ProfileState {
  final String message;
  
  const ProfileError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase getProfileUseCase;
  final UpdateProfileUseCase updateProfileUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final GetNotificationPreferencesUseCase getNotificationPreferencesUseCase;
  final UpdateNotificationPreferencesUseCase updateNotificationPreferencesUseCase;
  
  ProfileBloc({
    required this.getProfileUseCase,
    required this.updateProfileUseCase,
    required this.changePasswordUseCase,
    required this.getNotificationPreferencesUseCase,
    required this.updateNotificationPreferencesUseCase,
  }) : super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ChangePasswordEvent>(_onChangePassword);
    on<LoadNotificationPreferencesEvent>(_onLoadNotificationPreferences);
    on<UpdateNotificationPreferencesEvent>(_onUpdateNotificationPreferences);
  }
  
  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    
    final result = await getProfileUseCase.execute();
    
    result.foldNamed(
      onSuccess: (profile) => emit(ProfileLoaded(profile)),
      onFailure: (failure) => emit(ProfileError(failure.message)),
    );
  }
  
  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    
    final result = await updateProfileUseCase.execute(event.data);
    
    result.foldNamed(
      onSuccess: (profile) => emit(ProfileUpdated(profile)),
      onFailure: (failure) => emit(ProfileError(failure.message)),
    );
  }
  
  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    
    final result = await changePasswordUseCase.execute(
      oldPassword: event.oldPassword,
      newPassword: event.newPassword,
      newPassword2: event.newPassword2,
    );
    
    result.foldNamed(
      onSuccess: (_) => emit(PasswordChanged()),
      onFailure: (failure) => emit(ProfileError(failure.message)),
    );
  }
  
  Future<void> _onLoadNotificationPreferences(
    LoadNotificationPreferencesEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    
    final result = await getNotificationPreferencesUseCase.execute();
    
    result.foldNamed(
      onSuccess: (preferences) => emit(NotificationPreferencesLoaded(preferences)),
      onFailure: (failure) => emit(ProfileError(failure.message)),
    );
  }
  
  Future<void> _onUpdateNotificationPreferences(
    UpdateNotificationPreferencesEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    
    final result = await updateNotificationPreferencesUseCase.execute(event.preferences);
    
    result.foldNamed(
      onSuccess: (preferences) => emit(NotificationPreferencesUpdated(preferences)),
      onFailure: (failure) => emit(ProfileError(failure.message)),
    );
  }
}

