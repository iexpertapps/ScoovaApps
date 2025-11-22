import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/radius.dart';
import '../lists/app_list_item.dart' show AppListItem;

/// Specialized list item for people
/// Uses AppListItem internally with people-specific styling
class PeopleListItem extends StatelessWidget {
  final String name;
  final String? role;
  final String? imageUrl;
  final VoidCallback? onTap;

  const PeopleListItem({
    super.key,
    required this.name,
    this.role,
    this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppListItem(
      title: name,
      subtitle: role,
      leading: ClipRRect(
        borderRadius: AppRadius.all(AppRadius.full),
        child: imageUrl != null
            ? Image.network(
                imageUrl!,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildDefaultAvatar();
                },
              )
            : _buildDefaultAvatar(),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.neutral500,
      ),
      onTap: onTap,
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 40,
      height: 40,
      color: AppColors.neutral200,
      child: const Icon(
        Icons.person,
        size: 20,
        color: AppColors.neutral500,
      ),
    );
  }
}

