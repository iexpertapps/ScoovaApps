import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import '../../domain/models/school_model.dart';
import '../lists/app_list_item.dart' show AppListItem;

/// Specialized list item for schools
/// Uses AppListItem internally with school-specific styling
class SchoolListItem extends StatelessWidget {
  final SchoolModel school;
  final VoidCallback? onTap;

  const SchoolListItem({
    super.key,
    required this.school,
    this.onTap,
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

  @override
  Widget build(BuildContext context) {
    return AppListItem(
      title: school.name,
      subtitle: _getLocationText(),
      leading: ClipRRect(
        borderRadius: AppRadius.all(AppRadius.full),
        child: school.imageUrls != null && school.imageUrls!.isNotEmpty
            ? Image.network(
                school.imageUrls!.first,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 40,
                    height: 40,
                    color: AppColors.neutral200,
                    child: const Icon(
                      Icons.school,
                      size: 20,
                      color: AppColors.neutral500,
                    ),
                  );
                },
              )
            : Container(
                width: 40,
                height: 40,
                color: AppColors.neutral200,
                child: const Icon(
                  Icons.school,
                  size: 20,
                  color: AppColors.neutral500,
                ),
              ),
      ),
      trailing: school.averageRating != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star,
                  size: 16,
                  color: AppColors.warning500,
                ),
                const SizedBox(width: AppSpacing.spacing1),
                Text(
                  school.averageRating!.toStringAsFixed(1),
                  style: AppTypography.caption(),
                ),
              ],
            )
          : null,
      onTap: onTap,
    );
  }
}

