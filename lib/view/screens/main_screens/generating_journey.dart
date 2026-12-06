import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:trip_cast/view/components/custom_button.dart';
import 'package:trip_cast/view/screens/main_screens/journey_map.dart';
import '../../../model/city_search_model.dart';
import '../../../utils/app_assets.dart';
import '../../../utils/app_colors.dart';
import '../../components/custom_scaffold.dart';

class GeneratingJourney extends StatefulWidget {
  final Result startingLocation;
  final Result destination;
  final DateTime departureDateTime;
  final String historyId;

  const GeneratingJourney({
    super.key,
    required this.startingLocation,
    required this.destination,
    required this.departureDateTime, required this.historyId,
  });

  @override
  State<GeneratingJourney> createState() => _GeneratingJourneyState();
}

class _GeneratingJourneyState extends State<GeneratingJourney> {
  // Tracks how many steps are finished (0, 1, 2, or 3)
  int _completedSteps = 0;
  final RxBool isLoading = false.obs;

  @override
  void initState() {
    super.initState();
    _startLoadingSteps();
  }

  // Show a 2-second spinner for each step before turning it into a green check
  Future<void> _startLoadingSteps() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _completedSteps = 1);

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _completedSteps = 2);

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _completedSteps = 3);
  }

  // Step row: spinner while loading, green check when done, grey circle while waiting
  Widget progressItem(String title, int stepIndex) {
    final bool isDone = _completedSteps > stepIndex;
    final bool isLoading = _completedSteps == stepIndex;

    Widget statusWidget;
    if (isDone) {
      statusWidget = Container(
        height: 27.h,
        width: 27.w,
        decoration: BoxDecoration(
          color: AppColors.green,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.check,
          size: 13.sp,
          color: Colors.white,
        ),
      );
    } else if (isLoading) {
      statusWidget = SizedBox(
        height: 27.h,
        width: 27.w,
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: CircularProgressIndicator(
            strokeWidth: 2.5.w,
            color: AppColors.primary,
          ),
        ),
      );
    } else {
      statusWidget = Container(
        height: 27.h,
        width: 27.w,
        decoration: BoxDecoration(
          color: AppColors.border_grey.withValues(alpha: 0.4),
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      children: [
        statusWidget,
        12.horizontalSpace,

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: isDone || isLoading ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    final String fromName = widget.startingLocation.name ?? "Starting point";
    final String toName = widget.destination.name ?? "Destination";
    final String formattedDateTime =
        DateFormat('EEE, d MMM · h:mm a').format(widget.departureDateTime);
    final bool isReady = _completedSteps == 3;

    return CustomScaffold(
      isBackgroundGradient: true,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () {
                      Get.back();
                    },
                    child: Text(
                      "cancel",
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              25.verticalSpace,

              SizedBox(
                height: 168.h,
                width: 168.w,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 150.h,
                      width: 150.w,
                      child: CircularProgressIndicator(
                        value: isReady ? 1.0 : null,
                        strokeWidth: 4.w,
                        backgroundColor:
                            AppColors.muted_grey.withValues(alpha: 0.1),
                        color: isReady ? AppColors.green : AppColors.primary,
                      ),
                    ),
                    Container(
                      height: 110.h,
                      width: 110.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            AppAssets.splashIcon,
                            scale: 2,
                          ),
                        ],
                      ),
                    ),


                  ],
                ),
              ),

              10.verticalSpace,

              Text(
                isReady ? "Your journey is ready" : "Preparing your journey...",
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              Text(
                "$fromName to $toName · $formattedDateTime",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w400,
                ),
              ),

              25.verticalSpace,

              Container(
                height: 168.h,
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 18.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    progressItem("Finding your route", 0),
                    18.verticalSpace,
                    progressItem("Checking weather at 5 points", 1),
                    18.verticalSpace,
                    progressItem("Gemini is writing your advice", 2),
                  ],
                ),
              ),

              const Spacer(),

              Obx(
                () => Custombutton(
                  buttonText: isReady ? "View Journey" : "Please wait...",
                  isLoading: isLoading.value,
                  buttonColor:
                      isReady ? AppColors.primary : AppColors.muted_grey,
                  TextColor: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(27.r),
                  onButtonTap: isReady
                      ? () async {
                          if (isLoading.value) return;
                          isLoading.value = true;

                          await Future.delayed(const Duration(milliseconds: 600));
                          if (!mounted) return;

                          isLoading.value = false;
                          Get.to(
                            () => JourneyMap(
                              startingLocation: widget.startingLocation,
                              destination: widget.destination,
                              departureDateTime: widget.departureDateTime,
                              historyId: widget.historyId,
                            ),
                          );
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}









































