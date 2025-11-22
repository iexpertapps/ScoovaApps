import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../bloc/admin_bloc.dart';
import '../../domain/entities/report.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String? _selectedReportType;
  DateTime? _startDate;
  DateTime? _endDate;
  Report? _currentReport;

  final List<String> _reportTypes = [
    'subscription_trends',
    'review_volumes',
    'survey_trends',
    'user_activity',
    'school_analytics',
    'moderation_stats',
  ];

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now().subtract(const Duration(days: 30)))
          : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ensure end date is after start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _exportReport(String format) async {
    if (_selectedReportType == null || _startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please generate a report first'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<AdminBloc>().add(
          ExportReportEvent(
            type: _selectedReportType!,
            startDate: _startDate!,
            endDate: _endDate!,
            format: format,
          ),
        );
  }

  void _generateReport() {
    if (_selectedReportType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a report type'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both start and end dates'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date must be after start date'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<AdminBloc>().add(
          GenerateReportEvent(
            type: _selectedReportType!,
            startDate: _startDate!,
            endDate: _endDate!,
          ),
        );
  }

  String _formatReportType(String type) {
    return type
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Widget _buildReportData(Report report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Report Summary',
          style: AppTypography.titleL(),
        ),
        const SizedBox(height: AppSpacing.spacing4),
        AppCard(
          variant: CardVariant.elevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryRow('Report Type', report.typeFormatted),
              _buildSummaryRow(
                'Date Range',
                '${DateFormat('MMM d, yyyy').format(report.startDate)} - ${DateFormat('MMM d, yyyy').format(report.endDate)}',
              ),
              _buildSummaryRow(
                'Generated At',
                DateFormat('MMM d, yyyy HH:mm').format(report.generatedAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.spacing6),
        Text(
          'Report Data',
          style: AppTypography.titleL(),
        ),
        const SizedBox(height: AppSpacing.spacing4),
        AppCard(
          variant: CardVariant.elevated,
          child: _buildDataView(report.data),
        ),
        if (report.summary.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.spacing6),
          Text(
            'Summary Statistics',
            style: AppTypography.titleL(),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          AppCard(
            variant: CardVariant.elevated,
            child: _buildDataView(report.summary),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: AppTypography.bodyM(fontWeight: AppTypography.semiBold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyM(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataView(Map<String, dynamic> data) {
    if (data.isEmpty) {
      return Padding(
        padding: AppSpacing.allDirectional(AppSpacing.space_16),
        child: Text(
          'No data available',
          style: AppTypography.bodyM(color: AppColors.neutral500),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final entry = data.entries.elementAt(index);
        final key = entry.key;
        final value = entry.value;

        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.spacing2,
            horizontal: AppSpacing.spacing4,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  _formatKey(key),
                  style: AppTypography.bodyM(fontWeight: AppTypography.semiBold),
                ),
              ),
              Expanded(
                flex: 3,
                child: _buildValueWidget(value),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildValueWidget(dynamic value) {
    if (value is Map) {
      return Text(
        value.toString(),
        style: AppTypography.bodyM(color: AppColors.neutral500),
      );
    } else if (value is List) {
      return Text(
        '${value.length} items',
        style: AppTypography.bodyM(color: AppColors.neutral500),
      );
    } else {
      return Text(
        value.toString(),
        style: AppTypography.bodyM(),
      );
    }
  }

  String _formatKey(String key) {
    return key
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Reports'),
      body: BlocConsumer<AdminBloc, AdminState>(
        listener: (context, state) async {
          if (state is ReportGenerated) {
            setState(() {
              _currentReport = state.report;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Report generated successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
          } else if (state is ReportExported) {
            // Share the exported file
            try {
              final file = File(state.filePath);
              if (await file.exists()) {
                await Share.shareXFiles(
                  [XFile(state.filePath)],
                  text: 'Report exported successfully',
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Report exported successfully'),
                    backgroundColor: AppColors.success500,
                  ),
                );
              }
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Report exported: ${state.filePath}'),
                  backgroundColor: AppColors.success500,
                ),
              );
            }
          } else if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is ReportGenerating;
          final isExporting = state is ReportExporting;

          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Report Configuration
                Text(
                  'Generate Report',
                  style: AppTypography.titleL(),
                ),
                const SizedBox(height: AppSpacing.spacing4),
                AppCard(
                  variant: CardVariant.elevated,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _selectedReportType,
                        decoration: InputDecoration(
                          labelText: 'Report Type *',
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.all(AppRadius.radius_8),
                          ),
                        ),
                        items: _reportTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(_formatReportType(type)),
                          );
                        }).toList(),
                        onChanged: isLoading
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedReportType = value;
                                });
                              },
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              label: 'Select start date',
                              button: true,
                              enabled: !isLoading,
                              child: InkWell(
                                onTap: isLoading
                                    ? null
                                    : () => _selectDate(context, true),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'Start Date *',
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          AppRadius.all(AppRadius.radius_8),
                                    ),
                                    suffixIcon:
                                        const Icon(Icons.calendar_today),
                                  ),
                                  child: Text(
                                    _startDate != null
                                        ? DateFormat('MMM d, yyyy')
                                            .format(_startDate!)
                                        : 'Select date',
                                    style: AppTypography.bodyM(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.spacing4),
                          Expanded(
                            child: Semantics(
                              label: 'Select end date',
                              button: true,
                              enabled: !isLoading,
                              child: InkWell(
                                onTap: isLoading
                                    ? null
                                    : () => _selectDate(context, false),
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'End Date *',
                                    border: OutlineInputBorder(
                                      borderRadius:
                                          AppRadius.all(AppRadius.radius_8),
                                    ),
                                    suffixIcon:
                                        const Icon(Icons.calendar_today),
                                  ),
                                  child: Text(
                                    _endDate != null
                                        ? DateFormat('MMM d, yyyy')
                                            .format(_endDate!)
                                        : 'Select date',
                                    style: AppTypography.bodyM(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.spacing6),
                      AppButton(
                        label: 'Generate Report',
                        variant: ButtonVariant.primary,
                        isLoading: isLoading,
                        onPressed: isLoading ? null : _generateReport,
                      ),
                    ],
                  ),
                ),
                // Report Results
                if (_currentReport != null) ...[
                  const SizedBox(height: AppSpacing.spacing8),
                  _buildReportData(_currentReport!),
                  const SizedBox(height: AppSpacing.spacing6),
                  // Export Buttons
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Export as CSV',
                          variant: ButtonVariant.secondary,
                          isLoading: isExporting,
                          onPressed:
                              isExporting ? null : () => _exportReport('csv'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing4),
                      Expanded(
                        child: AppButton(
                          label: 'Export as PDF',
                          variant: ButtonVariant.secondary,
                          isLoading: isExporting,
                          onPressed:
                              isExporting ? null : () => _exportReport('pdf'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
