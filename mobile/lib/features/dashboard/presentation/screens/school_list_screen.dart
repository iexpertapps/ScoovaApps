import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/school_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/location_helper.dart';
import '../bloc/dashboard_bloc.dart';
import '../../../schools/presentation/bloc/school_bloc.dart';
import '../../../schools/domain/entities/school_extensions.dart';

class SchoolListScreen extends StatefulWidget {
  const SchoolListScreen({super.key});

  @override
  State<SchoolListScreen> createState() => _SchoolListScreenState();
}

class _SchoolListScreenState extends State<SchoolListScreen> {
  bool _isClosestToMe = false;
  bool _isLoadingLocation = false;

  Future<void> _handleClosestToMe() async {
    if (_isClosestToMe) {
      // Turn off filter - reload regular list
      setState(() {
        _isClosestToMe = false;
      });
      context.read<DashboardBloc>().add(const LoadDashboardEvent());
      return;
    }

    // Request location and load nearby schools
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      final position = await LocationHelper.getCurrentLocation();

      // Load nearby schools using SchoolBloc
      context.read<SchoolBloc>().add(
            LoadNearbySchoolsEvent(
              latitude: position.latitude,
              longitude: position.longitude,
              radiusKm: 50,
              limit: 50,
            ),
          );

      setState(() {
        _isClosestToMe = true;
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('ServerFailure: ', '')),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Schools',
        // Back button will auto-detect: shows when navigated from dashboard
        actions: [
          AppIconButton(
            icon: Icons.refresh,
            onPressed: () {
              if (_isClosestToMe) {
                // Reload nearby schools
                _handleClosestToMe();
              } else {
                context.read<DashboardBloc>().add(const LoadDashboardEvent());
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            padding: AppSpacing.symmetricDirectional(
              horizontal: AppSpacing.space_16,
              vertical: AppSpacing.space_8,
            ),
            decoration: const BoxDecoration(
              color: AppColors.neutral0,
              border: Border(
                bottom: BorderSide(color: AppColors.neutral200, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: _isClosestToMe ? 'Closest to Me ✓' : 'Closest to Me',
                    variant: _isClosestToMe
                        ? ButtonVariant.primary
                        : ButtonVariant.secondary,
                    isLoading: _isLoadingLocation,
                    onPressed: _isLoadingLocation ? null : _handleClosestToMe,
                    icon: const Icon(Icons.my_location, size: 20),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: _isClosestToMe
                ? _buildNearbySchoolsList()
                : _buildRegularSchoolsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRegularSchoolsList() {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(child: AppLoader());
        } else if (state is DashboardError) {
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
                    context
                        .read<DashboardBloc>()
                        .add(const LoadDashboardEvent());
                  },
                ),
              ],
            ),
          );
        } else if (state is DashboardLoaded) {
          final schools = [
            ...state.data.featuredSchools,
            ...state.data.recentSchools
          ];
          if (schools.isEmpty) {
            return AppEmptyState(
              title: 'No schools found',
              description: 'Try refreshing to load schools',
              ctaLabel: 'Refresh',
              onCta: () {
                context
                    .read<DashboardBloc>()
                    .add(const RefreshDashboardEvent());
              },
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(const RefreshDashboardEvent());
            },
            child: ListView.builder(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              itemCount: schools.length,
              itemBuilder: (context, index) {
                final school = schools[index];
                return Padding(
                  padding:
                      AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
                  child: SchoolCard(
                    school: school.toModel(),
                    onTap: () => context.push('/schools/${school.id}'),
                  ),
                );
              },
            ),
          );
        }
        return AppEmptyState(
          title: 'No schools found',
          description: 'Pull to refresh',
          ctaLabel: 'Load Schools',
          onCta: () {
            context.read<DashboardBloc>().add(const LoadDashboardEvent());
          },
        );
      },
    );
  }

  Widget _buildNearbySchoolsList() {
    return BlocBuilder<SchoolBloc, SchoolState>(
      builder: (context, state) {
        if (state is SchoolLoading) {
          return const Center(child: AppLoader());
        } else if (state is SchoolError) {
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
                  onPressed: () => _handleClosestToMe(),
                ),
              ],
            ),
          );
        } else if (state is SchoolsListLoaded) {
          final schools = state.schools;

          if (schools.isEmpty) {
            return AppEmptyState(
              title: 'No schools nearby',
              description:
                  'No schools found within 50km. Try expanding your search radius.',
              ctaLabel: 'Show All Schools',
              onCta: () {
                setState(() {
                  _isClosestToMe = false;
                });
                context.read<DashboardBloc>().add(const LoadDashboardEvent());
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await _handleClosestToMe();
            },
            child: ListView.builder(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              itemCount: schools.length,
              itemBuilder: (context, index) {
                final school = schools[index];
                return Padding(
                  padding:
                      AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
                  child: SchoolCard(
                    school: school.toModel(),
                    onTap: () => context.push('/schools/${school.id}'),
                  ),
                );
              },
            ),
          );
        }

        return const AppEmptyState(
          title: 'No schools found',
          description: 'Tap "Closest to Me" to find nearby schools',
        );
      },
    );
  }
}
