import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_small_circle_button.dart';
import 'package:trip_cast/model/notification_model.dart';

// Adjust this import if your NotificationService is in a different folder.
import 'package:trip_cast/services/firebase_services/notification_services.dart';

import '../../components/custom_scaffold.dart';
import 'notification_settings_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService notificationService = NotificationService();
  IconData getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'weather_alert':
      case 'warning':
      case 'unfavourable':
        return Icons.warning_amber_rounded;

      case 'ai_advice':
      case 'gemini':
      case 'recommendation':
        return Icons.auto_awesome_outlined;

      case 'departure_reminder':
      case 'reminder':
        return Icons.access_time;

      case 'weather_update':
      case 'weather':
      case 'caution':
        return Icons.cloud_outlined;

      case 'suitable':
      case 'success':
        return Icons.check_circle_outline;

      default:
        return Icons.notifications_outlined;
    }
  }

  Color getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'weather_alert':
      case 'warning':
      case 'unfavourable':
        return AppColors.red;

      case 'departure_reminder':
      case 'reminder':
        return AppColors.orange;

      case 'suitable':
      case 'success':
        return AppColors.green;

      default:
        return AppColors.primary;
    }
  }

  String formatNotificationTime(DateTime? date) {
    if (date == null) return 'Just now';

    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      final hour = date.hour > 12
          ? date.hour - 12
          : date.hour == 0
          ? 12
          : date.hour;

      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$hour:$minute $period';
    }

    if (now.difference(date).inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  Widget notificationCard(NotificationModel notification) {
    final iconColor = getNotificationColor(notification.type);
    final isUnread = !notification.isRead;

    return InkWell(
      onTap: () async {
        if (isUnread) {
          await notificationService.markAsRead(notification.id);
        }
      },
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: isUnread ? AppColors.pureWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: isUnread
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ]
              : [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 44.h,
              width: 44.w,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                getNotificationIcon(notification.type),
                color: iconColor,
                size: 23.sp,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        formatNotificationTime(notification.createdAt),
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                  6.verticalSpace,
                  Text(
                    notification.body,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.sp,
                      height: 1.5,
                    ),
                  ),
                  if (isUnread) ...[
                    8.verticalSpace,
                    Row(
                      children: [
                        Container(
                          height: 6.h,
                          width: 6.w,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        5.horizontalSpace,
                        Text(
                          'New',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isBackgroundGradient: true,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              12.verticalSpace,
              Row(
                children: [
                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: Icons.chevron_left_outlined,
                    iconColor: AppColors.ink,
                    onButtonTap: () {
                      Get.back();
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Notifications',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: Icons.settings_outlined,
                    iconColor: AppColors.ink,
                    onButtonTap: () {Get.to(()=>NotificationSettingsScreen());},
                  ),
                ],
              ),
              24.verticalSpace,

              Expanded(
                child: StreamBuilder<List<NotificationModel>>(
                  stream: notificationService.getNotifications(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Unable to load notifications.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13.sp,
                          ),
                        ),
                      );
                    }

                    if (snapshot.connectionState ==
                        ConnectionState.waiting &&
                        !snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final notifications = snapshot.data ?? [];

                    final unreadCount =
                        notifications.where((item) => !item.isRead).length;

                    final today = DateTime.now();

                    final todayNotifications = notifications.where((item) {
                      final date = item.createdAt;
                      return date != null &&
                          date.year == today.year &&
                          date.month == today.month &&
                          date.day == today.day;
                    }).toList();

                    final earlierNotifications =
                    notifications.where((item) {
                      final date = item.createdAt;
                      return date == null ||
                          date.year != today.year ||
                          date.month != today.month ||
                          date.day != today.day;
                    }).toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              unreadCount == 0
                                  ? 'You are all caught up'
                                  : '$unreadCount unread notifications',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppColors.muted,
                              ),
                            ),
                            if (unreadCount > 0)
                              InkWell(
                                onTap: () async {
                                  await notificationService.markAllAsRead();
                                },
                                child: Text(
                                  'Mark all as read',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        22.verticalSpace,
                        Expanded(
                          child: notifications.isEmpty
                              ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.notifications_none_rounded,
                                  size: 45.sp,
                                  color: AppColors.muted,
                                ),
                                12.verticalSpace,
                                Text(
                                  'No notifications yet',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          )
                              : ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              if (todayNotifications.isNotEmpty) ...[
                                Text(
                                  'Today',
                                  style: TextStyle(
                                    color: AppColors.muted_grey,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                12.verticalSpace,
                                ...todayNotifications.map(
                                      (notification) =>
                                      notificationCard(notification),
                                ),
                              ],
                              if (earlierNotifications.isNotEmpty) ...[
                                12.verticalSpace,
                                Text(
                                  'Earlier',
                                  style: TextStyle(
                                    color: AppColors.ink,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                12.verticalSpace,
                                ...earlierNotifications.map(
                                      (notification) =>
                                      notificationCard(notification),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}