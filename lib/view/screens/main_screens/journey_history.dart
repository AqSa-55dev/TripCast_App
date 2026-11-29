import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../../controller/journey_history_controller.dart';
import '../../../model/city_search_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../components/custom_scaffold.dart';
import '../../components/custom_small_circle_button.dart';
import '../../components/custom_status_badge.dart';
import 'weather_on_route.dart';

class JourneyHistory extends StatefulWidget {
  const JourneyHistory({super.key});

  @override
  State<JourneyHistory> createState() => _JourneyHistoryState();
}

class _JourneyHistoryState extends State<JourneyHistory> {
  final JourneyHistoryController controller =
      Get.put(JourneyHistoryController());

  // Pick the right weather icon based on the weather text or status
  String _getWeatherIcon(String? weather, String? status) {
    final text = (weather ?? '').toLowerCase();
    if (text.contains('rain') || text.contains('storm')) {
      return AppAssets.cloudRainIcon;
    } else if (text.contains('clear') || text.contains('sun')) {
      return AppAssets.sunIcon;
    } else if (text.contains('partly')) {
      return AppAssets.partlyCloudyIcon;
    } else if (text.contains('cloud')) {
      return AppAssets.cloudIcon;
    }

    // Fallback based on status
    if ((status ?? '').toLowerCase() == 'suitable') {
      return AppAssets.sunIcon;
    } else if ((status ?? '').toLowerCase() == 'unfavorable') {
      return AppAssets.cloudRainIcon;
    }
    return AppAssets.cloudIcon;
  }

  // Group history items by month (e.g., "NOVEMBER 2026") while keeping original index
  Map<String, List<Map<String, dynamic>>> _groupByMonth() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final String defaultMonth =
        DateFormat('MMMM yyyy').format(DateTime.now()).toUpperCase();

    for (int i = 0; i < controller.historyList.length; i++) {
      final item = controller.historyList[i];
      final String month = (item['month'] ?? defaultMonth).toString().toUpperCase();

      grouped.putIfAbsent(month, () => []);
      grouped[month]!.add({
        'index': i,
        'data': item,
      });
    }

    return grouped;
  }

  // Ask user before deleting an entry
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.pureWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'Delete Journey?',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        content: Text(
          'Remove this journey from your history?',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.muted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteHistory(index);
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      isBackgroundGradient: true,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: Back button + Title
              Row(
                children: [
                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: Icons.arrow_back_ios_new,
                    size: 18.sp,
                    iconColor: AppColors.ink,
                    onButtonTap: () => Get.back(),
                  ),
                  SizedBox(width: 14.w),
                  Text(
                    'Journey history',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              // History list grouped by month, or empty state
              Expanded(
                child: Obx(() {
                  if (controller.historyList.isEmpty) {
                    return _buildEmptyState();
                  }

                  final grouped = _groupByMonth();
                  final months = grouped.keys.toList();

                  return ListView.builder(
                    padding: EdgeInsets.only(bottom: 16.h),
                    itemCount: months.length,
                    itemBuilder: (context, sectionIndex) {
                      final month = months[sectionIndex];
                      final entries = grouped[month]!;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              top: sectionIndex == 0 ? 0 : 12.h,
                              bottom: 10.h,
                            ),
                            child: Text(
                              month,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          ...entries.map((entry) {
                            return _buildHistoryCard(
                              entry['data'] as Map<String, dynamic>,
                              entry['index'] as int,
                            );
                          }),
                        ],
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item, int index) {
    final String from = item['from'] ?? '';
    final String to = item['to'] ?? '';
    final String date = item['date'] ?? 'Today';
    final String distance = item['distance'] ?? '';
    final String status = item['status'] ?? 'Caution';
    final String iconPath = _getWeatherIcon(item['weather'], status);

    return GestureDetector(
      onTap: () {
        Get.to(
          () => WeatherOnRoute(
            startingLocation: Result(
              name: from.isNotEmpty ? from : 'Lahore',
              latitude: item['startLat'] ?? 31.5204,
              longitude: item['startLng'] ?? 74.3587,
            ),
            destination: Result(
              name: to.isNotEmpty ? to : 'Islamabad',
              latitude: item['destLat'] ?? 33.6844,
              longitude: item['destLng'] ?? 73.0479,
            ),
            departureDateTime: DateTime.now(),
            distance: distance,
            duration: item['duration'] ?? '',
            weatherPoints: [
              Position(
                item['startLng'] ?? 74.3587,
                item['startLat'] ?? 31.5204,
              ),
              Position(
                item['destLng'] ?? 73.0479,
                item['destLat'] ?? 33.6844,
              ),
            ],
          ),
        );
      },
      onLongPress: () => _confirmDelete(index),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.soft_blue.withValues(alpha: 0.12),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Weather icon container
            Container(
              width: 44.w,
              height: 44.w,
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppColors.veryLightBlue,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Image.asset(iconPath),
            ),

            SizedBox(width: 12.w),

            // Route title + Date & Distance subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$from to $to",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    distance.isNotEmpty ? "$date · $distance" : date,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            // Status badge (Caution / Suitable / Unfavorable)
            CustomStatusBadge(status: status),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22.w),
              decoration: BoxDecoration(
                color: AppColors.veryLightBlue,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                AppAssets.cloudIcon,
                width: 44.w,
                height: 44.h,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              'No journey history yet',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Your past journeys will appear here once you check a route.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
