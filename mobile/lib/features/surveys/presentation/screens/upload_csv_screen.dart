import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../bloc/survey_bloc.dart';

class UploadCsvScreen extends StatefulWidget {
  final String surveyId;

  const UploadCsvScreen({super.key, required this.surveyId});

  @override
  State<UploadCsvScreen> createState() => _UploadCsvScreenState();
}

class _UploadCsvScreenState extends State<UploadCsvScreen> {
  File? _selectedFile;
  String? _fileName;
  int? _fileSize;

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final fileSize = await file.length();

        setState(() {
          _selectedFile = file;
          _fileName = result.files.single.name;
          _fileSize = fileSize;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick file: ${e.toString()}'),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    }
  }

  void _handleUpload() {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a CSV file to upload'),
          backgroundColor: AppColors.error500,
        ),
      );
      return;
    }

    context.read<SurveyBloc>().add(
          UploadCSVEvent(
            surveyId: widget.surveyId,
            csvFile: _selectedFile!,
          ),
        );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Upload CSV'),
      body: BlocConsumer<SurveyBloc, SurveyState>(
        listener: (context, state) {
          if (state is CSVUploaded) {
            final result = state.result;
            final successfulCount = result['successful_count'] as int? ?? 0;
            final failedCount = result['failed_count'] as int? ?? 0;

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'CSV uploaded successfully!\n'
                  'Successful: $successfulCount, Failed: $failedCount',
                ),
                backgroundColor: AppColors.success500,
                duration: const Duration(seconds: 5),
              ),
            );

            // Navigate back after a short delay
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                context.pop();
              }
            });
          } else if (state is SurveyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SurveyLoading;

          return SingleChildScrollView(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Instructions
                Container(
                  padding: AppSpacing.allDirectional(AppSpacing.space_16),
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: AppRadius.all(AppRadius.radius_8),
                    border: Border.all(color: AppColors.primary500),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 20,
                            color: AppColors.primary600,
                          ),
                          const SizedBox(width: AppSpacing.spacing2),
                          Text(
                            'CSV Format Requirements',
                            style: AppTypography.bodyM(
                              fontWeight: AppTypography.semiBold,
                              color: AppColors.primary700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.spacing4),
                      Text(
                        'Your CSV file should contain email addresses in a single column. The first row can be a header (e.g., "email" or "Email Address").',
                        style: AppTypography.bodyM(
                          color: AppColors.primary700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacing2),
                      Text(
                        'Example:\nemail\nuser1@example.com\nuser2@example.com',
                        style: AppTypography.caption(
                          color: AppColors.primary700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing6),

                // File Selection
                Text(
                  'Select CSV File',
                  style: AppTypography.titleL(),
                ),
                const SizedBox(height: AppSpacing.spacing4),
                AppButton(
                  label:
                      _selectedFile == null ? 'Choose CSV File' : 'Change File',
                  variant: ButtonVariant.secondary,
                  icon: Icon(
                    _selectedFile == null
                        ? Icons.upload_file
                        : Icons.edit_outlined,
                    size: 20,
                  ),
                  onPressed: isLoading ? null : _pickFile,
                ),
                const SizedBox(height: AppSpacing.spacing4),

                // File Info
                if (_selectedFile != null) ...[
                  Container(
                    padding: AppSpacing.allDirectional(AppSpacing.space_16),
                    decoration: BoxDecoration(
                      color: AppColors.neutral100,
                      borderRadius: AppRadius.all(AppRadius.radius_8),
                      border: Border.all(color: AppColors.neutral200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              size: 20,
                              color: AppColors.neutral500,
                            ),
                            const SizedBox(width: AppSpacing.spacing2),
                            Expanded(
                              child: Text(
                                _fileName ?? 'Unknown file',
                                style: AppTypography.bodyM(
                                  fontWeight: AppTypography.semiBold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (_fileSize != null) ...[
                          const SizedBox(height: AppSpacing.spacing2),
                          Text(
                            'Size: ${_formatFileSize(_fileSize!)}',
                            style: AppTypography.caption(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                ] else ...[
                  Container(
                    padding: AppSpacing.allDirectional(AppSpacing.space_16),
                    decoration: BoxDecoration(
                      color: AppColors.neutral100,
                      borderRadius: AppRadius.all(AppRadius.radius_8),
                      border: Border.all(color: AppColors.neutral200),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.insert_drive_file_outlined,
                          size: 48,
                          color: AppColors.neutral500,
                        ),
                        const SizedBox(height: AppSpacing.spacing2),
                        Text(
                          'No file selected',
                          style: AppTypography.bodyM(
                            color: AppColors.neutral500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                ],

                // Upload Button
                AppButton(
                  label: 'Upload CSV',
                  variant: ButtonVariant.primary,
                  isLoading: isLoading,
                  onPressed: (_selectedFile != null && !isLoading)
                      ? _handleUpload
                      : null,
                ),
                const SizedBox(height: AppSpacing.spacing4),

                // Info
                Container(
                  padding: AppSpacing.allDirectional(AppSpacing.space_16),
                  decoration: BoxDecoration(
                    color: AppColors.neutral100,
                    borderRadius: AppRadius.all(AppRadius.radius_8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline,
                        size: 20,
                        color: AppColors.warning500,
                      ),
                      const SizedBox(width: AppSpacing.spacing2),
                      Expanded(
                        child: Text(
                          'After uploading, unique survey links will be generated for each email address and invitation emails will be sent automatically.',
                          style: AppTypography.caption(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
