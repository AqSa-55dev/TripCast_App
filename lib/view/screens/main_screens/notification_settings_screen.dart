import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../utils/app_colors.dart';
import '../../components/custom_scaffold.dart';
import '../../components/custom_small_circle_button.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isBackgroundGradient: true,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: Icons.arrow_back_ios_new,
                    size: 18.sp,
                    iconColor: AppColors.ink,
                    onButtonTap: () => Get.back(),
                  ),
                  10.horizontalSpace,
                  Text(
                    'Notification settings',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),

              10.verticalSpace,

              // Push Notifications Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.h),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(22.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Push notifications',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.pureWhite,
                            ),
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'On. Alerts are sent to this phone.',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.pureWhite.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: true,
                      onChanged: (value) {},
                      activeThumbColor: AppColors.pureWhite,
                      activeTrackColor: AppColors.ink,
                    ),
                  ],
                ),
              ),

              12.verticalSpace,

              Text(
                'WHAT TO TELL ME ABOUT',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                  letterSpacing: 0.8,
                ),
              ),

              10.verticalSpace,

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(22.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.soft_blue.withValues(alpha: 0.12),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildToggleRow(
                      title: 'Rain and weather changes',
                      subtitle: 'When the forecast changes on a saved journey',
                      isEnabled: true,
                    ),
                    _buildDivider(),
                    _buildToggleRow(
                      title: 'Severe weather warnings',
                      subtitle: 'Storms, floods, heat waves and fog',
                      isEnabled: true,
                    ),
                    _buildDivider(),
                    _buildToggleRow(
                      title: 'Departure reminders',
                      subtitle: 'A nudge before your planned trip',
                      isEnabled: true,
                    ),
                    _buildDivider(),
                    _buildToggleRow(
                      title: 'AI advice ready',
                      subtitle: 'When new Gemini tips are available',
                      isEnabled: true,
                    ),
                  ],
                ),
              ),

              20.verticalSpace,

              Text(
                'REMIND ME BEFORE DEPARTURE',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                  letterSpacing: 0.8,
                ),
              ),

              10.verticalSpace,

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(5.w),
                decoration: BoxDecoration(
                  color: AppColors.veryLightBlue,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Row(
                  children: [
                    _buildTimeOption('30 min', isSelected: false),
                    _buildTimeOption('1 hour', isSelected: true),
                    _buildTimeOption('3 hours', isSelected: false),
                    _buildTimeOption('1 day', isSelected: false),
                  ],
                ),
              ),

              16.verticalSpace,
              
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: AppColors.veryLightBlue,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bedtime_outlined,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                    12.horizontalSpace,
                    Expanded(
                      child: Text(
                        'Quiet hours: no alerts from 10 PM to 6 AM, except severe weather warnings.',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.muted,
                          height: 1.4,
                        ),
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

  Widget _buildToggleRow({
    required String title,
    required String subtitle,
    required bool isEnabled,
  }) {
    return Padding(
      padding: EdgeInsetsGeometry.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                3.verticalSpace,
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          10.horizontalSpace,
          Switch(
            value: isEnabled,
            onChanged: (value) {},
            activeThumbColor: AppColors.pureWhite,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: AppColors.pureWhite,
            inactiveTrackColor: AppColors.muted.withValues(alpha: 0.45),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16.w,
      endIndent: 16.w,
      color: AppColors.softGreyBlueBorder,
    );
  }

  Widget _buildTimeOption(String label, {required bool isSelected}) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 11.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.pureWhite : AppColors.transparentBlue,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.soft_blue.withValues(alpha: 0.18),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
