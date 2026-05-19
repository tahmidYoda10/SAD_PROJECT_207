import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primaryWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left),
          color: AppColors.black,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Announcement', style: AppTextStyles.h4),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.grey200),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notifProvider, _) {
              if (notifProvider.notifications.isEmpty) {
                return const SizedBox();
              }
              return TextButton.icon(
                onPressed: () {
                  final authProvider = context.read<AuthProvider>();
                  if (authProvider.currentUser != null) {
                    notifProvider.markAllAsRead(
                      authProvider.currentUser!.userId,
                    );
                  }
                },
                icon: const Icon(
                  Iconsax.tick_circle,
                  size: AppConstants.iconS,
                  color: AppColors.primaryLime,
                ),
                label: Text(
                  'All Done',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primaryLime,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<NotificationProvider, AuthProvider>(
        builder: (context, notifProvider, authProvider, _) {
          if (notifProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryLime,
              ),
            );
          }

          if (notifProvider.notifications.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            itemCount: notifProvider.notifications.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: AppConstants.spaceS),
            itemBuilder: (context, index) {
              final notification = notifProvider.notifications[index];
              return _NotificationTile(
                notification: notification,
                onTap: () {
                  if (!notification.isRead) {
                    notifProvider.markAsRead(
                        notification.notificationId);
                  }
                },
                onDismiss: () {
                  notifProvider.deleteNotification(
                      notification.notificationId);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.padding2XL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.padding2XL),
              decoration: BoxDecoration(
                color: AppColors.moodCalm,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.notification,
                size: 64,
                color: AppColors.primaryLime,
              ),
            ),
            const SizedBox(height: AppConstants.space2XL),
            Text(
              'No Notifications for u loner',
              style: AppTextStyles.h3,
            ),
            const SizedBox(height: AppConstants.spaceM),
            Text(
              'Engagement will appear here',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.greyMedium,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}


class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  IconData _getNotificationIcon() {
    switch (notification.type) {
      case NotificationType.like:
        return Iconsax.heart5;
      case NotificationType.comment:
        return Iconsax.message;
      case NotificationType.system:
        return Iconsax.info_circle;
    }
  }

  Color _getNotificationColor() {
    switch (notification.type) {
      case NotificationType.like:
        return AppColors.error;
      case NotificationType.comment:
        return AppColors.primaryLime;
      case NotificationType.system:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = _getNotificationColor();
    final notifIcon = _getNotificationIcon();

    return Dismissible(
      key: Key(notification.notificationId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppConstants.paddingL),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: const Icon(
          Iconsax.trash,
          color: AppColors.error,
        ),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(AppConstants.paddingL),
          decoration: BoxDecoration(
            color: notification.isRead
                ? AppColors.primaryWhite
                : AppColors.primaryLime.withOpacity(0.05),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            border: Border.all(
              color: notification.isRead
                  ? AppColors.grey200
                  : AppColors.primaryLime.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar + icon badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: AppConstants.avatarS / 2,
                    backgroundImage:
                    NetworkImage(notification.fromUserAvatar),
                    backgroundColor: AppColors.grey200,
                    onBackgroundImageError: (_, __) {},
                  ),
                  Positioned(
                    bottom: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: iconColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryWhite,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        notifIcon,
                        size: 10,
                        color: AppColors.primaryWhite,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppConstants.spaceL),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.getMessage(),
                      style: AppTextStyles.bodySmall.copyWith(
                        fontWeight: notification.isRead
                            ? FontWeight.w400
                            : FontWeight.w600,
                        color: notification.isRead
                            ? AppColors.grey700
                            : AppColors.black,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXS),
                    Row(
                      children: [
                        Icon(
                          Iconsax.clock,
                          size: 10,
                          color: AppColors.grey400,
                        ),
                        const SizedBox(width: AppConstants.spaceXS),
                        Text(
                          timeago.format(
                            notification.timestamp,
                            locale: 'en_short',
                          ),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.grey400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Unread indicator dot
              if (!notification.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryLime,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}