import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:intl/intl.dart';
import 'package:trip_cast/utils/app_assets.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_small_circle_button.dart';

import '../../../controller/recommendation_controller.dart';
import '../../../controller/saved_journeys_controller.dart';
import '../../../controller/weather_controller.dart';
import '../../components/custom_button.dart';
import '../../components/custom_scaffold.dart';
import 'bottom_nav_screens/bottom_nav_home.dart';
import 'bottom_nav_screens/saved_journeys.dart';

class AiTravelRecommendations extends StatefulWidget {
  const AiTravelRecommendations({super.key});

  @override
  State<AiTravelRecommendations> createState() =>
      _AiTravelRecommendationsState();
}

class _AiTravelRecommendationsState extends State<AiTravelRecommendations> {
  final RecommendationController controller = Get.find<
      RecommendationController>();

  final RxBool _isOpeningHome = false.obs;
  final RxBool _isSavingJourney = false.obs;
  final WeatherController weatherController =
  Get.find<WeatherController>();

  final SavedJourneysController savedJourneysController =
  Get.isRegistered<SavedJourneysController>()
      ? Get.find<SavedJourneysController>()
      : Get.put(SavedJourneysController());

  Future<void> _openHome() async {
    if (_isOpeningHome.value) return;

    _isOpeningHome.value = true;

    try {
      if (!mounted) return;

      await Get.offAll(
            () => const BottomNavHome(initialIndex: 0),
      );
    } catch (e) {
      Get.snackbar(
        'Unable to open home',
        'Please try again.',
      );
    } finally {
      _isOpeningHome.value = false;
    }
  }

