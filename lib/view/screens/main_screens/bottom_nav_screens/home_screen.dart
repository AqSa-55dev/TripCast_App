import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:trip_cast/utils/app_assets.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_button.dart';
import 'package:trip_cast/view/components/custom_scaffold.dart';
import 'package:trip_cast/view/components/custom_small_circle_button.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/Explore_screen.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/profile_screen.dart';

import '../../../../controller/journey_history_controller.dart';
import '../../../../controller/saved_journeys_controller.dart';
import '../../../../controller/weather_controller.dart';
import '../../../../model/city_search_model.dart';
import '../../../../services/firebase_services/notification_services.dart';
import '../journey_history.dart';
import '../journey_map.dart';
import '../notifications_screen.dart';
import '../weather_on_route.dart';
import 'bottom_nav_home.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onExploreTap;
  const HomeScreen({super.key, required this.onExploreTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RxBool isLoading = false.obs;



  String getWeatherCondition(int? code) {
    if (code == null) return "Unknown";

    if (code == 0) return "Clear sky";
    if (code == 1) return "Mainly clear";
    if (code == 2) return "Partly cloudy";
    if (code == 3) return "Overcast";

    if (code == 45 || code == 48) return "Foggy";

    if (code >= 51 && code <= 57) return "Drizzle";

    if (code >= 61 && code <= 67) return "Rainy";

    if (code >= 71 && code <= 77) return "Snowfall";

    if (code >= 80 && code <= 82) return "Rain showers";

    if (code >= 85 && code <= 86) return "Snow showers";

    if (code >= 95) return "Thunderstorm";

    return "Cloudy";
  }

  IconData getWeatherIcon(int? code) {
    if (code == null) return Icons.cloud_outlined;

    if (code == 0) return Icons.wb_sunny_rounded;

    if (code == 1 || code == 2) {
      return Icons.wb_cloudy_outlined;
    }

    if (code == 3) return Icons.cloud;

    if (code == 45 || code == 48) {
      return Icons.foggy;
    }

    if ((code >= 51 && code <= 67) ||
        (code >= 80 && code <= 82)) {
      return Icons.cloudy_snowing;
    }

    if (code >= 71 && code <= 86) {
      return Icons.ac_unit;
    }

    if (code >= 95) return Icons.thunderstorm;

    return Icons.cloud_outlined;
  }


  void _openRecentJourney(Map<String, dynamic> item) {
    final from = item['from']?.toString() ?? '';
    final to = item['to']?.toString() ?? '';

    final startLat = (item['startLat'] as num?)?.toDouble() ?? 31.5204;
    final startLng = (item['startLng'] as num?)?.toDouble() ?? 74.3587;

    final destLat = (item['destLat'] as num?)?.toDouble() ?? 33.6844;
    final destLng = (item['destLng'] as num?)?.toDouble() ?? 73.0479;

    final departureDateTime = DateTime.tryParse(
      item['departureDateTime']?.toString() ?? '',
    ) ??
        DateTime.now();

    Get.to(() => JourneyMap(
      historyId: item['id'].toString(),
      startingLocation: Result(
        name: from,
        latitude: startLat,
        longitude: startLng,
      ),
      destination: Result(
        name: to,
        latitude: destLat,
        longitude: destLng,
      ),
      departureDateTime: departureDateTime,
    ));
  }
  Future<void> loadUserName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        userName.value = userDoc.data()?['name'] ?? 'User';
      }
    } catch (e) {
      debugPrint('Error loading user name: $e');
    }
  }

  late final WeatherController weatherController;
  late final JourneyHistoryController historyController;
  late final SavedJourneysController savedJourneysController;

  final RxString userName = ''.obs;
  @override
  void initState() {
    super.initState();
    loadUserName();

    weatherController = Get.find<WeatherController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      weatherController.getCurrentLocationWeather();
    });
    historyController = Get.isRegistered<JourneyHistoryController>()
        ? Get.find<JourneyHistoryController>()
        : Get.put(JourneyHistoryController());
    savedJourneysController =
    Get.isRegistered<SavedJourneysController>()
        ? Get.find<SavedJourneysController>()
        : Get.put(SavedJourneysController());
  }


  @override
  Widget build(BuildContext context) {
    return CustomScaffold(isBackgroundGradient: true,
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 10,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Text("Good Morning", style: TextStyle(fontWeight: FontWeight(500), color: AppColors.muted_grey, fontSize: 13),),
                      Obx(() => Text(
                        userName.value.isEmpty ? 'User' : userName.value,
                        style: TextStyle(
                          fontSize: 24,
                        ),
                      ))                  ],),
                  Row(spacing: 5,
                    children: [
                      CustomSmallCircleButton(isIcon: true, icon: Icons.brightness_2_outlined,iconColor: AppColors.ink,
                        onButtonTap: (){Get.changeThemeMode(Get.isDarkMode?ThemeMode.dark:ThemeMode.light);},),
                      StreamBuilder<int>(
                        stream: NotificationService().getUnreadCount(),
                        builder: (context, snapshot) {
                          final unreadCount = snapshot.data ?? 0;

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CustomSmallCircleButton(
                                isIcon: true,
                                icon: Icons.notifications_none_rounded,
                                iconColor: AppColors.ink,
                                size: 25,
                                onButtonTap: () {
                                  Get.to(() => NotificationsScreen());
                                },
                              ),

                              if (unreadCount > 0)
                                Positioned(
                                  top: -5,
                                  right: -5,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(
                                      minWidth: 17,
                                      minHeight: 17,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.red,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        unreadCount > 9 ? '9+' : unreadCount.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      Obx(() => CustomSmallCircleButton(
                        isIcon: false,
                        text: userName.value.isNotEmpty
                            ? userName.value[0].toUpperCase()
                            : "U",
                        onButtonTap: (){Get.to(()=>ProfileScreen());},
                      ))
                  ],),
                ],
              ),
              Obx(() {
                final weather = weatherController.currentLocationWeather.value;

                if (weatherController.isCurrentLocationLoading.value) {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(30.r),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.pureWhite,
                      ),
                    ),
                  );
                }

                if (weather == null) {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Unable to load local weather",
                          style: TextStyle(color: AppColors.pureWhite),
                        ),
                        TextButton(
                          onPressed: () {
                            weatherController.getCurrentLocationWeather();
                          },
                          child: Text(
                            "Try again",
                            style: TextStyle(color: AppColors.pureWhite),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final current = weather.current;
                final daily = weather.daily;
                final hourly = weather.hourly;

                // Today's high and low
                final high = daily?.temperature2MMax?.isNotEmpty == true
                    ? daily!.temperature2MMax![0].round()
                    : null;

                final low = daily?.temperature2MMin?.isNotEmpty == true
                    ? daily!.temperature2MMin![0].round()
                    : null;

                // Find the current hour's rain probability
                int? rainProbability;

                if (hourly?.time != null && current?.time != null) {
                  final index = hourly!.time!.indexOf(current!.time!);

                  if (index >= 0 &&
                      hourly.precipitationProbability != null &&
                      index < hourly.precipitationProbability!.length) {
                    rainProbability =
                    hourly.precipitationProbability![index];
                  }
                }

                final temperature = current?.temperature2M?.round();

                final humidity = current?.relativeHumidity2M;

                final wind = current?.windSpeed10M?.round();

                final condition = getWeatherCondition(current?.weatherCode);

                final icon = getWeatherIcon(current?.weatherCode);

                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(15.r),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(28.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Location and time
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: AppColors.pureWhite,
                            size: 14,
                          ),

                          SizedBox(width: 5.w),

                          Expanded(
                            child: Text(
                              "${weatherController.currentLocationName.value} · Now",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.pureWhite,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 8.h),

                      // Temperature and weather condition
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  temperature == null ? "--°" : "$temperature°",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.pureWhite,
                                    fontSize: 56.sp,
                                  ),
                                ),

                                Text(
                                  "$condition · High ${high ?? '--'}° · Low ${low ?? '--'}°",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.pureWhite,
                                    fontSize: 13.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            icon,
                            size: 65.sp,
                            color: AppColors.pureWhite,
                          ),
                        ],
                      ),

                      12.verticalSpace,

                      // Weather details
                      Row(
                        children: [

                          Expanded(
                            child: smallWeather_card(
                              "Humidity",
                              humidity == null ? "--" : "$humidity%",
                            ),
                          ),

                          SizedBox(width: 5.w),

                          Expanded(
                            child: smallWeather_card(
                              "Wind",
                              wind == null ? "--" : "$wind km/h",
                            ),
                          ),

                          SizedBox(width: 5.w),

                          Expanded(
                            child: smallWeather_card(
                              "Rain",
                              rainProbability == null
                                  ? "--"
                                  : "$rainProbability%",
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              Container(padding: EdgeInsets.all(15),
                width: double.infinity.w,
                //height: 20.h,
                decoration: BoxDecoration(color: AppColors.pureWhite,borderRadius: BorderRadius.circular(24),boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12), // Light, subtle shadow
                    blurRadius: 12, // Softness of the shadow
                    spreadRadius: 1, // How far the shadow extends
                    offset: const Offset(0, 4), // Moves shadow 4px down
                  ),
                ],),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, spacing:10,
                  children: [
                    Text("Where to next?",style: TextStyle(fontSize: 18, fontWeight: FontWeight(900), color: AppColors.ink,),),
                    Container(padding: EdgeInsets.all(8),
                      width: double.infinity.w,
                      //height: 20.h,
                      decoration: BoxDecoration(color: AppColors.veryLightBlue,borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.sky_grey, width: 1),),
                      child: Row(spacing: 5,
                        children: [
                          Image.asset(AppAssets.StartingLocationIcon, scale: 2,),

                        Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("From",style: TextStyle(fontSize: 14, fontWeight: FontWeight(600), color: AppColors.muted_grey,),),
                            Obx(() => Text(
                              weatherController.currentLocationName.value,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight(700),
                                color: AppColors.ink,
                              ),
                            ))                          ],
                        )
                      ],),
                    ),
                    Container(padding: EdgeInsets.all(8),
                      width: double.infinity.w,
                      //height: 20.h,
                      decoration: BoxDecoration(color: AppColors.veryLightBlue,borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.sky_grey, width: 1),),
                      child: Row(spacing: 5,
                        children: [
                          Icon(Icons.location_pin, color: AppColors.ink,size: 14,weight: 10,),
                          Column(crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("To",style: TextStyle(fontSize: 14, fontWeight: FontWeight(600), color: AppColors.muted_grey,),),
                              Text("Islamabad",style: TextStyle(fontSize: 16, fontWeight: FontWeight(700), color: AppColors.ink,),)
                            ],
                          )
                        ],),
                    ),
                    Obx(
                      () => Custombutton(
                        buttonText: "Plan Journey",
                        isLoading: isLoading.value,
                        borderRadius: BorderRadius.circular(27.r),
                        buttonColor: AppColors.primary,
                        TextColor: AppColors.pureWhite,
                        showBoxShadow: true,
                        onButtonTap: () async {
                          if (isLoading.value) return;
                          isLoading.value = true;

                          await Future.delayed(const Duration(milliseconds: 800));
                          if (!mounted) return;

                          isLoading.value = false;
                          widget.onExploreTap();
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Recent journeys",style: TextStyle(fontSize:18, fontWeight: FontWeight(900), color: AppColors.ink,),),
                  InkWell(
                    onTap: () {
                      Get.to(() => const JourneyHistory());
                    },
                    child: Text("View all",style: TextStyle(fontSize:14, fontWeight: FontWeight(800), color: AppColors.primary,),),
                  ),
                ],
              ),

              Obx(() {
                final recentJourneys =
                historyController.historyList.take(2).toList();

                if (recentJourneys.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    child: Text(
                      "No recent journeys yet. Plan your first journey!",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.muted_grey,
                      ),
                    ),
                  );
                }

                return Column(spacing: 10,
                  children: recentJourneys.map((item) {
                    final from = item['from']?.toString() ?? 'Starting point';
                    final to = item['to']?.toString() ?? 'Destination';

                    final date = item['date']?.toString() ?? '';

                    final distance = item['distance']?.toString().isNotEmpty == true
                        ? item['distance'].toString()
                        : 'Distance pending';

                    final weather = item['weather']?.toString() ?? 'Weather checked';


                    return GestureDetector(
                      onTap: () => _openRecentJourney(item),
                      child: RecentJourneyCard(
                        AppAssets.cloudIcon,
                        '$from to $to',
                        date,
                        distance,
                        weather,
                      ),
                    );

                  }).toList(),
                );
              }),


              Obx(() {
                final count = savedJourneysController.savedJourneys.length;

                return GestureDetector(
                  onTap: () {
                    Get.offAll(() => const BottomNavHome(initialIndex: 2));
                  },
                  child: Container(
                    padding: EdgeInsets.all(15),
                    width: double.infinity.w,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft_grey,
                      borderRadius: BorderRadius.circular(24),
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
                      spacing: 10,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          width: 44.w,
                          height: 44.h,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Image.asset(
                            AppAssets.saveIcon,
                            color: AppColors.pureWhite,
                            scale: 2,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Saved Journeys",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight(1000),
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                "$count ${count == 1 ? 'route' : 'routes'} saved",
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight(600),
                                  color: AppColors.muted_grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.muted_grey,
                        ),
                      ],
                    ),
                  ),
                );
              }),



            ],
          ),
        ),
      ),
    ),);
  }
}

