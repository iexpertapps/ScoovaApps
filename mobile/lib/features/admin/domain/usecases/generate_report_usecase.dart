import '../../../../core/utils/result.dart';
import '../entities/report.dart';
import '../repositories/admin_repository.dart';

class GenerateReportParams {
  final String type;
  final DateTime startDate;
  final DateTime endDate;

  GenerateReportParams({
    required this.type,
    required this.startDate,
    required this.endDate,
  });
}

class GenerateReportUseCase {
  final AdminRepository repository;

  GenerateReportUseCase(this.repository);

  Future<Result<Report>> execute(GenerateReportParams params) async {
    return await repository.generateReport(
      type: params.type,
      startDate: params.startDate,
      endDate: params.endDate,
    );
  }
}
