import '../../domain/entities/report.dart';

class ReportDTO {
  final String type;
  final String startDate;
  final String endDate;
  final String generatedAt;
  final Map<String, dynamic> data;
  final Map<String, dynamic> summary;

  ReportDTO({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.generatedAt,
    required this.data,
    required this.summary,
  });

  factory ReportDTO.fromJson(Map<String, dynamic> json) {
    return ReportDTO(
      type: json['type'] as String? ?? json['report_type'] as String? ?? 'unknown',
      startDate: json['start_date'] as String? ?? json['startDate'] as String? ?? '',
      endDate: json['end_date'] as String? ?? json['endDate'] as String? ?? '',
      generatedAt: json['generated_at'] as String? ?? json['generatedAt'] as String? ?? DateTime.now().toIso8601String(),
      data: json['data'] as Map<String, dynamic>? ?? json,
      summary: json['summary'] as Map<String, dynamic>? ?? {},
    );
  }

  Report toEntity() {
    return Report(
      type: type,
      startDate: DateTime.parse(startDate),
      endDate: DateTime.parse(endDate),
      generatedAt: DateTime.parse(generatedAt),
      data: data,
      summary: summary,
    );
  }
}

