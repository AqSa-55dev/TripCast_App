import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:trip_cast/utils/mapbox_config.dart';
import 'package:trip_cast/view/screens/auth/forgot_password_screen.dart';
import 'package:trip_cast/view/screens/auth/login_signup_screen.dart';
import 'package:trip_cast/view/screens/auth/onBoarding_screen.dart';
import 'package:trip_cast/view/screens/main_screens/ai_travel_recommendations.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/bottom_nav_home.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/profile_screen.dart';
import 'package:trip_cast/view/screens/main_screens/date_time_screen.dart';
import 'package:trip_cast/view/screens/main_screens/journey_map.dart';
// import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:trip_cast/view/screens/auth/forgot_password_screen.dart';
import 'package:trip_cast/view/screens/auth/login_signup_screen.dart';
import 'package:trip_cast/view/screens/auth/onBoarding_screen.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/bottom_nav_home.dart';
import 'package:trip_cast/view/screens/main_screens/date_time_screen.dart';
import 'package:trip_cast/view/screens/main_screens/journey_map.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/screens/main_screens/choose_location.dart';
import 'package:trip_cast/view/screens/main_screens/generating_journey.dart';
import 'package:trip_cast/view/screens/main_screens/notifications_screen.dart';
import 'package:get/get.dart';
import 'package:trip_cast/view/screens/main_screens/bottom_nav_screens/saved_journeys.dart';
import 'package:trip_cast/view/screens/main_screens/notification_settings_screen.dart';
import 'package:trip_cast/view/screens/main_screens/splash_screen.dart';
import 'package:trip_cast/view/screens/main_screens/stop_forecast.dart';
import 'dart:ui' as ui;
import 'controller/weather_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();


  MapboxOptions.setAccessToken(
      MapboxConfig.accessToken
  );
  await GetStorage.init();


  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  runApp(const MyApp());
}

Future<void> setupFCM() async {
  // Request notification permission
  NotificationSettings settings =
  await FirebaseMessaging.instance.requestPermission();

  if (settings.authorizationStatus == AuthorizationStatus.denied) {
    debugPrint('Notification permission denied');
    return;
  }

  // Listen for login so the token is saved after authentication.
  FirebaseAuth.instance.authStateChanges().listen((user) async {
    if (user == null) return;

    try {
      final token = await FirebaseMessaging.instance.getToken();

      if (token != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        debugPrint('FCM token saved to Firestore');
      }
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  });

  // Update Firestore whenever the token changes.
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'fcmToken': newToken,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('Refreshed FCM token saved');
    } catch (e) {
      debugPrint('Error updating FCM token: $e');
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const ui.Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      // Use builder only if you need to use library outside ScreenUtilInit context
      builder: (_ , child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Trip Cast App',
          initialBinding: BindingsBuilder(() {
            Get.put(WeatherController(), permanent: true);
          }),
          theme: ThemeData.light().copyWith(
            textTheme: GoogleFonts.plusJakartaSansTextTheme(),),






          darkTheme: ThemeData.dark(
          ).copyWith(
            textTheme: TextTheme(headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            )

          ),
          themeMode: ThemeMode.system,


          home: SplashScreen(),
        );
      },
    );
  }
}

