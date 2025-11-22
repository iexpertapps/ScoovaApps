import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/check_auth_status_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  
  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  final Map<String, dynamic>? deviceInfo;
  
  const LoginEvent({
    required this.email,
    required this.password,
    this.deviceInfo,
  });
  
  @override
  List<Object?> get props => [email, password, deviceInfo];
}

class RegisterEvent extends AuthEvent {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final Map<String, dynamic>? deviceInfo;
  
  const RegisterEvent({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    this.deviceInfo,
  });
  
  @override
  List<Object?> get props => [email, password, firstName, lastName, deviceInfo];
}

class LogoutEvent extends AuthEvent {}

class VerifyEvent extends AuthEvent {
  final String token;
  
  const VerifyEvent(this.token);
  
  @override
  List<Object?> get props => [token];
}

class ForgotPasswordEvent extends AuthEvent {
  final String email;
  
  const ForgotPasswordEvent(this.email);
  
  @override
  List<Object?> get props => [email];
}

class ResetPasswordEvent extends AuthEvent {
  final String token;
  final String newPassword;
  final String newPassword2;
  
  const ResetPasswordEvent({
    required this.token,
    required this.newPassword,
    required this.newPassword2,
  });
  
  @override
  List<Object?> get props => [token, newPassword, newPassword2];
}

// States
abstract class AuthState extends Equatable {
  const AuthState();
  
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  
  const AuthAuthenticated(this.user);
  
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  
  const AuthError(this.message);
  
  @override
  List<Object?> get props => [message];
}

class ForgotPasswordSuccess extends AuthState {
  final String message;
  
  const ForgotPasswordSuccess(this.message);
  
  @override
  List<Object?> get props => [message];
}

class ResetPasswordSuccess extends AuthState {
  final String message;
  
  const ResetPasswordSuccess(this.message);
  
  @override
  List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckAuthStatusUseCase checkAuthStatusUseCase;
  final VerifyEmailUseCase verifyEmailUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  
  AuthBloc({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.checkAuthStatusUseCase,
    required this.verifyEmailUseCase,
    required this.forgotPasswordUseCase,
    required this.resetPasswordUseCase,
  }) : super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<VerifyEvent>(_onVerify);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<ResetPasswordEvent>(_onResetPassword);
  }
  
  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await checkAuthStatusUseCase.execute();
    
    result.foldNamed(
      onSuccess: (user) {
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnauthenticated());
        }
      },
      onFailure: (failure) => emit(AuthUnauthenticated()),
    );
  }
  
  Future<void> _onLogin(
    LoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await loginUseCase.execute(
      email: event.email,
      password: event.password,
      deviceInfo: event.deviceInfo,
    );
    
    result.foldNamed(
      onSuccess: (user) => emit(AuthAuthenticated(user)),
      onFailure: (failure) => emit(AuthError(failure.message)),
    );
  }
  
  Future<void> _onRegister(
    RegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await registerUseCase.execute(
      email: event.email,
      password: event.password,
      firstName: event.firstName,
      lastName: event.lastName,
      deviceInfo: event.deviceInfo,
    );
    
    result.foldNamed(
      onSuccess: (user) => emit(AuthAuthenticated(user)),
      onFailure: (failure) => emit(AuthError(failure.message)),
    );
  }
  
  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await logoutUseCase.execute();
    
    result.foldNamed(
      onSuccess: (_) => emit(AuthUnauthenticated()),
      onFailure: (failure) {
        // Still logout even if API fails
        emit(AuthUnauthenticated());
      },
    );
  }
  
  Future<void> _onVerify(
    VerifyEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await verifyEmailUseCase.execute(event.token);
    
    result.foldNamed(
      onSuccess: (_) {
        // After verification, check auth status to get user
        add(CheckAuthStatusEvent());
      },
      onFailure: (failure) => emit(AuthError(failure.message)),
    );
  }
  
  Future<void> _onForgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await forgotPasswordUseCase.execute(email: event.email);
    
    result.foldNamed(
      onSuccess: (_) => emit(const ForgotPasswordSuccess(
        'Password reset email sent. Please check your inbox.',
      )),
      onFailure: (failure) => emit(AuthError(failure.message)),
    );
  }
  
  Future<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await resetPasswordUseCase.execute(
      token: event.token,
      newPassword: event.newPassword,
      newPassword2: event.newPassword2,
    );
    
    result.foldNamed(
      onSuccess: (_) => emit(const ResetPasswordSuccess(
        'Password reset successfully. You can now login with your new password.',
      )),
      onFailure: (failure) => emit(AuthError(failure.message)),
    );
  }
}
