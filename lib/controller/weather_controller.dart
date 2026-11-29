
import 'dart:convert';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;

import '../model/city_search_model.dart';
import '../model/weather_model.dart';
import '../services/api_services/api_endpoints.dart';
import '../services/api_services/api_services.dart';
import '../utils/mapbox_config.dart';

class WeatherController extends GetxController {
  RxBool isLoading = false.obs;

  RxList<WeatherModel> listOfStopsWeather = <WeatherModel>[].obs;

  RxList<Map<String, String>> dynamicRouteStops =
      <Map<String, String>>[].obs;

  WeatherModel responseModel = WeatherModel();

  // Current location weather
  Rxn<WeatherModel> currentLocationWeather = Rxn<WeatherModel>();

  RxString currentLocationName = 'Your location'.obs;

  RxBool isCurrentLocationLoading = false.obs;

  // --------------------------------------------------
  // EXISTING ROUTE WEATHER METHOD
  // --------------------------------------------------

  Future<void> getRouteWeather({
    required Result startingLocation,
    required Result destination,
    required DateTime departureDateTime,
    required String duration,
    required List<Position> weatherPoints,
  }) async {
    try {
      isLoading.value = true;
      listOfStopsWeather.clear();
      dynamicRouteStops.clear();

      final List<Map<String, dynamic>> allPoints = [];

      allPoints.add({
        "name": startingLocation.name ?? "Origin",
        "lat": startingLocation.latitude ?? 31.5497,
        "lng": startingLocation.longitude ?? 74.3436,
      });

      for (int i = 0; i < weatherPoints.length; i++) {
        allPoints.add({
          "name": "",
          "lat": weatherPoints[i].lat.toDouble(),
          "lng": weatherPoints[i].lng.toDouble(),
        });
      }

      allPoints.add({
        "name": destination.name ?? "Destination",
        "lat": destination.latitude ?? 33.6844,
        "lng": destination.longitude ?? 73.0479,
      });

      print('getRouteWeather called');
      print('Weather points received: ${weatherPoints.length}');

      final int totalMinutes = _parseDurationMinutes(duration);
      final int totalStops = allPoints.length;

      for (int i = 0; i < totalStops; i++) {
        final point = allPoints[i];

        final double lat = point['lat'];
        final double lng = point['lng'];

      //Har stop pe arrival time calculate karny k liye
        final int offsetMinutes = totalStops > 1
            ? (totalMinutes * i / (totalStops - 1)).round()
            : 0;

        final DateTime arrivalDt = departureDateTime.add(
          Duration(minutes: offsetMinutes),
        );

        final String arrivalTime =
        DateFormat('h:mm a').format(arrivalDt);

        String cityName = point['name'];
        //Beech ke stops ka naam nahi hota, to reverse geocoding se find karny k liye
        if (cityName.isEmpty) {
          cityName = await _getCityName(
            lat,
            lng,
            fallback: "Stop ${i + 1}",
          );
        }

        print('Processing point ${i + 1}/$totalStops');
        print('Location: $cityName');
        print('Latitude: $lat, Longitude: $lng');

        print('Fetching weather API...');

        final responseFromApi = await ApiServices().getMethod(
          ApiEndpoints.getWeatherForecastUrl(
            latitude: lat,
            longitude: lng,
          ),
        );

        print('API response received for point ${i + 1}');

        print('Response: ${responseFromApi.substring(
          0,
          responseFromApi.length > 200
              ? 200
              : responseFromApi.length,
        )}');

        print('Parsing weather data...');

        responseModel = WeatherModel.fromJson(
          jsonDecode(responseFromApi),
        );

        print('Weather parsed successfully for point ${i + 1}');

        dynamicRouteStops.add({
          "city": cityName,
          "time": arrivalTime,
          "arrivalDateTime": arrivalDt.toIso8601String(),
          "lat": lat.toString(),
          "lng": lng.toString(),
        });

        listOfStopsWeather.add(responseModel);

        print('Weather cards fetched: ${listOfStopsWeather.length}');
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", e.toString());
    }
  }

  // --------------------------------------------------
  // CURRENT LOCATION WEATHER METHOD
  // --------------------------------------------------

  Future<void> getCurrentLocationWeather() async {
    try {
      isCurrentLocationLoading.value = true;

      // Check whether location services are enabled
      bool serviceEnabled =
      await geo.Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        Get.snackbar(
          "Location Disabled",
          "Please enable your device location.",
        );
        return;
      }

      // Check location permission
      geo.LocationPermission permission =
      await geo.Geolocator.checkPermission();

      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
      }

      if (permission == geo.LocationPermission.denied ||
          permission == geo.LocationPermission.deniedForever) {
        Get.snackbar(
          "Permission Required",
          "Allow location access to see your local weather.",
        );
        return;
      }

      // Get current GPS coordinates
      geo.Position position =
      await geo.Geolocator.getCurrentPosition(
        locationSettings: const geo.LocationSettings(
          accuracy: geo.LocationAccuracy.medium,
        ),
      );

      final double lat = position.latitude;
      final double lng = position.longitude;

      print('Current location latitude: $lat');
      print('Current location longitude: $lng');

      // Fetch current location weather
      final response = await ApiServices().getMethod(
        ApiEndpoints.getWeatherForecastUrl(
          latitude: lat,
          longitude: lng,
        ),
      );

      currentLocationWeather.value = WeatherModel.fromJson(
        jsonDecode(response),
      );

      print('Current location weather fetched successfully');

      // Get city name using existing Mapbox reverse geocoding
      try {
        currentLocationName.value = await _getCityName(
          lat,
          lng,
          fallback: 'Your location',
        );

        print('Current location city: ${currentLocationName.value}');
      } catch (e) {
        print("City name error: $e");
      }
    } catch (e) {
      print("Current location weather error: $e");

      Get.snackbar(
        "Weather Error",
        "Unable to fetch your current weather.",
      );
    } finally {
      isCurrentLocationLoading.value = false;
    }
  }

  // --------------------------------------------------
  // EXISTING MAPBOX REVERSE GEOCODING METHOD
  // --------------------------------------------------

  Future<String> _getCityName(
      double lat,
      double lng, {
        required String fallback,
      }) async {
    try {
      final res = await ApiServices().getMethod(
        ApiEndpoints.reverseGeocodeUrl(
          latitude: lat,
          longitude: lng,
          accessToken: MapboxConfig.accessToken,
        ),
      );

      final data = jsonDecode(res);
      final features = data['features'] as List?;

      if (features != null && features.isNotEmpty) {
        return features.first['text'] ?? fallback;
      }
    } catch (e) {
      print('Reverse geocoding error: $e');
    }

    return fallback;
  }

  // --------------------------------------------------
  // EXISTING DURATION HELPER
  // --------------------------------------------------

  int _parseDurationMinutes(String duration) {
    int totalMinutes = 0;

    final hMatch = RegExp(r'(\d+)\s*h').firstMatch(duration);
    final mMatch = RegExp(r'(\d+)\s*m').firstMatch(duration);

    if (hMatch != null) {
      totalMinutes += int.parse(hMatch.group(1)!) * 60;
    }

    if (mMatch != null) {
      totalMinutes += int.parse(mMatch.group(1)!);
    }

    return totalMinutes > 0 ? totalMinutes : 60;
  }
}