Widget RecentJourneyCard(String icon,String title,String when, String distance , String weather){
  return Container(
    padding: EdgeInsets.all(15),
    width: double.infinity.w,
    //height: 20.h,
    decoration: BoxDecoration(color: AppColors.pureWhite,borderRadius: BorderRadius.circular(24),boxShadow: [
      BoxShadow(
        color: AppColors.soft_blue.withValues(alpha: 0.12), // Light, subtle shadow
        blurRadius: 12, // Softness of the shadow
        spreadRadius: 1, // How far the shadow extends
        offset: const Offset(0, 4), // Moves shadow 4px down
      ),
    ],),
    child: Row(spacing: 10,crossAxisAlignment: CrossAxisAlignment.start,
      //mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container( padding: EdgeInsets.all(8),
          width: 44.w,
          height: 44.h,
          decoration:BoxDecoration(color: AppColors.primarySoft_grey, borderRadius: BorderRadius.circular(14)),
          child: Image.asset(icon),),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: TextStyle(fontSize:15.sp, fontWeight: FontWeight(1000), color: AppColors.ink,),),
            Text("$when . $distance . $weather", style: TextStyle(fontSize:13.sp, fontWeight: FontWeight(600), color: AppColors.muted_grey,),)],
          ),
        ),

        Icon(Icons.chevron_right, color: AppColors.muted_grey,)
      ],
    ),
  );
}
Widget smallWeather_card(String title, String value) {
  return Container(
    width: double.infinity,
    height: 55.h,
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: AppColors.light_voiletBlue,
      borderRadius: BorderRadius.circular(16.r),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.pureWhite,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w900,
            color: AppColors.pureWhite,
          ),
        ),
      ],
    ),
  );
}