  Future<void> _saveJourney() async {
    if (_isSavingJourney.value) return;

    _isSavingJourney.value = true;

    try {
      final overallStatus = controller
          .recommendations.value?['overall_status']
          ?.toString();

      if (overallStatus == null || overallStatus.isEmpty) {
        Get.snackbar(
          'Recommendations Unavailable',
          'Please generate recommendations before saving.',
        );
        return;
      }

      final stops = weatherController.dynamicRouteStops;

      if (stops.length < 2) {
        Get.snackbar(
          'Route Unavailable',
          'Route information is not available.',
        );
        return;
      }

      final firstStop = stops.first;
      final lastStop = stops.last;
      final departureDateTime =
          controller.departureDateTime ?? DateTime.now();

      final firstArrival = DateTime.parse(firstStop['arrivalDateTime']!);
      final lastArrival = DateTime.parse(lastStop['arrivalDateTime']!);
      final duration = lastArrival.difference(firstArrival);

      final hours = duration.inHours;
      final minutes = duration.inMinutes.remainder(60);

      await savedJourneysController.saveJourney({
        'from': controller.startingLocation,
        'startLat': double.parse(firstStop['lat']!),
        'startLng': double.parse(firstStop['lng']!),
        'to': controller.destination,
        'destLat': double.parse(lastStop['lat']!),
        'destLng': double.parse(lastStop['lng']!),
        'departureDateTime': departureDateTime.toIso8601String(),
        'date': DateFormat('d MMM yyyy').format(departureDateTime),
        'distance': 'Not available',
        'duration': '${hours} h ${minutes} m',
        'weather': 'Route weather saved',
        'status': overallStatus,
      });

      Get.snackbar(
        'Journey Saved',
        'Route added to your Saved Journeys!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.pureWhite,
        colorText: AppColors.ink,
      );

      if (!mounted) return;
      await Get.offAll(() => const BottomNavHome(initialIndex: 2));
    } catch (e) {
      debugPrint('Save journey error: $e');

      Get.snackbar(
        'Error',
        'Could not save journey. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isSavingJourney.value = false;
    }
  }

  String getText(dynamic value) {
    if (value == null) return 'Not available';
    return value.toString();
  }

  String formatDepartureTime(dynamic time) {
    if (time == null) return '';

    try {
      DateTime dateTime = DateTime.parse(time.toString());

      return DateFormat('h:mma').format(dateTime).toLowerCase();
    } catch (e) {
      return time.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(


      isBackgroundGradient: true,

      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 15.h,
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,

                    children: [

                      // Page heading
                      Row(
                        spacing: 8,
                        children: [

                          CustomSmallCircleButton(
                            isIcon: true,
                            icon: Icons.keyboard_arrow_left,
                            iconColor: AppColors.ink,
                            onButtonTap: () {
                              Get.back();
                            },
                          ),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 2,

                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "Travel Recommendations",
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  "${controller
                                      .startingLocation} to ${controller
                                      .destination} · "
                                      "${DateFormat('EEE, d MMM').format(
                                      controller.departureDateTime!)}",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.muted_grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Gemini information container
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          color: AppColors.primary,
                        ),

                        child: Row(
                          spacing: 3,
                          children: [

                            Container(
                              padding: EdgeInsets.all(8),
                              width: 32.w,

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withValues(
                                    alpha: 0.15),
                              ),

                              child: Icon(
                                Icons.auto_awesome_outlined,
                                size: 18,
                                color: AppColors.pureWhite,
                              ),
                            ),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  "Generated automatically by Gemini",
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.pureWhite,
                                  ),
                                ),

                                Text(
                                  "Based on your route's weather forecast",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.pureWhite,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Overall journey summary
                      Obx(() {
                        final data = controller.recommendations.value;

                        if (data == null) {
                          return const Center(
                            child: Text(
                                'Recommendations are not available yet.'),
                          );
                        }

                        return overall_summaryCard(
                          getText(data['overall_status']),
                          description: getText(data['overall_summary']),
                        );
                      }),
                      Text("Places to watch", style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),),
                      Obx(() {
                        final data = controller.recommendations.value;

                        if (data == null) {
                          return const SizedBox();
                        }

                        final List places = data['places_to_watch'] ?? [];

                        if (places.isEmpty) {
                          return const Text(
                            'No specific weather concerns along your route.',
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: places.length,

                          separatorBuilder: (context, index) {
                            return SizedBox(height: 12.h);
                          },

                          itemBuilder: (context, index) {
                            final place = places[index];

                            final List precautions = place['precautions'] ?? [];

                            return placesToWatchCard(
                              location: getText(place['location']),
                              weatherCondition: 'Weather Alert',
                              temperature: '--',
                              arrivalTime: getText(place['forecast_time']),
                              status: getText(place['status']),
                              description: getText(place['description']),
                              recommendation: precautions
                                  .map((item) => '• $item')
                                  .join('\n'),
                            );
                          },
                        );
                      }),
                      Text("Before you go", style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),),

                      Obx(() {
                        final data = controller.recommendations.value;

                        final beforeYouGo = data?['before_you_go'];

                        if (beforeYouGo == null) {
                          return const Text(
                              'Departure advice is not available.');
                        }

                        return Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12.r),
                          // Made padding responsive
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft_grey,
                            borderRadius: BorderRadius.circular(22.r),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            // Aligns icon nicely if text wraps to 2+ lines
                            children: [
                              Container(
                                width: 48.w,
                                height: 48.w,
                                // Using .w for both keeps the box a true square on all screens
                                padding: EdgeInsets.all(10.r),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Icon(
                                  Icons.access_time,
                                  color: AppColors.pureWhite,
                                  size: 20.sp, // Made icon size responsive
                                ),
                              ),
                              12.horizontalSpace,
                              // Replaces `spacing: 5` and `spaceAround` for clean, predictable spacing
                              Expanded( // <-- MOVED HERE: Constrains the Column to the remaining width
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Suggested Departure",
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.muted_grey,
                                      ),
                                    ),
                                    Text(
                                      getText(
                                        formatDepartureTime(
                                          (beforeYouGo['suggested_departure'] ==
                                              null ||
                                              beforeYouGo['suggested_departure']
                                                  .toString()
                                                  .trim()
                                                  .isEmpty)
                                              ? controller.departureDateTime
                                              ?.toIso8601String()
                                              : beforeYouGo['suggested_departure'],
                                        ),
                                      ),
                                      style: TextStyle(
                                        fontSize: 22.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    8.verticalSpace,
                                    Text(
                                      getText(beforeYouGo['departure_reason']),
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      Obx(() {
                        final data = controller.recommendations.value;

                        if (data == null) {
                          return const SizedBox();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: preparation_card(
                                      AppAssets.clothIcon,
                                      "What to wear",
                                      getText(data['what_to_wear']),
                                    ),
                                  ),

                                  SizedBox(width: 8.w),

                                  Expanded(
                                    child: preparation_card(
                                      AppAssets.prepareIcon,
                                      "Prepare",
                                      getText(data['prepare']),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 10.h),

                            SizedBox(
                              width: double.infinity,
                              child: preparation_card(
                                AppAssets.UmberellaIcon,
                                "Rain and heat",
                                getText(data['rain_and_heat']),
                              ),
                            ),
                          ],
                        );
                      }),

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10),

                        decoration: BoxDecoration(
                          color: AppColors.primarySoft_grey,
                          borderRadius: BorderRadius.circular(12.r),
                        ),

                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 7,

                          children: [

                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: AppColors.ink,
                            ),

                            Expanded(
                              child: Text(
                                "These tips are written by Gemini AI from forecast data and may be imperfect. Weather can change, so check again before you leave.",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink,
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
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 12.h,
            ),

            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),

            child: SafeArea(
              top: false,

              child: Row(
                children: [

                  Expanded(
                    child: Obx(() {
                      return SizedBox(height: 55.h,
                        width: double.infinity,
                        child: _isOpeningHome.value ? Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 3),
                        ) : Custombutton(
                          buttonText: "Done",
                          buttonColor: AppColors.pureWhite,
                          TextColor: AppColors.primary,
                          BorderColor: AppColors.primary,
                          borderRadius: BorderRadius.circular(26.r),
                          onButtonTap: () {
                            _openHome();
                          },
                        ),
                      );
                    }),
                  ),

                  10.horizontalSpace,

                  Expanded(
                    child: Obx(() {
                      return SizedBox(height: 55.h,
                        width: double.infinity,
                        child: _isSavingJourney.value ? Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 3),
                        ) : Custombutton(
                          buttonText: "Save Journey",
                          buttonColor: AppColors.primary,
                          TextColor: AppColors.pureWhite,
                          showBoxShadow: true,
                          borderRadius: BorderRadius.circular(26.r),

                          onButtonTap: () {
                            _saveJourney();
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ==========================================
// OVERALL JOURNEY SUMMARY CARD
// ==========================================

Widget overall_summaryCard(String overall_status,
    {String? description}) {
  Color statusColor;
  Color backgroundColor;
  IconData statusIcon;
  Color statusBorderColor;

  // Normalize status
  String selectedStatus = overall_status.trim().toLowerCase();

  // Accept both spellings
  if (selectedStatus == "unfavorable") {
    selectedStatus = "unfavourable";
  }

  // Set colors and icon according to journey status
  if (selectedStatus == "suitable") {
    statusColor = AppColors.green;
    backgroundColor = AppColors.soft_green;
    statusIcon = Icons.check_circle_outline;
    statusBorderColor = AppColors.green;
  } else if (selectedStatus == "unfavourable") {
    statusColor = AppColors.darkRed;
    backgroundColor =
        AppColors.SoftRed;
    statusIcon = Icons.cancel_outlined;
    statusBorderColor = AppColors.darkRed;
  } else {
    statusColor = AppColors.orange;
    backgroundColor =
        AppColors.caution_yellow.withValues(alpha: 0.7);
    statusIcon = Icons.warning_amber_outlined;
    statusBorderColor = AppColors.orange;
  }

  // Display properly formatted status
  String displayStatus;

  if (selectedStatus == "suitable") {
    displayStatus = "Suitable";
  } else if (selectedStatus == "unfavourable") {
    displayStatus = "Unfavourable";
  } else {
    displayStatus = "Caution";
  }

  return Container(
    padding: EdgeInsets.all(12),

    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(26.r),
      border: Border.all(
        color: statusBorderColor,
      ),
    ),

    child: Column(
      spacing: 12,

      children: [

        // Heading and status
        Row(
          spacing: 12,

          children: [

            Container(
              width: 55.w,
              height: 55.w,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),

              child: Icon(
                statusIcon,
                size: 27,
                color: AppColors.pureWhite,
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  "Overall Journey",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),

                Text(
                  displayStatus,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Journey summary
        Align(
          alignment: Alignment.centerLeft,

          child: Text(
            description ??
                "Weather conditions have been assessed for your journey.",

            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: statusColor,
            ),
          ),
        ),

        // Status legend
        Row(
          children: [

            Expanded(
              child: _statusLegend(
                "Suitable",
                AppColors.green,
                selectedStatus == "suitable",
              ),
            ),

            SizedBox(width: 5),

            Expanded(
              child: _statusLegend(
                "Caution",
                AppColors.orange,
                selectedStatus == "caution",
              ),
            ),

            SizedBox(width: 5),

            Expanded(
              child: _statusLegend(
                "Unfavourable",
                AppColors.darkRed,
                selectedStatus == "unfavourable",
              ),
            ),
          ],
        ),
      ],
    ),
  );
}


// ==========================================
// STATUS LEGEND WIDGET
// ==========================================

Widget _statusLegend(String title,
    Color color,
    bool isSelected,) {
  return Container(
    height: 50.h,

    padding: EdgeInsets.symmetric(
      horizontal: 3,
      vertical: 5,
    ),

    decoration: BoxDecoration(

      // Highlight selected status
      color: isSelected
          ? color.withValues(alpha: 0.12)
          : AppColors.pureWhite,

      borderRadius: BorderRadius.circular(12.r),

      border: Border.all(
        color: isSelected
            ? color
            : AppColors.border_grey,

        width: isSelected ? 1.5 : 1,
      ),
    ),

    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 4,

      children: [

        Icon(
          Icons.circle,

          color: color,

          size: 12,
        ),

        FittedBox(
          fit: BoxFit.scaleDown,

          child: Text(
            title,

            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w900,

              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}


Widget placesToWatchCard({
  required String location,
  required String weatherCondition,
  required String temperature,
  required String arrivalTime,
  required String status,
  required String recommendation,
  required String description
}) {
  Color statusColor;
  Color statusBackground;
  IconData weatherIcon;

  // Normalize status
  String selectedStatus = status.trim().toLowerCase();

  // Set status colors
  if (selectedStatus == "unfavourable" ||
      selectedStatus == "unfavorable") {
    statusColor = AppColors.darkRed;
    statusBackground = AppColors.light_red;
  } else {
    statusColor = AppColors.orange;
    statusBackground = AppColors.soft_orange;
  }

  // Select weather icon according to condition
  String condition = weatherCondition.toLowerCase();

  if (condition.contains("thunder")) {
    weatherIcon = Icons.thunderstorm;
  } else if (condition.contains("rain") ||
      condition.contains("drizzle")) {
    weatherIcon = Icons.cloudy_snowing;
  } else if (condition.contains("fog") ||
      condition.contains("mist")) {
    weatherIcon = Icons.foggy;
  } else if (condition.contains("cloud")) {
    weatherIcon = Icons.cloud;
  } else if (condition.contains("snow")) {
    weatherIcon = Icons.ac_unit;
  } else {
    weatherIcon = Icons.wb_sunny_outlined;
  }

  return Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.all(14),

    decoration: BoxDecoration(
      color: AppColors.pureWhite,
      borderRadius: BorderRadius.circular(20.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          // Use .withOpacity(0.15) on older Flutter versions
          spreadRadius: 2,
          blurRadius: 10,
          offset: const Offset(0, 2), // (horizontal, vertical) shift
        )
      ],
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,

      children: [


        // Weather information
        Row(
          children: [

            Container(
              width: 52.w,
              height: 52.w,

              decoration: BoxDecoration(
                color: AppColors.soft_blue,
                borderRadius: BorderRadius.circular(15.r),
              ),

              child: Icon(
                weatherIcon,
                size: 29,
                color: AppColors.primary,
              ),
            ),

            SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,

                children: [

                  Text(
                    location,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),

                  Row(
                    children: [

                      Icon(
                        Icons.access_time,
                        size: 13,
                        color: AppColors.muted_grey,
                      ),

                      SizedBox(width: 4),

                      Text(
                        "About $arrivalTime",
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted_grey,
                        ),
                      ),

                    ],
                  ),
                ],
              ),
            ),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),

              decoration: BoxDecoration(
                color: statusBackground,
                borderRadius: BorderRadius.circular(20.r),
              ),

              child: Text(
                selectedStatus == "unfavourable" ||
                    selectedStatus == "unfavorable"
                    ? "Unfavourable"
                    : "Caution",

                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: statusColor,
                ),
              ),
            ),


          ],
        ),

        Text(description, style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: AppColors.muted_grey,
        ),
        ),
        // Recommendation
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(10),

          decoration: BoxDecoration(
            color: AppColors.veryLightBlue,
            borderRadius: BorderRadius.circular(12.r),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, spacing: 4,
            children: [
              Text("Precautions", style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 7,

                children: [


                  Expanded(
                    child: Text(
                      recommendation,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget preparation_card(String Icon, String Title, String Info) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(14.w),
    decoration: BoxDecoration(
      color: AppColors.pureWhite,
      border: Border.all(color: AppColors.border_grey),
      borderRadius: BorderRadius.circular(22.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40.w,
          height: 40.h,
          padding: EdgeInsets.all(5.w),
          decoration: BoxDecoration(
            color: AppColors.veryLightBlue,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Image.asset(Icon, fit: BoxFit.contain),
        ),

        SizedBox(height: 8.h),

        Text(
          Title,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),

        SizedBox(height: 6.h),

        Text(
          Info,
          softWrap: true,
          style: TextStyle(
            fontSize: 13.sp,
            height: 1.4,
            fontWeight: FontWeight.w500,
            color: AppColors.ink,
          ),
        ),
      ],
    ),
  );
}