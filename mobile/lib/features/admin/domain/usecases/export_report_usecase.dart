import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/admin_repository.dart';

class ExportReportParams {
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final String format; // 'csv' or 'pdf'

  ExportReportParams({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.format,
  });
}

class ExportReportUseCase {
  final AdminRepository repository;

  ExportReportUseCase(this.repository);

  Future<Result<String>> execute(ExportReportParams params) async {
    if (params.format != 'csv' && params.format != 'pdf') {
      return const FailureResult(
        ValidationFailure('Format must be "csv" or "pdf"'),
      );
    }
    
    return await repository.exportReport(
      type: params.type,
      startDate: params.startDate,
      endDate: params.endDate,
      format: params.format,
    );
  }
}

