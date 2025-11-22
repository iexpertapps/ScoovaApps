import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/app_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/admin_bloc.dart';

class ClaimsManagementScreen extends StatefulWidget {
  const ClaimsManagementScreen({super.key});

  @override
  State<ClaimsManagementScreen> createState() => _ClaimsManagementScreenState();
}

class _ClaimsManagementScreenState extends State<ClaimsManagementScreen> {
  String _selectedStatus = 'pending';

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load claims on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<AdminBloc>(
          context,
          (bloc) => bloc.add(
            LoadClaimRequestsEvent(
              status: _selectedStatus,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Claims Management'),
      body: Column(
        children: [
          // Status filter
          Padding(
            padding: AppSpacing.all(AppSpacing.spacing4),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'pending',
                        label: Text('Pending'),
                      ),
                      ButtonSegment(
                        value: 'approved',
                        label: Text('Approved'),
                      ),
                      ButtonSegment(
                        value: 'rejected',
                        label: Text('Rejected'),
                      ),
                    ],
                    selected: {_selectedStatus},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _selectedStatus = newSelection.first;
                      });
                      context.read<AdminBloc>().add(
                            LoadClaimRequestsEvent(
                              status: _selectedStatus,
                            ),
                          );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Claims list
          Expanded(
            child: BlocBuilder<AdminBloc, AdminState>(
              builder: (context, state) {
                if (state is AdminLoading) {
                  return const Center(child: AppLoader());
                } else if (state is AdminError) {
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
                            context.read<AdminBloc>().add(
                                  LoadClaimRequestsEvent(
                                    status: _selectedStatus,
                                  ),
                                );
                          },
                        ),
                      ],
                    ),
                  );
                } else if (state is ClaimRequestsLoaded) {
                  if (state.claims.isEmpty) {
                    return const AppEmptyState(
                      title: 'No claims found',
                      description: 'There are no claims with the selected status',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<AdminBloc>().add(
                            LoadClaimRequestsEvent(
                              status: _selectedStatus,
                            ),
                          );
                    },
                    child: ListView.builder(
                      padding: AppSpacing.all(AppSpacing.spacing4),
                      itemCount: state.claims.length,
                      itemBuilder: (context, index) {
                        final claim = state.claims[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                          child: AppCard(
                            variant: CardVariant.elevated,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  claim.schoolName ?? 'Unknown School',
                                  style: AppTypography.titleL(),
                                ),
                                const SizedBox(height: AppSpacing.spacing2),
                                Text(
                                  'Requester: ${claim.requesterName ?? claim.requesterEmail ?? 'Unknown'}',
                                  style: AppTypography.bodyM(),
                                ),
                                if (claim.requesterEmail != null) ...[
                                  const SizedBox(height: AppSpacing.spacing1),
                                  Text(
                                    'Email: ${claim.requesterEmail}',
                                    style: AppTypography.bodyM(
                                      color: AppColors.neutral500,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.spacing4),
                                Row(
                                  children: [
                                    if (_selectedStatus == 'pending') ...[
                                      AppButton(
                                        label: 'Approve',
                                        variant: ButtonVariant.primary,
                                        size: ButtonSize.small,
                                        onPressed: () {
                                          context.read<AdminBloc>().add(
                                                VerifyClaimRequestEvent(
                                                  claimId: claim.id,
                                                  action: 'approve',
                                                ),
                                              );
                                        },
                                      ),
                                      const SizedBox(width: AppSpacing.spacing2),
                                      AppButton(
                                        label: 'Reject',
                                        variant: ButtonVariant.secondary,
                                        size: ButtonSize.small,
                                        onPressed: () {
                                          context.read<AdminBloc>().add(
                                                VerifyClaimRequestEvent(
                                                  claimId: claim.id,
                                                  action: 'reject',
                                                ),
                                              );
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: AppSpacing.all(AppSpacing.spacing4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionHeader(title: 'Claims'),
                      const SizedBox(height: AppSpacing.spacing4),
                      Text(
                        'Loading claims...',
                        style: AppTypography.bodyM(color: AppColors.neutral500),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

