import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../bloc/survey_bloc.dart';
import '../../domain/entities/survey.dart';

class CreateSurveyScreen extends StatefulWidget {
  final String? schoolId;

  const CreateSurveyScreen({
    super.key,
    this.schoolId,
  });

  @override
  State<CreateSurveyScreen> createState() => _CreateSurveyScreenState();
}

class _CreateSurveyScreenState extends State<CreateSurveyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<SurveyField> _fields = [];
  DateTime? _expiresAt;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _selectExpirationDate() async {
    final now = DateTime.now();
    final firstDate = now.add(const Duration(days: 1));
    final lastDate = now.add(const Duration(days: 365));

    final picked = await showDatePicker(
      context: context,
      initialDate: firstDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        _expiresAt = picked;
      });
    }
  }

  void _addField() {
    setState(() {
      _fields.add(SurveyField(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'text',
        label: 'Question ${_fields.length + 1}',
        required: false,
      ));
    });
  }

  void _removeField(int index) {
    setState(() {
      _fields.removeAt(index);
    });
  }

  void _updateField(int index, SurveyField updatedField) {
    setState(() {
      _fields[index] = updatedField;
    });
  }

  void _moveFieldUp(int index) {
    if (index > 0) {
      setState(() {
        final field = _fields.removeAt(index);
        _fields.insert(index - 1, field);
      });
    }
  }

  void _moveFieldDown(int index) {
    if (index < _fields.length - 1) {
      setState(() {
        final field = _fields.removeAt(index);
        _fields.insert(index + 1, field);
      });
    }
  }

  void _submitSurvey() {
    if (_formKey.currentState!.validate()) {
      if (_fields.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please add at least one survey question'),
          ),
        );
        return;
      }

      if (widget.schoolId == null || widget.schoolId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('School ID is required'),
          ),
        );
        return;
      }

      context.read<SurveyBloc>().add(
            CreateSurveyEvent(
              schoolId: widget.schoolId!,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
              fields: _fields,
              expiresAt: _expiresAt,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Create Survey'),
      body: BlocConsumer<SurveyBloc, SurveyState>(
        listener: (context, state) {
          if (state is SurveyCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Survey created successfully'),
              ),
            );
            context.pop();
          } else if (state is SurveyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SurveyLoading;

          return SingleChildScrollView(
            padding: AppSpacing.all(AppSpacing.spacing4),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(title: 'Basic Information'),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Survey Title',
                    controller: _titleController,
                    hint: 'Enter survey title',
                    errorText: _titleController.text.isEmpty &&
                            _formKey.currentState?.validate() == false
                        ? 'Title is required'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppTextField(
                    label: 'Description (Optional)',
                    controller: _descriptionController,
                    hint: 'Enter survey description',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  const SectionHeader(title: 'Expiration Date (Optional)'),
                  const SizedBox(height: AppSpacing.spacing4),
                  Semantics(
                    label: 'Select expiration date',
                    button: true,
                    child: InkWell(
                      onTap: _selectExpirationDate,
                      child: Container(
                        padding: AppSpacing.all(AppSpacing.spacing3),
                        decoration: BoxDecoration(
                          color: AppColors.neutral0,
                          borderRadius: AppRadius.all(AppRadius.radius_8),
                          border:
                              Border.all(color: AppColors.neutral200, width: 1),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: AppColors.neutral500,
                            ),
                            const SizedBox(width: AppSpacing.spacing2),
                            Text(
                              _expiresAt == null
                                  ? 'Select expiration date'
                                  : 'Expires: ${_expiresAt!.day}/${_expiresAt!.month}/${_expiresAt!.year}',
                              style: AppTypography.bodyM(
                                color: _expiresAt == null
                                    ? AppColors.neutral500
                                    : AppColors.neutral800,
                              ),
                            ),
                            const Spacer(),
                            if (_expiresAt != null)
                              IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _expiresAt = null;
                                  });
                                },
                                color: AppColors.neutral500,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SectionHeader(title: 'Survey Questions'),
                      AppButton(
                        label: 'Add Question',
                        variant: ButtonVariant.secondary,
                        onPressed: _addField,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  if (_fields.isEmpty)
                    Container(
                      padding: AppSpacing.all(AppSpacing.spacing4),
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border:
                            Border.all(color: AppColors.neutral200, width: 1),
                      ),
                      child: Text(
                        'No questions added yet. Click "Add Question" to get started.',
                        style: AppTypography.bodyM(color: AppColors.neutral500),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ..._fields.asMap().entries.map((entry) {
                      final index = entry.key;
                      final field = entry.value;
                      return _SurveyFieldEditor(
                        key: ValueKey(field.id),
                        field: field,
                        index: index,
                        canMoveUp: index > 0,
                        canMoveDown: index < _fields.length - 1,
                        onUpdate: (updatedField) =>
                            _updateField(index, updatedField),
                        onRemove: () => _removeField(index),
                        onMoveUp: () => _moveFieldUp(index),
                        onMoveDown: () => _moveFieldDown(index),
                      );
                    }),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Create Survey',
                    variant: ButtonVariant.primary,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _submitSurvey,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SurveyFieldEditor extends StatefulWidget {
  final SurveyField field;
  final int index;
  final bool canMoveUp;
  final bool canMoveDown;
  final Function(SurveyField) onUpdate;
  final VoidCallback onRemove;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  const _SurveyFieldEditor({
    super.key,
    required this.field,
    required this.index,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onUpdate,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  @override
  State<_SurveyFieldEditor> createState() => _SurveyFieldEditorState();
}

class _SurveyFieldEditorState extends State<_SurveyFieldEditor> {
  late TextEditingController _labelController;
  late TextEditingController _placeholderController;
  late String _fieldType;
  late bool _isRequired;
  List<String> _choiceOptions = [];
  final TextEditingController _optionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.field.label);
    _placeholderController =
        TextEditingController(text: widget.field.placeholder ?? '');
    _fieldType = widget.field.type;
    _isRequired = widget.field.required;

    // Load existing options for choice fields
    if (widget.field.options != null &&
        widget.field.options!['choices'] != null) {
      _choiceOptions =
          List<String>.from(widget.field.options!['choices'] as List);
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _placeholderController.dispose();
    _optionController.dispose();
    super.dispose();
  }

  void _updateField() {
    Map<String, dynamic>? options;
    if (_fieldType == 'choice' && _choiceOptions.isNotEmpty) {
      options = {'choices': _choiceOptions};
    }

    widget.onUpdate(
      SurveyField(
        id: widget.field.id,
        type: _fieldType,
        label: _labelController.text.trim(),
        placeholder: _placeholderController.text.trim().isNotEmpty
            ? _placeholderController.text.trim()
            : null,
        required: _isRequired,
        options: options,
        order: widget.index,
      ),
    );
  }

  void _addOption() {
    if (_optionController.text.trim().isNotEmpty) {
      setState(() {
        _choiceOptions.add(_optionController.text.trim());
        _optionController.clear();
      });
      _updateField();
    }
  }

  void _removeOption(int index) {
    setState(() {
      _choiceOptions.removeAt(index);
    });
    _updateField();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.spacing4),
      padding: AppSpacing.all(AppSpacing.spacing4),
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: AppRadius.all(AppRadius.radius_8),
        border: Border.all(color: AppColors.neutral200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Question ${widget.index + 1}',
                style: AppTypography.bodyM(
                  fontWeight: AppTypography.medium,
                ),
              ),
              const Spacer(),
              // Move up button
              IconButton(
                icon: const Icon(Icons.arrow_upward, size: 20),
                onPressed: widget.canMoveUp ? widget.onMoveUp : null,
                color: widget.canMoveUp
                    ? AppColors.primary500
                    : AppColors.neutral300,
                tooltip: 'Move up',
              ),
              // Move down button
              IconButton(
                icon: const Icon(Icons.arrow_downward, size: 20),
                onPressed: widget.canMoveDown ? widget.onMoveDown : null,
                color: widget.canMoveDown
                    ? AppColors.primary500
                    : AppColors.neutral300,
                tooltip: 'Move down',
              ),
              // Delete button
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: widget.onRemove,
                color: AppColors.error500,
                tooltip: 'Delete question',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing4),
          AppTextField(
            label: 'Question Text',
            controller: _labelController,
            hint: 'Enter question text',
            onChanged: (_) => _updateField(),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          AppTextField(
            label: 'Placeholder (Optional)',
            controller: _placeholderController,
            hint: 'Enter placeholder text',
            onChanged: (_) => _updateField(),
          ),
          const SizedBox(height: AppSpacing.spacing4),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Field Type',
                      style: AppTypography.caption(
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Container(
                      padding:
                          AppSpacing.symmetric(horizontal: AppSpacing.spacing3),
                      decoration: BoxDecoration(
                        color: AppColors.neutral0,
                        borderRadius: AppRadius.all(AppRadius.radius_8),
                        border:
                            Border.all(color: AppColors.neutral200, width: 1),
                      ),
                      child: DropdownButton<String>(
                        value: _fieldType,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: 'text', child: Text('Text')),
                          DropdownMenuItem(
                              value: 'number', child: Text('Number')),
                          DropdownMenuItem(
                              value: 'rating', child: Text('Rating')),
                          DropdownMenuItem(
                              value: 'choice', child: Text('Choice')),
                          DropdownMenuItem(
                              value: 'boolean', child: Text('Yes/No')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _fieldType = value!;
                            // Clear options when switching away from choice
                            if (value != 'choice') {
                              _choiceOptions = [];
                            }
                          });
                          _updateField();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Required',
                      style: AppTypography.caption(
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Switch(
                      value: _isRequired,
                      onChanged: (value) {
                        setState(() {
                          _isRequired = value;
                        });
                        _updateField();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Options configuration for choice fields
          if (_fieldType == 'choice') ...[
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              'Options',
              style: AppTypography.caption(
                fontWeight: AppTypography.medium,
              ),
            ),
            const SizedBox(height: AppSpacing.spacing2),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Add Option',
                    controller: _optionController,
                    hint: 'Enter option text',
                    onChanged: (value) {
                      // Allow adding on Enter key press
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.spacing2),
                AppButton(
                  label: 'Add',
                  variant: ButtonVariant.secondary,
                  onPressed: _addOption,
                ),
              ],
            ),
            if (_choiceOptions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.spacing4),
              ..._choiceOptions.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: AppSpacing.allDirectional(AppSpacing.space_12),
                          decoration: BoxDecoration(
                            color: AppColors.neutral100,
                            borderRadius: AppRadius.all(AppRadius.radius_8),
                          ),
                          child: Text(
                            entry.value,
                            style: AppTypography.bodyM(),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.spacing2),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => _removeOption(entry.key),
                        color: AppColors.error500,
                      ),
                    ],
                  ),
                );
              }),
            ] else ...[
              const SizedBox(height: AppSpacing.spacing2),
              Text(
                'No options added. Add at least one option for choice fields.',
                style: AppTypography.caption(
                  color: AppColors.warning500,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
