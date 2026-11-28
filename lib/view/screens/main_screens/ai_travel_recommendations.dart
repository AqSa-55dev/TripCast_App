
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:trip_cast/utils/app_assets.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_small_circle_button.dart';

import '../../components/custom_button.dart';
import '../../components/custom_scaffold.dart';

class AiTravelRecommendations extends StatefulWidget {
  const AiTravelRecommendations({super.key});

  @override
  State<AiTravelRecommendations> createState() =>
      _AiTravelRecommendationsState();
}

class _AiTravelRecommendationsState
    extends State<AiTravelRecommendations> {

  @override
  Widget build(BuildContext context) {

    return CustomScaffold(


      isBackgroundGradient: true,

      child: Column(
        children: [
          Expanded(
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

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,

                          children: [

                            Text(
                              "Travel Recommendations",
                              style: TextStyle(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),

                            Text(
                              "Lahore to Islamabad · Thu, 12 Nov",
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.muted_grey,
                              ),
                            ),
                          ],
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
                              color: AppColors.primary.withValues(alpha: 0.15),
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
                    overall_summaryCard(
                      "Caution",
                      description:
                      "A dry, sunny start gives way to rain between Gujrat and Jhelum from about 10:30 AM. The trip is doable, but plan for slower driving and wet roads in the middle stretch.",
                    ),

                    Text("Places to watch",style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),),
                    placesToWatchCard(
                      location: "Gujrat",
                      weatherCondition: "Heavy Rain",
                      temperature: "24°C",
                      arrivalTime: "10:30 AM",
                      status: "Caution",
                      description: "Light rain with a 60% chance. Roads may turn slippery and visibility can drop for short periods.",
                      recommendation:
                      "Rain may cause slippery roads. Reduce your speed and maintain a safe distance.",
                    ),

                    Text("Before you go",style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),),

                    Container(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: AppColors.primarySoft_grey, borderRadius: BorderRadius.circular(22.r)),
                      child: Row(spacing: 10,
                      children: [
                        Container(width: 48.w,height: 48.h,
                          padding: EdgeInsets.all(5),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16.r)),
                        child: Icon(Icons.access_time_outlined, size: 20, color: AppColors.pureWhite,),
                        ),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 5,
                            children: [Text("Suggested Departure",style: TextStyle(
                          fontSize: 11.sp,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),),
                              Text("6:30 AM",style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),),
                              Text("You would pass Jhelum before the heaviest rain at 11 AM.",style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.ink,
                              ),)

                            ],
                          ),
                        )
                      ],
                    ),),

                    Row(spacing: 5,
                      children: [
                        preparation_card(AppAssets.clothIcon, "What to wear",
                            "A light waterproof jacket and closed shoes. Bring a warm layer for Islamabad at 17°."),
                        preparation_card(AppAssets.prepareIcon, "Prepare",
                            "Check tyres and wipers, charge your phone, and allow 45 extra minutes."),
                      ],
                    ),
                    preparation_card(AppAssets.UmberellaIcon, "Rain and heat", "Rain is the main risk. No heat concerns today, but carry water for the sunny start."),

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
                    child: Custombutton(
                      buttonText: "Done",
                      buttonColor: AppColors.pureWhite,
                      TextColor: AppColors.primary,
                      BorderColor: AppColors.primary,
                    ),
                  ),

                  10.horizontalSpace,

                  Expanded(
                    child: Custombutton(
                      buttonText: "Save Journey",
                      buttonColor: AppColors.primary,
                      TextColor: AppColors.pureWhite,
                      showBoxShadow: true,
                    ),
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

Widget overall_summaryCard(
    String overall_status,
    {String? description}
    ) {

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
    backgroundColor =
        AppColors.green.withValues(alpha: 0.12);
    statusIcon = Icons.check_circle_outline;
    statusBorderColor = AppColors.green;

  } else if (selectedStatus == "unfavourable") {

    statusColor = AppColors.red;
    backgroundColor =
        AppColors.red.withValues(alpha: 0.12);
    statusIcon = Icons.cancel_outlined;
    statusBorderColor = AppColors.red;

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
                AppColors.red,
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

Widget _statusLegend(
    String title,
    Color color,
    bool isSelected,
    ) {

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

    statusColor = AppColors.red;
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
          color: Colors.black.withValues(alpha: 0.15), // Use .withOpacity(0.15) on older Flutter versions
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
                color:statusBackground,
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
                  color:statusColor,
                ),
              ),
            ),


          ],
        ),

        Text(description,style: TextStyle(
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

          child: Column(crossAxisAlignment: CrossAxisAlignment.start,spacing: 4,
            children: [
              Text("Precautions",style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 7,

                children: [

                  Icon(
                    Icons.check,
                    size: 17,
                    color: AppColors.green,
                  ),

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

Widget preparation_card(String Icon, String Title, String Info){
  return Container(
    width: 145.w,
    height: 190.h,
    padding: EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.pureWhite,
        border: Border.all(color: AppColors.border_grey),
        borderRadius: BorderRadius.circular(22.r)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,spacing: 4,
      children: [
        Container(width: 40.w,height: 40.h,
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(color: AppColors.veryLightBlue, borderRadius: BorderRadius.circular(12.r)),
          child: Image.asset(Icon, scale: 2,),
        ),
        Text(Title,style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
        ),

        Expanded(
          child: Text(Info, style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.ink,
          ),
          ),
        ),
      ],
    ),
  );
}