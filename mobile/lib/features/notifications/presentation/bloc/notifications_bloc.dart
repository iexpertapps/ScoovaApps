import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/notification.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/repositories/notification_repository.dart';

// Events
abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  
  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationsEvent {
  final int page;
  final int pageSize;
  final bool? unreadOnly;
  
  const LoadNotificationsEvent({
    this.page = 1,
    this.pageSize = 20,
    this.unreadOnly,
  });
  
  @override
  List<Object?> get props => [page, pageSize, unreadOnly];
}

class MarkAsReadEvent extends NotificationsEvent {
  final String notificationId;
  
  const MarkAsReadEvent(this.notificationId);
  
  @override
  List<Object?> get props => [notificationId];
}

class MarkAllAsReadEvent extends NotificationsEvent {}

class GetUnreadCountEvent extends NotificationsEvent {}

// States
abstract class NotificationsState extends Equatable {
  const NotificationsState();
  
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<Notification> notifications;
  
  const NotificationsLoaded(this.notifications);
  
  @override
  List<Object?> get props => [notifications];
}

class UnreadCountLoaded extends NotificationsState {
  final int count;
  
  const UnreadCountLoaded(this.count);
  
  @override
  List<Object?> get props => [count];
}

class NotificationMarkedAsRead extends NotificationsState {}

class AllNotificationsMarkedAsRead extends NotificationsState {}

class NotificationsError extends NotificationsState {
  final String message;
  
  const NotificationsError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final GetNotificationsUseCase getNotificationsUseCase;
  final NotificationRepository repository;
  
  NotificationsBloc({
    required this.getNotificationsUseCase,
    required this.repository,
  }) : super(NotificationsInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<MarkAsReadEvent>(_onMarkAsRead);
    on<MarkAllAsReadEvent>(_onMarkAllAsRead);
    on<GetUnreadCountEvent>(_onGetUnreadCount);
  }
  
  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(NotificationsLoading());
    
    final result = await getNotificationsUseCase.execute(
      page: event.page,
      pageSize: event.pageSize,
      unreadOnly: event.unreadOnly,
    );
    
    result.foldNamed(
      onSuccess: (notifications) => emit(NotificationsLoaded(notifications)),
      onFailure: (failure) => emit(NotificationsError(failure.message)),
    );
  }
  
  Future<void> _onMarkAsRead(
    MarkAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await repository.markAsRead(event.notificationId);
    
    result.foldNamed(
      onSuccess: (_) => emit(NotificationMarkedAsRead()),
      onFailure: (failure) => emit(NotificationsError(failure.message)),
    );
  }
  
  Future<void> _onMarkAllAsRead(
    MarkAllAsReadEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await repository.markAllAsRead();
    
    result.foldNamed(
      onSuccess: (_) => emit(AllNotificationsMarkedAsRead()),
      onFailure: (failure) => emit(NotificationsError(failure.message)),
    );
  }
  
  Future<void> _onGetUnreadCount(
    GetUnreadCountEvent event,
    Emitter<NotificationsState> emit,
  ) async {
    final result = await repository.getUnreadCount();
    
    result.foldNamed(
      onSuccess: (count) => emit(UnreadCountLoaded(count)),
      onFailure: (failure) => emit(NotificationsError(failure.message)),
    );
  }
}
