import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../../theme/typography.dart';
import '../../theme/radius.dart';
import 'app_card.dart';

/// PeopleCard component (Organism)
/// Composition: Card + Avatar + Text + Metadata
/// 
/// Props:
/// - name: String (required)
/// - role: String?
/// - imageUrl: String?
/// - onTap: VoidCallback?
/// 
/// Customization:
/// - All styling uses design tokens
class PeopleCard extends StatelessWidget {
  final String name;
  final String? role;
  final String? imageUrl;
  final VoidCallback? onTap;
  final String? schoolName;

  const PeopleCard({
    super.key,
    required this.name,
    this.role,
    this.imageUrl,
    this.onTap,
    this.schoolName,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: CardVariant.elevated,
      onTap: onTap,
      child: Row(
        children: [
          // Avatar
          ClipRRect(
            borderRadius: AppRadius.all(AppRadius.full),
            child: imageUrl != null
                ? Image.network(
                    imageUrl!,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildDefaultAvatar();
                    },
                  )
                : _buildDefaultAvatar(),
          ),
          const SizedBox(width: AppSpacing.spacing4),
          
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.h4(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (role != null) ...[
                  const SizedBox(height: AppSpacing.spacing1),
                  Text(
                    role!,
                    style: AppTypography.caption(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (schoolName != null) ...[
                  const SizedBox(height: AppSpacing.spacing1),
                  Row(
                    children: [
                      const Icon(
                        Icons.school,
                        size: 14,
                        color: AppColors.neutral500,
                      ),
                      const SizedBox(width: AppSpacing.spacing1),
                      Expanded(
                        child: Text(
                          schoolName!,
                          style: AppTypography.caption(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Arrow
          const Icon(
            Icons.chevron_right,
            color: AppColors.neutral500,
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 60,
      height: 60,
      color: AppColors.neutral200,
      child: const Icon(
        Icons.person,
        size: 30,
        color: AppColors.neutral500,
      ),
    );
  }
}

/// Example usage widget
class PeopleCardExample extends StatelessWidget {
  const PeopleCardExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('People Card Example')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.spacing4),
        child: Column(
          children: [
            PeopleCard(
              name: 'John Doe',
              role: 'Principal',
              schoolName: 'International School',
              onTap: () {
                debugPrint('People tapped');
              },
            ),
            const SizedBox(height: AppSpacing.spacing4),
            const PeopleCard(
              name: 'Jane Smith',
              role: 'Teacher',
              schoolName: 'Example Academy',
            ),
          ],
        ),
      ),
    );
  }
}

