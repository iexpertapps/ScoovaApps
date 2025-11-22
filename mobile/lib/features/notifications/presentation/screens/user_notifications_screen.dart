import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../components/navigation/app_app_bar.dart';
import '../../../../../components/buttons/app_button.dart';
import '../../../../../components/loaders/app_loader.dart';
import '../../../../../components/feedback/empty_state.dart';
import '../../../../../theme/spacing.dart';
import '../../../../../theme/typography.dart';
import '../../../../../theme/colors.dart';
import '../../../../../theme/radius.dart';
import '../../../../../core/utils/context_helper.dart';
import '../bloc/notifications_bloc.dart';
import '../../domain/entities/notification.dart' as domain;

enum NotificationFilter { all, unread }

class UserNotificationsScreen extends StatefulWidget {
  const UserNotificationsScreen({super.key});

  @override
  State<UserNotificationsScreen> createState() =>
      _UserNotificationsScreenState();
}

class _UserNotificationsScreenState extends State<UserNotificationsScreen> {
  NotificationFilter _currentFilter = NotificationFilter.all;
  int _currentPage = 1;
  final List<domain.Notification> _notifications = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    // Fix: Use safe context access to prevent "Could not find the correct Provider" errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadNotifications();
      }
    });
  }

  void _loadNotifications({bool refresh = false}) {
    if (refresh) {
      setState(() {
        _currentPage = 1;
        _notifications.clear();
        _hasMore = true;
      });
    }

    ContextHelper.safeWithBloc<NotificationsBloc>(
      context,
      (bloc) => bloc.add(
        LoadNotificationsEvent(
          page: _currentPage,
          pageSize: 20,
          unreadOnly: _currentFilter == NotificationFilter.unread,
        ),
      ),
    );
  }

  void _handleFilterChange(NotificationFilter filter) {
    if (_currentFilter != filter) {
      setState(() {
        _currentFilter = filter;
      });
      _loadNotifications(refresh: true);
    }
  }

  void _handleMarkAsRead(String notificationId) {
    ContextHelper.safeWithBloc<NotificationsBloc>(
      context,
      (bloc) => bloc.add(MarkAsReadEvent(notificationId)),
    );
  }

  void _handleMarkAllAsRead() {
    ContextHelper.safeWithBloc<NotificationsBloc>(
      context,
      (bloc) => bloc.add(MarkAllAsReadEvent()),
    );
  }

  void _handleNotificationTap(domain.Notification notification) {
    // Mark as read if unread
    if (!notification.isRead) {
      _handleMarkAsRead(notification.id);
    }

    // Handle deep linking based on notification type and data
    if (notification.data != null) {
      final data = notification.data!;

      switch (notification.type) {
        case 'review':
          if (data['review_id'] != null) {
            // Navigate to review detail
            // context.go('/reviews/${data['review_id']}');
          }
          break;
        case 'school':
          if (data['school_id'] != null) {
            context.push('/schools/${data['school_id']}');
          }
          break;
        case 'person':
          if (data['person_id'] != null) {
            context.push('/people/${data['person_id']}');
          }
          break;
        case 'survey':
          if (data['survey_id'] != null) {
            context.go('/surveys/${data['survey_id']}/result');
          }
          break;
        case 'subscription':
          context.go('/subscription');
          break;
        default:
          // No navigation for unknown types
          break;
      }
    }
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'review':
        return Icons.rate_review;
      case 'school':
        return Icons.school;
      case 'person':
        return Icons.person;
      case 'survey':
        return Icons.assignment;
      case 'subscription':
        return Icons.card_membership;
      case 'claim':
        return Icons.verified;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'review':
        return AppColors.primary500;
      case 'school':
        return AppColors.info500;
      case 'person':
        return AppColors.primary600;
      case 'survey':
        return AppColors.warning500;
      case 'subscription':
        return AppColors.success500;
      case 'claim':
        return AppColors.info500;
      default:
        return AppColors.neutral500;
    }
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Notifications',
        // Fix: Removed forceHideBackButton - auto-detection handles root routes
        // Notifications is a root route, so back button will be hidden automatically
        actions: [
          AppButton(
            label: 'Mark All Read',
            variant: ButtonVariant.text,
            onPressed: _handleMarkAllAsRead,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            decoration: const BoxDecoration(
              color: AppColors.neutral0,
              border: Border(
                bottom: BorderSide(color: AppColors.neutral200, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterTab(
                    'All',
                    NotificationFilter.all,
                  ),
                ),
                Expanded(
                  child: _buildFilterTab(
                    'Unread',
                    NotificationFilter.unread,
                  ),
                ),
              ],
            ),
          ),
          // Notifications List
          Expanded(
            child: BlocConsumer<NotificationsBloc, NotificationsState>(
              listener: (context, state) {
                if (state is NotificationsLoaded) {
                  setState(() {
                    if (_currentPage == 1) {
                      _notifications.clear();
                    }
                    _notifications.addAll(state.notifications);
                    _hasMore = state.notifications.length == 20;
                    _isLoadingMore = false;
                  });
                } else if (state is NotificationMarkedAsRead ||
                    state is AllNotificationsMarkedAsRead) {
                  // Reload notifications after marking as read
                  _loadNotifications(refresh: true);
                } else if (state is NotificationsError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error500,
                    ),
                  );
                  setState(() {
                    _isLoadingMore = false;
                  });
                }
              },
              builder: (context, state) {
                if (state is NotificationsLoading && _notifications.isEmpty) {
                  return const Center(child: AppLoader());
                } else if (state is NotificationsError &&
                    _notifications.isEmpty) {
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
                          onPressed: () => _loadNotifications(refresh: true),
                        ),
                      ],
                    ),
                  );
                } else if (_notifications.isEmpty) {
                  return AppEmptyState(
                    title: _currentFilter == NotificationFilter.unread
                        ? 'No unread notifications'
                        : 'No notifications',
                    description: _currentFilter == NotificationFilter.unread
                        ? 'You\'re all caught up!'
                        : 'You don\'t have any notifications yet',
                    illustration: const Icon(
                      Icons.notifications_none,
                      size: 64,
                      color: AppColors.neutral500,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    _loadNotifications(refresh: true);
                  },
                  child: ListView.builder(
                    padding: AppSpacing.allDirectional(AppSpacing.space_16),
                    itemCount: _notifications.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _notifications.length) {
                        // Load more indicator
                        if (!_isLoadingMore) {
                          setState(() {
                            _isLoadingMore = true;
                            _currentPage++;
                          });
                          _loadNotifications();
                        }
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.spacing4),
                            child: AppLoader(),
                          ),
                        );
                      }

                      final notification = _notifications[index];
                      return _buildNotificationItem(notification);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, NotificationFilter filter) {
    final isSelected = _currentFilter == filter;
    return Semantics(
      label: 'Filter: $label',
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => _handleFilterChange(filter),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.spacing4,
            horizontal: AppSpacing.spacing2,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary600 : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodyM(
              color: isSelected ? AppColors.primary600 : AppColors.neutral500,
              fontWeight:
                  isSelected ? AppTypography.semiBold : AppTypography.regular,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem(domain.Notification notification) {
    final iconColor = _getNotificationColor(notification.type);
    final icon = _getNotificationIcon(notification.type);

    return Semantics(
      label: '${notification.title}. ${notification.message}',
      button: true,
      child: InkWell(
        onTap: () => _handleNotificationTap(notification),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.spacing2),
          padding: AppSpacing.allDirectional(AppSpacing.space_16),
          decoration: BoxDecoration(
            color:
                notification.isRead ? AppColors.neutral0 : AppColors.primary50,
            borderRadius: AppRadius.all(AppRadius.radius_8),
            border: Border.all(
              color: notification.isRead
                  ? AppColors.neutral200
                  : AppColors.primary100,
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: AppRadius.all(AppRadius.radius_16),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTypography.bodyM(
                              fontWeight: notification.isRead
                                  ? AppTypography.regular
                                  : AppTypography.semiBold,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary600,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.spacing1),
                    Text(
                      notification.message,
                      style: AppTypography.caption(
                        color: AppColors.neutral500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.spacing2),
                    Text(
                      _formatTimeAgo(notification.createdAt),
                      style: AppTypography.caption(
                        color: AppColors.neutral500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
