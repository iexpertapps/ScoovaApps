import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/survey.dart';
import '../../domain/usecases/create_survey_usecase.dart';
import '../../domain/usecases/submit_survey_response_usecase.dart';
import '../../domain/usecases/get_survey_responses_usecase.dart';
import '../../domain/repositories/survey_repository.dart';

// Events
abstract class SurveyEvent extends Equatable {
  const SurveyEvent();

  @override
  List<Object?> get props => [];
}

class LoadSurveysEvent extends SurveyEvent {
  final String schoolId;
  final int page;
  final int pageSize;

  const LoadSurveysEvent({
    required this.schoolId,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [schoolId, page, pageSize];
}

class LoadSurveyEvent extends SurveyEvent {
  final String surveyId;

  const LoadSurveyEvent(this.surveyId);

  @override
  List<Object?> get props => [surveyId];
}

class CreateSurveyEvent extends SurveyEvent {
  final String schoolId;
  final String title;
  final String? description;
  final List<SurveyField> fields;
  final DateTime? expiresAt;

  const CreateSurveyEvent({
    required this.schoolId,
    required this.title,
    this.description,
    required this.fields,
    this.expiresAt,
  });

  @override
  List<Object?> get props => [schoolId, title, description, fields, expiresAt];
}

class SubmitResponseEvent extends SurveyEvent {
  final String surveyId;
  final Map<String, dynamic> responses;
  final String? email;
  final String? token;

  const SubmitResponseEvent({
    required this.surveyId,
    required this.responses,
    this.email,
    this.token,
  });

  @override
  List<Object?> get props => [surveyId, responses, email, token];
}

class UploadCSVEvent extends SurveyEvent {
  final String surveyId;
  final File csvFile;

  const UploadCSVEvent({
    required this.surveyId,
    required this.csvFile,
  });

  @override
  List<Object?> get props => [surveyId, csvFile];
}

class SendInvitationsEvent extends SurveyEvent {
  final String surveyId;
  final List<String> emailList;
  final String? subject;
  final String? message;

  const SendInvitationsEvent({
    required this.surveyId,
    required this.emailList,
    this.subject,
    this.message,
  });

  @override
  List<Object?> get props => [surveyId, emailList, subject, message];
}

class LoadSurveyResponsesEvent extends SurveyEvent {
  final String surveyId;

  const LoadSurveyResponsesEvent(this.surveyId);

  @override
  List<Object?> get props => [surveyId];
}

// States
abstract class SurveyState extends Equatable {
  const SurveyState();

  @override
  List<Object?> get props => [];
}

class SurveyInitial extends SurveyState {}

class SurveyLoading extends SurveyState {}

class SurveysLoaded extends SurveyState {
  final List<Survey> surveys;

  const SurveysLoaded(this.surveys);

  @override
  List<Object?> get props => [surveys];
}

class SurveyLoaded extends SurveyState {
  final Survey survey;

  const SurveyLoaded(this.survey);

  @override
  List<Object?> get props => [survey];
}

class SurveyCreated extends SurveyState {
  final Survey survey;

  const SurveyCreated(this.survey);

  @override
  List<Object?> get props => [survey];
}

class ResponseSubmitted extends SurveyState {
  final SurveyResponse response;

  const ResponseSubmitted(this.response);

  @override
  List<Object?> get props => [response];
}

class CSVUploaded extends SurveyState {
  final Map<String, dynamic> result;

  const CSVUploaded(this.result);

  @override
  List<Object?> get props => [result];
}

class InvitationsSent extends SurveyState {
  final Map<String, dynamic> result;

  const InvitationsSent(this.result);

  @override
  List<Object?> get props => [result];
}

class SurveyResponsesLoaded extends SurveyState {
  final List<SurveyResponse> responses;

  const SurveyResponsesLoaded(this.responses);

  @override
  List<Object?> get props => [responses];
}

class SurveyError extends SurveyState {
  final String message;

  const SurveyError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class SurveyBloc extends Bloc<SurveyEvent, SurveyState> {
  final CreateSurveyUseCase createSurveyUseCase;
  final SubmitSurveyResponseUseCase submitResponseUseCase;
  final GetSurveyResponsesUseCase getSurveyResponsesUseCase;
  final SurveyRepository repository;

  SurveyBloc({
    required this.createSurveyUseCase,
    required this.submitResponseUseCase,
    required this.getSurveyResponsesUseCase,
    required this.repository,
  }) : super(SurveyInitial()) {
    on<LoadSurveysEvent>(_onLoadSurveys);
    on<LoadSurveyEvent>(_onLoadSurvey);
    on<CreateSurveyEvent>(_onCreateSurvey);
    on<SubmitResponseEvent>(_onSubmitResponse);
    on<UploadCSVEvent>(_onUploadCSV);
    on<SendInvitationsEvent>(_onSendInvitations);
    on<LoadSurveyResponsesEvent>(_onLoadSurveyResponses);
  }

  Future<void> _onLoadSurveys(
    LoadSurveysEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await repository.getSurveys(
      schoolId: event.schoolId,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (surveys) => emit(SurveysLoaded(surveys)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onLoadSurvey(
    LoadSurveyEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await repository.getSurveyById(event.surveyId);

    result.foldNamed(
      onSuccess: (survey) => emit(SurveyLoaded(survey)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onCreateSurvey(
    CreateSurveyEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await createSurveyUseCase.execute(
      schoolId: event.schoolId,
      title: event.title,
      description: event.description,
      fields: event.fields,
      expiresAt: event.expiresAt,
    );

    result.foldNamed(
      onSuccess: (survey) => emit(SurveyCreated(survey)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onSubmitResponse(
    SubmitResponseEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await submitResponseUseCase.execute(
      surveyId: event.surveyId,
      responses: event.responses,
      email: event.email,
      token: event.token,
    );

    result.foldNamed(
      onSuccess: (response) => emit(ResponseSubmitted(response)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onUploadCSV(
    UploadCSVEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await repository.uploadCSV(
      surveyId: event.surveyId,
      csvFile: event.csvFile,
    );

    result.foldNamed(
      onSuccess: (data) => emit(CSVUploaded(data)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onSendInvitations(
    SendInvitationsEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await repository.sendInvitations(
      surveyId: event.surveyId,
      emailList: event.emailList,
      subject: event.subject,
      message: event.message,
    );

    result.foldNamed(
      onSuccess: (data) => emit(InvitationsSent(data)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }

  Future<void> _onLoadSurveyResponses(
    LoadSurveyResponsesEvent event,
    Emitter<SurveyState> emit,
  ) async {
    emit(SurveyLoading());

    final result = await getSurveyResponsesUseCase.execute(event.surveyId);

    result.foldNamed(
      onSuccess: (responses) => emit(SurveyResponsesLoaded(responses)),
      onFailure: (failure) => emit(SurveyError(failure.message)),
    );
  }
}
