import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/buttons/icon_button.dart';
import '../../../../../components/inputs/app_text_field.dart';
import '../../../../../components/cards/school_card.dart';
import '../../../../../components/cards/people_card.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/location_helper.dart';
import '../../../schools/presentation/bloc/school_bloc.dart';
import '../../../people/presentation/bloc/people_bloc.dart';
import '../../../schools/domain/entities/school_extensions.dart';
import '../models/search_filters.dart';

enum SearchTab { schools, people }

class SearchResultsScreen extends StatefulWidget {
  final String? initialQuery;
  final SearchTab? initialTab;
  final SearchFilters? filters;

  const SearchResultsScreen({
    super.key,
    this.initialQuery,
    this.initialTab,
    this.filters,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  SearchTab _currentTab = SearchTab.schools;
  String _currentQuery = '';
  bool _hasSearched = false;
  SearchFilters? _currentFilters;
  bool _isClosestToMe = false;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab?.index ?? 0,
    );
    _tabController.addListener(_onTabChanged);

    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
      _currentQuery = widget.initialQuery!;
      _hasSearched = true;
    }

    _currentFilters = widget.filters;
    _currentTab = widget.initialTab ?? SearchTab.schools;

    if (_hasSearched) {
      _performSearch();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      _currentTab = SearchTab.values[_tabController.index];
    });
    if (_hasSearched && _currentQuery.isNotEmpty) {
      _performSearch();
    }
  }

  void _performSearch() {
    // If "Closest to Me" is enabled, use location-based search
    if (_isClosestToMe && _currentTab == SearchTab.schools) {
      _performLocationSearch();
      return;
    }

    if (_currentQuery.trim().isEmpty || _currentQuery.trim().length < 2) {
      return;
    }

    setState(() {
      _hasSearched = true;
    });

    if (_currentTab == SearchTab.schools) {
      context.read<SchoolBloc>().add(
            SearchSchoolsEvent(
              query: _currentQuery.trim(),
              page: 1,
              pageSize: 20,
              refresh: true,
            ),
          );
    } else {
      context.read<PeopleBloc>().add(
            SearchPeopleEvent(
              query: _currentQuery.trim(),
              page: 1,
              pageSize: 20,
            ),
          );
    }
  }

  Future<void> _performLocationSearch() async {
    setState(() {
      _isLoadingLocation = true;
      _hasSearched = true;
    });

    try {
      final position = await LocationHelper.getCurrentLocation();

      context.read<SchoolBloc>().add(
            LoadNearbySchoolsEvent(
              latitude: position.latitude,
              longitude: position.longitude,
              radiusKm: 50,
              limit: 50,
              country: _currentFilters?.country,
              city: _currentFilters?.city,
            ),
          );

      setState(() {
        _isLoadingLocation = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('ServerFailure: ', '')),
            backgroundColor: AppColors.error500,
          ),
        );
      }
    }
  }

  Future<void> _toggleClosestToMe() async {
    if (_isClosestToMe) {
      // Turn off - perform regular search if query exists
      setState(() {
        _isClosestToMe = false;
      });
      if (_currentQuery.trim().isNotEmpty) {
        _performSearch();
      }
    } else {
      // Turn on - request location and search
      await _performLocationSearch();
      setState(() {
        _isClosestToMe = true;
      });
    }
  }

  void _handleSearch(String query) {
    setState(() {
      _currentQuery = query;
    });
    _performSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Search',
        // Back button will auto-detect: shows when navigated from dashboard
        actions: [
          AppIconButton(
            icon: Icons.filter_list,
            onPressed: () {
              context.push('/search/filters', extra: {
                'query': _currentQuery,
                'tab': _currentTab,
                'filters': _currentFilters,
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: AppSpacing.allDirectional(AppSpacing.space_16),
            decoration: const BoxDecoration(
              color: AppColors.neutral0,
              border: Border(
                bottom: BorderSide(color: AppColors.neutral200, width: 1),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Search',
                        controller: _searchController,
                        hint: 'Search schools or people...',
                        prefixIcon: const Icon(Icons.search),
                        enabled: !_isClosestToMe,
                        onChanged: (value) {
                          setState(() {
                            _currentQuery = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing2),
                    AppButton(
                      label: 'Search',
                      variant: ButtonVariant.primary,
                      onPressed: _isClosestToMe
                          ? null
                          : () => _handleSearch(_currentQuery),
                    ),
                  ],
                ),
                if (_currentTab == SearchTab.schools) ...[
                  const SizedBox(height: AppSpacing.spacing2),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: _isClosestToMe
                              ? 'Closest to Me (Active)'
                              : 'Closest to Me',
                          variant: _isClosestToMe
                              ? ButtonVariant.primary
                              : ButtonVariant.secondary,
                          icon: Icon(_isClosestToMe
                              ? Icons.location_on
                              : Icons.location_on_outlined),
                          isLoading: _isLoadingLocation,
                          onPressed:
                              _isLoadingLocation ? null : _toggleClosestToMe,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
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
          // Results
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSchoolsResults(),
                _buildPeopleResults(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolsResults() {
    if (!_hasSearched) {
      return const AppEmptyState(
        title: 'Search Schools',
        description: 'Enter a search query to find schools',
        illustration: Icon(
          Icons.search,
          size: 64,
          color: AppColors.neutral500,
        ),
      );
    }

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
                  onPressed: _performSearch,
                ),
              ],
            ),
          );
        } else if (state is SchoolsListLoaded) {
          final schools = state.schools;

          if (schools.isEmpty) {
            return AppEmptyState(
              title: 'No schools found',
              description: 'Try a different search query',
              ctaLabel: 'Clear Search',
              onCta: () {
                setState(() {
                  _searchController.clear();
                  _currentQuery = '';
                  _hasSearched = false;
                });
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _performSearch();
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
          title: 'Search Schools',
          description: 'Enter a search query to find schools',
        );
      },
    );
  }

  Widget _buildPeopleResults() {
    if (!_hasSearched) {
      return const AppEmptyState(
        title: 'Search People',
        description: 'Enter a search query to find people',
        illustration: Icon(
          Icons.search,
          size: 64,
          color: AppColors.neutral500,
        ),
      );
    }

    return BlocBuilder<PeopleBloc, PeopleState>(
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
                  onPressed: _performSearch,
                ),
              ],
            ),
          );
        } else if (state is PeopleListLoaded) {
          final people = state.people;

          if (people.isEmpty) {
            return AppEmptyState(
              title: 'No people found',
              description: 'Try a different search query',
              ctaLabel: 'Clear Search',
              onCta: () {
                setState(() {
                  _searchController.clear();
                  _currentQuery = '';
                  _hasSearched = false;
                });
              },
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _performSearch();
            },
            child: ListView.builder(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              itemCount: people.length,
              itemBuilder: (context, index) {
                final person = people[index];
                return Padding(
                  padding:
                      AppSpacing.onlyDirectional(bottom: AppSpacing.space_16),
                  child: PeopleCard(
                    name: person.name,
                    role: person.title,
                    imageUrl: person.imageUrl,
                    schoolName: person.schoolName,
                    onTap: () => context.push('/people/${person.id}'),
                  ),
                );
              },
            ),
          );
        }

        return const AppEmptyState(
          title: 'Search People',
          description: 'Enter a search query to find people',
        );
      },
    );
  }
}
