import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/cards/school_card.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/typography/section_header.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/school_bloc.dart';
import '../../../../../domain/models/school_model.dart';

class SchoolProfileScreen extends StatefulWidget {
  final String schoolId;

  const SchoolProfileScreen({super.key, required this.schoolId});

  @override
  State<SchoolProfileScreen> createState() => _SchoolProfileScreenState();
}

class _SchoolProfileScreenState extends State<SchoolProfileScreen> {
  bool? _isFollowing;

  @override
  Widget build(BuildContext context) {
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    // Load school profile and check follow status on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ContextHelper.safeWithBloc<SchoolBloc>(
          context,
          (bloc) {
            bloc.add(LoadSchoolProfileEvent(widget.schoolId));
            bloc.add(CheckFollowStatusEvent(widget.schoolId));
          },
        );
      }
    });

    return Scaffold(
      appBar: const AppAppBar(title: 'School Profile'),
      body: BlocConsumer<SchoolBloc, SchoolState>(
        listener: (context, state) {
          if (state is SchoolFollowToggled) {
            setState(() {
              _isFollowing = state.isFollowing;
            });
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
          } else if (state is FollowStatusChecked) {
            setState(() {
              _isFollowing = state.isFollowing;
            });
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
                    onPressed: () {
                      context
                          .read<SchoolBloc>()
                          .add(LoadSchoolProfileEvent(widget.schoolId));
                    },
                  ),
                ],
              ),
            );
          } else if (state is SchoolLoaded) {
            final school = state.school;
            // Convert School entity to SchoolModel for SchoolCard
            final schoolModel = SchoolModel(
              id: school.id,
              name: school.name,
              description: school.description,
              location: school.latitude != null && school.longitude != null
                  ? LocationModel(
                      latitude: school.latitude!,
                      longitude: school.longitude!,
                    )
                  : null,
              country: school.country,
              city: school.city,
              address: null,
              website: school.website,
              email: school.email,
              phone: school.phone,
              programs: school.programs ?? [],
              facilities: school.facilities ?? [],
              imageUrls: school.imageUrl != null ? [school.imageUrl!] : null,
              followerCount: null,
              reviewCount: school.reviewsCount,
              averageRating: school.averageRating,
              isFollowing: _isFollowing,
              isClaimed: null,
              distanceKm: school.distanceKm,
              distanceMiles: null,
            );
            return SingleChildScrollView(
              padding: AppSpacing.allDirectional(AppSpacing.space_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SchoolCard(
                    school: schoolModel,
                    onFollow: () {
                      final shouldFollow = _isFollowing != true;
                      context.read<SchoolBloc>().add(
                            ToggleFollowSchoolEvent(
                              schoolId: widget.schoolId,
                              follow: shouldFollow,
                            ),
                          );
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing6),
                  const SectionHeader(
                    title: 'Actions',
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: _isFollowing == true ? 'Unfollow' : 'Follow',
                    variant: _isFollowing == true
                        ? ButtonVariant.secondary
                        : ButtonVariant.primary,
                    icon: Icon(
                      _isFollowing == true
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 20,
                    ),
                    onPressed: () {
                      final shouldFollow = _isFollowing != true;
                      context.read<SchoolBloc>().add(
                            ToggleFollowSchoolEvent(
                              schoolId: widget.schoolId,
                              follow: shouldFollow,
                            ),
                          );
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Submit Review',
                    variant: ButtonVariant.primary,
                    onPressed: () {
                      context.push('/schools/${widget.schoolId}/review');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'View Reviews',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      context.push('/schools/${widget.schoolId}/reviews');
                    },
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  AppButton(
                    label: 'Claim This School',
                    variant: ButtonVariant.secondary,
                    onPressed: () {
                      context.push('/schools/${widget.schoolId}/claim');
                    },
                  ),
                ],
              ),
            );
          }
          return const Center(child: AppLoader());
        },
      ),
    );
  }
}
