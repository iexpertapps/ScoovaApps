import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/moderation_queue.dart';
import '../../domain/entities/claim_request.dart';
import '../../domain/entities/report.dart';
import '../../domain/usecases/moderate_item_usecase.dart';
import '../../domain/usecases/generate_report_usecase.dart';
import '../../domain/usecases/export_report_usecase.dart';
import '../../domain/repositories/admin_repository.dart';

// Events
abstract class AdminEvent extends Equatable {
  const AdminEvent();

  @override
  List<Object?> get props => [];
}

class LoadModerationQueueEvent extends AdminEvent {
  final String? type;
  final String? status;
  final int page;
  final int pageSize;

  const LoadModerationQueueEvent({
    this.type,
    this.status,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [type, status, page, pageSize];
}

class ModerateItemEvent extends AdminEvent {
  final String itemId;
  final String action; // 'approve' or 'reject'
  final String? reason;

  const ModerateItemEvent({
    required this.itemId,
    required this.action,
    this.reason,
  });

  @override
  List<Object?> get props => [itemId, action, reason];
}

class ReassignReviewEvent extends AdminEvent {
  final String reviewId;
  final String targetSchoolId;

  const ReassignReviewEvent({
    required this.reviewId,
    required this.targetSchoolId,
  });

  @override
  List<Object?> get props => [reviewId, targetSchoolId];
}

class MergeReviewsEvent extends AdminEvent {
  final String sourceReviewId;
  final String targetReviewId;

  const MergeReviewsEvent({
    required this.sourceReviewId,
    required this.targetReviewId,
  });

  @override
  List<Object?> get props => [sourceReviewId, targetReviewId];
}

class LoadAnalyticsEvent extends AdminEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const LoadAnalyticsEvent({
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadClaimRequestsEvent extends AdminEvent {
  final String? status;
  final int page;
  final int pageSize;

  const LoadClaimRequestsEvent({
    this.status,
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [status, page, pageSize];
}

class VerifyClaimRequestEvent extends AdminEvent {
  final String claimId;
  final String action; // 'approve' or 'reject'
  final String? reason;

  const VerifyClaimRequestEvent({
    required this.claimId,
    required this.action,
    this.reason,
  });

  @override
  List<Object?> get props => [claimId, action, reason];
}

class GenerateReportEvent extends AdminEvent {
  final String type;
  final DateTime startDate;
  final DateTime endDate;

  const GenerateReportEvent({
    required this.type,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [type, startDate, endDate];
}

class ExportReportEvent extends AdminEvent {
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final String format; // 'csv' or 'pdf'
  
  const ExportReportEvent({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.format,
  });
  
  @override
  List<Object?> get props => [type, startDate, endDate, format];
}

// States
abstract class AdminState extends Equatable {
  const AdminState();

  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class ModerationQueueLoaded extends AdminState {
  final List<ModerationQueueItem> items;

  const ModerationQueueLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class ItemModerated extends AdminState {}

class ReviewReassigned extends AdminState {}

class ReviewsMerged extends AdminState {}

class AnalyticsLoaded extends AdminState {
  final Analytics analytics;

  const AnalyticsLoaded(this.analytics);

  @override
  List<Object?> get props => [analytics];
}

class ClaimRequestsLoaded extends AdminState {
  final List<ClaimRequest> claims;

  const ClaimRequestsLoaded(this.claims);

  @override
  List<Object?> get props => [claims];
}

class ClaimRequestVerified extends AdminState {}

class ReportGenerating extends AdminState {}

class ReportGenerated extends AdminState {
  final Report report;
  
  const ReportGenerated(this.report);
  
  @override
  List<Object?> get props => [report];
}

class ReportExporting extends AdminState {}

class ReportExported extends AdminState {
  final String filePath;
  
  const ReportExported(this.filePath);
  
  @override
  List<Object?> get props => [filePath];
}

class AdminError extends AdminState {
  final String message;

  const AdminError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AdminBloc extends Bloc<AdminEvent, AdminState> {
  final ModerateItemUseCase moderateItemUseCase;
  final GenerateReportUseCase generateReportUseCase;
  final ExportReportUseCase exportReportUseCase;
  final AdminRepository repository;
  
  AdminBloc({
    required this.moderateItemUseCase,
    required this.generateReportUseCase,
    required this.exportReportUseCase,
    required this.repository,
  }) : super(AdminInitial()) {
    on<LoadModerationQueueEvent>(_onLoadModerationQueue);
    on<ModerateItemEvent>(_onModerateItem);
    on<ReassignReviewEvent>(_onReassignReview);
    on<MergeReviewsEvent>(_onMergeReviews);
    on<LoadAnalyticsEvent>(_onLoadAnalytics);
    on<LoadClaimRequestsEvent>(_onLoadClaimRequests);
    on<VerifyClaimRequestEvent>(_onVerifyClaimRequest);
    on<GenerateReportEvent>(_onGenerateReport);
    on<ExportReportEvent>(_onExportReport);
  }

  Future<void> _onLoadModerationQueue(
    LoadModerationQueueEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.getModerationQueue(
      type: event.type,
      status: event.status,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (items) => emit(ModerationQueueLoaded(items)),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onModerateItem(
    ModerateItemEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await moderateItemUseCase.execute(
      itemId: event.itemId,
      action: event.action,
      reason: event.reason,
    );

    result.foldNamed(
      onSuccess: (_) => emit(ItemModerated()),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onReassignReview(
    ReassignReviewEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.reassignReview(
      reviewId: event.reviewId,
      targetSchoolId: event.targetSchoolId,
    );

    result.foldNamed(
      onSuccess: (_) => emit(ReviewReassigned()),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onMergeReviews(
    MergeReviewsEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.mergeReviews(
      sourceReviewId: event.sourceReviewId,
      targetReviewId: event.targetReviewId,
    );

    result.foldNamed(
      onSuccess: (_) => emit(ReviewsMerged()),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onLoadAnalytics(
    LoadAnalyticsEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.getAnalytics(
      startDate: event.startDate,
      endDate: event.endDate,
    );

    result.foldNamed(
      onSuccess: (analytics) => emit(AnalyticsLoaded(analytics)),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onLoadClaimRequests(
    LoadClaimRequestsEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.getClaimRequests(
      status: event.status,
      page: event.page,
      pageSize: event.pageSize,
    );

    result.foldNamed(
      onSuccess: (claims) => emit(ClaimRequestsLoaded(claims)),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onVerifyClaimRequest(
    VerifyClaimRequestEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(AdminLoading());

    final result = await repository.verifyClaimRequest(
      claimId: event.claimId,
      action: event.action,
      reason: event.reason,
    );

    result.foldNamed(
      onSuccess: (_) {
        emit(ClaimRequestVerified());
        // Reload claims after verification
        add(LoadClaimRequestsEvent(
            status: event.action == 'approve' ? 'approved' : 'rejected'));
      },
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }

  Future<void> _onGenerateReport(
    GenerateReportEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(ReportGenerating());

    final result = await generateReportUseCase.execute(
      GenerateReportParams(
        type: event.type,
        startDate: event.startDate,
        endDate: event.endDate,
      ),
    );

    result.foldNamed(
      onSuccess: (report) => emit(ReportGenerated(report)),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }
  
  Future<void> _onExportReport(
    ExportReportEvent event,
    Emitter<AdminState> emit,
  ) async {
    emit(ReportExporting());
    
    final result = await exportReportUseCase.execute(
      ExportReportParams(
        type: event.type,
        startDate: event.startDate,
        endDate: event.endDate,
        format: event.format,
      ),
    );
    
    result.foldNamed(
      onSuccess: (filePath) => emit(ReportExported(filePath)),
      onFailure: (failure) => emit(AdminError(failure.message)),
    );
  }
}
