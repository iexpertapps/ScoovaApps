import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/cards/school_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/motion.dart';
import '../../../../../core/utils/context_helper.dart';
import '../../../schools/presentation/bloc/school_bloc.dart';
import '../../../schools/domain/entities/school_extensions.dart';

enum FollowingTab { schools, people }

class FollowingListScreen extends StatefulWidget {
  const FollowingListScreen({super.key});

  @override
  State<FollowingListScreen> createState() => _FollowingListScreenState();
}

class _FollowingListScreenState extends State<FollowingListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  FollowingTab _currentTab = FollowingTab.schools;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: 0,
    );
    _tabController.addListener(_onTabChanged);

    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadFollowedItems();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      _currentTab = FollowingTab.values[_tabController.index];
    });
    _loadFollowedItems();
  }

  void _loadFollowedItems() {
    if (_currentTab == FollowingTab.schools) {
      ContextHelper.safeWithBloc<SchoolBloc>(
        context,
        (bloc) => bloc.add(
          const LoadFollowedSchoolsEvent(
            page: 1,
            pageSize: 50,
          ),
        ),
      );
    } else {
      // People following - will be implemented when API is available
      // For now, show empty state
    }
  }

  void _handleUnfollowSchool(String schoolId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unfollow School'),
        content: const Text('Are you sure you want to unfollow this school?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<SchoolBloc>().add(
                    ToggleFollowSchoolEvent(
                      schoolId: schoolId,
                      follow: false,
                    ),
                  );
              // Reload after unfollow
              Future.delayed(AppMotion.motionSpring, () {
                // 400ms
                _loadFollowedItems();
              });
            },
            child: const Text(
              'Unfollow',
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
      appBar: const AppAppBar(
        title: 'Following',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Following is a root route, so back button will be hidden automatically
      ),
      body: Column(
        children: [
          // Tabs
          Container(
            decoration: const BoxDecoration(
              color: AppColors.neutral0,
              border: Border(
                bottom: BorderSide(color: AppColors.neutral200, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Schools'),
                Tab(text: 'People'),
              ],
              labelColor: AppColors.primary600,
              unselectedLabelColor: AppColors.neutral500,
              indicatorColor: AppColors.primary600,
            ),
          ),
          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSchoolsList(),
                _buildPeopleList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolsList() {
    return BlocConsumer<SchoolBloc, SchoolState>(
      listener: (context, state) {
        if (state is SchoolFollowToggled) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.isFollowing
                    ? 'School followed successfully'
                    : 'School unfollowed successfully',
              ),
              backgroundColor: AppColors.success500,
            ),
          );
          // Reload followed schools
          _loadFollowedItems();
        } else if (state is SchoolError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error500,
            ),
          );
        }
      },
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
                  onPressed: _loadFollowedItems,
                ),
              ],
            ),
          );
        } else if (state is SchoolsListLoaded) {
          final schools = state.schools;

          if (schools.isEmpty) {
            return AppEmptyState(
              title: 'No followed schools',
              description: 'Start following schools to see them here',
              ctaLabel: 'Browse Schools',
              onCta: () => context.push('/schools'),
              illustration: const Icon(
                Icons.school_outlined,
                size: 64,
                color: AppColors.neutral500,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _loadFollowedItems();
            },
            child: ListView.builder(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              itemCount: schools.length,
              itemBuilder: (context, index) {
                final school = schools[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing4),
                  child: SchoolCard(
                    school: school.toModel(),
                    onTap: () => context.push('/schools/${school.id}'),
                    onFollow: () => _handleUnfollowSchool(school.id),
                  ),
                );
              },
            ),
          );
        }

        return AppEmptyState(
          title: 'No followed schools',
          description: 'Pull to refresh',
          ctaLabel: 'Load Schools',
          onCta: _loadFollowedItems,
        );
      },
    );
  }

  Widget _buildPeopleList() {
    // People following - API endpoint may not be available yet
    return AppEmptyState(
      title: 'No followed people',
      description: 'Start following people to see them here',
      ctaLabel: 'Browse People',
      onCta: () => context.push('/people'),
      illustration: const Icon(
        Icons.people_outline,
        size: 64,
        color: AppColors.neutral500,
      ),
    );
  }
}
