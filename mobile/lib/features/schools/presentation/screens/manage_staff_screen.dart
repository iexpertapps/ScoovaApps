import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../../../people/presentation/bloc/people_bloc.dart';
import '../../../people/domain/entities/person.dart';

class ManageStaffScreen extends StatefulWidget {
  final String schoolId;
  final String? schoolName;

  const ManageStaffScreen({
    super.key,
    required this.schoolId,
    this.schoolName,
  });

  @override
  State<ManageStaffScreen> createState() => _ManageStaffScreenState();
}

class _ManageStaffScreenState extends State<ManageStaffScreen> {
  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<PeopleBloc>(
          context,
          (bloc) => bloc.add(
            LoadPeopleBySchoolEvent(
              schoolId: widget.schoolId,
              pageSize: 100,
            ),
          ),
        );
      }
    });
  }

  void _handleDelete(Person person) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff Member'),
        content: Text(
            'Are you sure you want to delete ${person.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<PeopleBloc>().add(DeletePersonEvent(person.id));
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: widget.schoolName != null
            ? 'Staff - ${widget.schoolName}'
            : 'Manage Staff',
        actions: [
          AppIconButton(
            icon: Icons.add,
            onPressed: () {
              context.push('/schools/${widget.schoolId}/add-staff');
            },
          ),
        ],
      ),
      body: BlocConsumer<PeopleBloc, PeopleState>(
        listener: (context, state) {
          if (state is PersonDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Staff member deleted successfully'),
                backgroundColor: AppColors.success500,
              ),
            );
            // Reload staff list
            context.read<PeopleBloc>().add(
                  LoadPeopleBySchoolEvent(
                    schoolId: widget.schoolId,
                    pageSize: 100,
                  ),
                );
          } else if (state is PeopleError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error500,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is PeopleLoading) {
            return const Center(child: AppLoader());
          } else if (state is PeopleError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error500,
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    'Error: ${state.message}',
                    style: AppTypography.bodyM(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  AppButton(
                    label: 'Retry',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.read<PeopleBloc>().add(
                            LoadPeopleBySchoolEvent(
                              schoolId: widget.schoolId,
                              pageSize: 100,
                            ),
                          );
                    },
                  ),
                ],
              ),
            );
          } else if (state is PeopleListLoaded) {
            final staff = state.people;

            if (staff.isEmpty) {
              return AppEmptyState(
                title: 'No Staff Members',
                description: 'Add staff members to manage your school team',
                ctaLabel: 'Add Staff Member',
                onCta: () {
                  context.push('/schools/${widget.schoolId}/add-staff');
                },
                illustration: const Icon(
                  Icons.people_outline,
                  size: 64,
                  color: AppColors.neutral500,
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<PeopleBloc>().add(
                      LoadPeopleBySchoolEvent(
                        schoolId: widget.schoolId,
                        pageSize: 100,
                      ),
                    );
              },
              child: ListView.builder(
                padding: AppSpacing.allDirectional(AppSpacing.space_16),
                itemCount: staff.length,
                itemBuilder: (context, index) {
                  final person = staff[index];
                  return Padding(
                    padding: AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
                    child: AppCard(
                      variant: CardVariant.elevated,
                      child: ListTile(
                        leading: person.imageUrl != null
                            ? CircleAvatar(
                                backgroundImage: NetworkImage(person.imageUrl!),
                                radius: 24,
                              )
                            : const CircleAvatar(
                                backgroundColor: AppColors.primary100,
                                radius: 24,
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.primary600,
                                ),
                              ),
                        title: Text(
                          person.name,
                          style: AppTypography.bodyM(
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                        subtitle: person.title != null
                            ? Text(
                                person.title!,
                                style: AppTypography.caption(),
                              )
                            : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () {
                                context.go(
                                  '/schools/${widget.schoolId}/edit-staff/${person.id}',
                                  extra: {'person': person},
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              color: AppColors.error500,
                              onPressed: () => _handleDelete(person),
                            ),
                          ],
                        ),
                        onTap: () {
                          context.push('/people/${person.id}');
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return AppEmptyState(
            title: 'No Staff Members',
            description: 'Pull to refresh',
            ctaLabel: 'Add Staff Member',
            onCta: () {
              context.push('/schools/${widget.schoolId}/add-staff');
            },
          );
        },
      ),
    );
  }
}
