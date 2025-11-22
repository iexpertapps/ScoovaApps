import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../domain/models/school_model.dart';
import '../buttons/icon_button.dart';
import 'app_card.dart';

/// SchoolCard component (Organism)
/// Composition: Card + Avatar + Text + Rating + Actions
/// 
/// Props:
/// - school: SchoolModel (required)
/// - onTap: VoidCallback?
/// - onFollow: VoidCallback?
/// 
/// Customization:
/// - All styling uses design tokens
class SchoolCard extends StatelessWidget {
  final SchoolModel school;
  final VoidCallback? onTap;
  final VoidCallback? onFollow;

  const SchoolCard({
    super.key,
    required this.school,
    this.onTap,
    this.onFollow,
  });

  String _getLocationText() {
    if (school.city != null && school.country != null) {
      return '${school.city}, ${school.country}';
    } else if (school.city != null) {
      return school.city!;
    } else if (school.country != null) {
      return school.country!;
    }
    return 'Location not available';
  }

  String _getDistanceText() {
    if (school.distanceKm != null) {
      if (school.distanceKm! < 1) {
        return '${(school.distanceKm! * 1000).toStringAsFixed(0)}m away';
      }
      return '${school.distanceKm!.toStringAsFixed(1)}km away';
    }
    return '';
  }

  Widget _buildRating() {
    if (school.averageRating == null) {
      return Text(
        'No ratings yet',
        style: AppTypography.caption(),
      );
    }

    return Row(
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < school.averageRating!.round()
                ? Icons.star
                : Icons.star_border,
            size: 16,
            color: AppColors.warning500,
          );
        }),
        const SizedBox(width: AppSpacing.spacing2),
        Text(
          school.averageRating!.toStringAsFixed(1),
          style: AppTypography.caption(
            fontWeight: AppTypography.medium,
          ),
        ),
        if (school.reviewCount != null && school.reviewCount! > 0) ...[
          const SizedBox(width: AppSpacing.spacing2),
          Text(
            '(${school.reviewCount})',
            style: AppTypography.caption(),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: CardVariant.elevated,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // School Image/Avatar
              ClipRRect(
                borderRadius: AppRadius.all(AppRadius.medium),
                child: school.imageUrls != null && school.imageUrls!.isNotEmpty
                    ? Image.network(
                        school.imageUrls!.first,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 80,
                            height: 80,
                            color: AppColors.neutral200,
                            child: const Icon(
                              Icons.school,
                              size: 40,
                              color: AppColors.neutral500,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 80,
                        height: 80,
                        color: AppColors.neutral200,
                        child: const Icon(
                          Icons.school,
                          size: 40,
                          color: AppColors.neutral500,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              
              // School Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      school.name,
                      style: AppTypography.h4(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.neutral500,
                        ),
                        const SizedBox(width: AppSpacing.spacing1),
                        Expanded(
                          child: Text(
                            _getLocationText(),
                            style: AppTypography.caption(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (school.distanceKm != null) ...[
                      const SizedBox(height: AppSpacing.spacing1),
                      Text(
                        _getDistanceText(),
                        style: AppTypography.caption(
                          color: AppColors.primary500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // Follow Button
              if (onFollow != null)
                AppIconButton(
                  icon: school.isFollowing == true
                      ? Icons.favorite
                      : Icons.favorite_border,
                  iconColor: school.isFollowing == true
                      ? AppColors.error500
                      : AppColors.neutral500,
                  onPressed: onFollow,
                  size: 40,
                ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.spacing4),
          
          // Rating
          _buildRating(),
          
          // Programs/Facilities (optional)
          if (school.programs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.spacing4),
            Wrap(
              spacing: AppSpacing.spacing2,
              runSpacing: AppSpacing.spacing2,
              children: school.programs.take(3).map((program) {
                return Container(
                  padding: AppSpacing.symmetric(
                    horizontal: AppSpacing.spacing2,
                    vertical: AppSpacing.spacing1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary50,
                    borderRadius: AppRadius.all(AppRadius.small),
                  ),
                  child: Text(
                    program,
                    style: AppTypography.caption(
                      color: AppColors.primary700,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Example usage widget
class SchoolCardExample extends StatelessWidget {
  const SchoolCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    final exampleSchool = SchoolModel(
      id: '1',
      name: 'International School of Example',
      city: 'London',
      country: 'UK',
      programs: ['IB', 'A-Levels', 'IGCSE'],
      facilities: ['Library', 'Sports Hall'],
      averageRating: 4.5,
      reviewCount: 23,
      distanceKm: 2.5,
      isFollowing: false,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('School Card Example')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: SchoolCard(
          school: exampleSchool,
          onTap: () {
            debugPrint('School tapped');
          },
          onFollow: () {
            debugPrint('Follow tapped');
          },
        ),
      ),
    );
  }
}

