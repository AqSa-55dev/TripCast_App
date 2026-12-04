import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:trip_cast/utils/app_colors.dart';
import 'package:trip_cast/view/components/custom_button.dart';
import 'package:trip_cast/view/components/custom_status_badge.dart';
import 'package:trip_cast/view/screens/main_screens/weather_on_route.dart';

import '../../../controller/journey_history_controller.dart';
import '../../../controller/map_controller.dart';
import '../../../controller/recommendation_controller.dart';
import '../../../controller/saved_journeys_controller.dart';
import '../../../controller/weather_controller.dart';
import '../../../model/city_search_model.dart';
import '../../components/custom_small_circle_button.dart';
import '../../components/weather_map_marker.dart';
import 'ai_travel_recommendations.dart';

class JourneyMap extends StatefulWidget {
  final Result startingLocation;
  final Result destination;
  final DateTime departureDateTime;
  final String? historyId;

  const JourneyMap({
    super.key,
    required this.startingLocation,
    required this.destination,
    required this.departureDateTime, this.historyId,
  });

  @override
  State<JourneyMap> createState() => _JourneyMapState();
}

class _JourneyMapState extends State<JourneyMap> {
  MapboxMap? mapboxMapController;

  late JourneyMapController journeyController;
  late SavedJourneysController savedJourneysController;
  late WeatherController weatherController;
  late RecommendationController recommendationController;
  late JourneyHistoryController historyController;

  bool isSaved = false;
  final RxBool _isLoading = false.obs;
  final RxBool _isWeatherLoading= false.obs;

  Offset? startLabelPosition;
  Offset? endLabelPosition;

  int selectedIndex = 0;
  bool isRouteDrawn = false;


// Screen positions of weather markers
  List<Offset?> weatherMarkerPositions = [];

  @override
  void initState() {
    super.initState();

    // Get or register controllers
    savedJourneysController = Get.put(SavedJourneysController());

    weatherController = Get.isRegistered<WeatherController>()
        ? Get.find<WeatherController>()
        : Get.put(WeatherController());

    // Check whether this journey is already saved
    isSaved = savedJourneysController.isJourneySaved(
      widget.startingLocation.name ?? 'Starting point',
      widget.destination.name ?? 'Destination',
    );
    historyController = Get.isRegistered<JourneyHistoryController>()
        ? Get.find<JourneyHistoryController>()
        : Get.put(JourneyHistoryController());

    journeyController = Get.put(
      JourneyMapController(
        startLocation: Position(
          widget.startingLocation.longitude!,
          widget.startingLocation.latitude!,
        ),
        endLocation: Position(
          widget.destination.longitude!,
          widget.destination.latitude!,
        ),
      ),
      tag: 'journeyMap',
    );

    recommendationController =
    Get.isRegistered<RecommendationController>()
        ? Get.find<RecommendationController>()
        : Get.put(RecommendationController());
  }

  Future<void> zoomMap(double amount) async {
    if (mapboxMapController == null) return;

    final camera = await mapboxMapController!.getCameraState();

    await mapboxMapController!.setCamera(
      CameraOptions(
        zoom: camera.zoom + amount,
      ),
    );
  }

  // Load route weather and generate AI recommendations
  Future<void> _openAiRecommendations() async {
    if (_isLoading.value) return;

    // Weather is being loaded elsewhere; ask the user to try again.
    if (weatherController.isLoading.value) {
      Get.snackbar('Please wait', 'Weather data is still loading.');
      return;
    }

    _isLoading.value = true;

    try {
      if (weatherController.listOfStopsWeather.isEmpty) {
        await weatherController.getRouteWeather(
          startingLocation: widget.startingLocation,
          destination: widget.destination,
          departureDateTime: widget.departureDateTime,
          duration: journeyController.routeDuration.value.isEmpty
              ? '1 h'
              : journeyController.routeDuration.value,
          weatherPoints: journeyController.weatherPoints.toList(),
        );
      }

      if (weatherController.isLoading.value ||
          weatherController.listOfStopsWeather.isEmpty) {
        Get.snackbar(
          'Weather unavailable',
          'Unable to load route weather. Please try again.',
        );
        return;
      }

      final recommendationController =
      Get.isRegistered<RecommendationController>()
          ? Get.find<RecommendationController>()
          : Get.put(RecommendationController());

      await recommendationController.generateRecommendations(
        startingLocation: widget.startingLocation.name ?? 'Starting location',
        destination: widget.destination.name ?? 'Destination',
        departureDateTime: widget.departureDateTime,
        duration: journeyController.routeDuration.value.isEmpty
            ? '1 h'
            : journeyController.routeDuration.value,
      );

      if (!mounted) return;
      Get.to(() => const AiTravelRecommendations());
    } catch (e) {
      Get.snackbar(
        'Unable to load recommendations',
        'Please try again.',
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _openWeatherOnRoute() async {
    if (_isWeatherLoading.value) return;

    if (weatherController.isLoading.value) {
      Get.snackbar('Please wait', 'Weather data is still loading.');
      return;
    }

    _isWeatherLoading.value = true;

    try {
      await weatherController.getRouteWeather(
        startingLocation: widget.startingLocation,
        destination: widget.destination,
        departureDateTime: widget.departureDateTime,
        duration: journeyController.routeDuration.value.isEmpty
            ? '1 h'
            : journeyController.routeDuration.value,
        weatherPoints: journeyController.weatherPoints.toList(),
      );

      if (weatherController.listOfStopsWeather.isEmpty) {
        Get.snackbar(
          'Weather unavailable',
          'Unable to load weather for this route. Please try again.',
        );
        return;
      }

      if (!mounted) return;

      Get.to(
            () =>
            WeatherOnRoute(
              startingLocation: widget.startingLocation,
              destination: widget.destination,
              departureDateTime: widget.departureDateTime,
              distance: journeyController.routeDistance.value,
              duration: journeyController.routeDuration.value,
              weatherPoints: journeyController.weatherPoints.toList(),
            ),
      );
    } catch (e) {
      Get.snackbar(
        'Unable to open route weather',
        'Please try again.',
      );
    } finally {
      _isWeatherLoading.value = false;
    }
  }

// Build a weather marker using the forecast for its route point
  Widget _buildWeatherMarker(int index) {
    // Weather list includes:
    // index 0 = starting location
    // index 1 onwards = intermediate weather points

    final int weatherIndex = index + 1;

    if (weatherIndex >= weatherController.listOfStopsWeather.length) {
      return const SizedBox.shrink();
    }

    final weather = weatherController.listOfStopsWeather[weatherIndex];

    // Get the estimated arrival time at this stop
    final arrivalTime = DateTime.parse(
      weatherController.dynamicRouteStops[weatherIndex]['arrivalDateTime']!,
    );

    final hourly = weather.hourly;
    final hourlyTimes = hourly?.time ?? [];

    int hourIndex = -1;

    // Find the forecast for the arrival hour
    for (int i = 0; i < hourlyTimes.length; i++) {
      final forecastTime = DateTime.tryParse(hourlyTimes[i]);

      if (forecastTime != null &&
          forecastTime.year == arrivalTime.year &&
          forecastTime.month == arrivalTime.month &&
          forecastTime.day == arrivalTime.day &&
          forecastTime.hour == arrivalTime.hour) {
        hourIndex = i;
        break;
      }
    }

    // Get temperature
    final temperature = hourIndex >= 0 &&
        hourly?.temperature2M != null &&
        hourIndex < hourly!.temperature2M!.length
        ? hourly.temperature2M![hourIndex]
        : weather.current?.temperature2M ?? 0;

    // Get weather code
    final weatherCode = hourIndex >= 0 &&
        hourly?.weatherCode != null &&
        hourIndex < hourly!.weatherCode!.length
        ? hourly.weatherCode![hourIndex]
        : weather.current?.weatherCode ?? -1;

    return WeatherMapMarker(
      weather: weather,
      arrivalTime: arrivalTime,
    );
  } // Update the screen positions of weather markers
  Future<void> updateWeatherMarkerPositions() async {
    if (mapboxMapController == null) return;

    final points = journeyController.weatherPoints;

    List<Offset?> positions = [];

    for (final point in points) {
      final screenPosition =
      await mapboxMapController!.pixelForCoordinate(
        Point(
          coordinates: point,
        ),
      );

      positions.add(
        Offset(
          screenPosition.x,
          screenPosition.y,
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      weatherMarkerPositions = positions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full-screen Mapbox
          Positioned.fill(
            child: MapWidget(
              onMapCreated: _onMapCreated,
              onStyleLoadedListener: _onStyleLoaded,
              onCameraChangeListener: (data) {
                updateLabelPositions();
              },
            ),
          ),

          // Starting location label
          if (startLabelPosition != null)
            Positioned(
              left: startLabelPosition!.dx,
              top: startLabelPosition!.dy,
              child: IgnorePointer(
                child: placeLabel(
                  widget.startingLocation.name ?? 'Starting point',
                ),
              ),
            ),

          // Destination label
          if (endLabelPosition != null)
            Positioned(
              left: endLabelPosition!.dx,
              top: endLabelPosition!.dy,
              child: IgnorePointer(
                child: placeLabel(
                  widget.destination.name ?? 'Destination',
                ),
              ),
            ),
          // Weather markers showing temperature and weather condition
          for (int i = 0; i < weatherMarkerPositions.length; i++)
            if (weatherMarkerPositions[i] != null)
              Positioned(
                left: weatherMarkerPositions[i]!.dx - 35,
                top: weatherMarkerPositions[i]!.dy - 45,
                child: IgnorePointer(
                  child: _buildWeatherMarker(i),
                ),
              ),

          // Top navigation bar
          Positioned(
            top: 25.h,
            left: 20.w,
            right: 20.w,
            child: SafeArea( // Protects against notch/status bar on different devices
              bottom: false,
              child: Row(
                spacing: 10.w,
                children: [
                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: Icons.arrow_back_ios_new_outlined,
                    iconColor: AppColors.ink,
                    onButtonTap: () {
                      Get.back();
                    },
                  ),

                  // Wrapped in Expanded so it dynamically fits between the two circle buttons
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(22.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 12.r,
                            spreadRadius: 1.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Text(
                        "${widget.startingLocation.name ?? 'Starting point'} "
                            "to ${widget.destination.name ?? 'Destination'}",
                        maxLines: 2,
                        // Wraps cleanly to 2 lines for long addresses
                        overflow: TextOverflow.ellipsis,
                        // Adds "..." if longer than 2 lines
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),

                  CustomSmallCircleButton(
                    isIcon: true,
                    icon: isSaved
                        ? Icons.favorite
                        : Icons.favorite_border_outlined,
                    iconColor: isSaved
                        ? AppColors.primary
                        : AppColors.muted_grey,

                    onButtonTap: () async {
                      final fromName =
                          widget.startingLocation.name ?? 'Starting point';

                      final toName =
                          widget.destination.name ?? 'Destination';

                      try {
                        if (isSaved) {
                          int idx = savedJourneysController.savedJourneys
                              .indexWhere((item) =>
                          item['from'] == fromName &&
                              item['to'] == toName);

                          if (idx >= 0) {
                            await savedJourneysController.deleteJourney(idx);
                          }

                          if (!mounted) return;

                          setState(() {
                            isSaved = false;
                          });

                          Get.snackbar(
                            "Removed",
                            "Journey removed from Saved list",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.pureWhite,
                            colorText: AppColors.ink,
                          );
                        } else {
                          final overallStatus = recommendationController
                              .recommendations.value?['overall_status']
                              ?.toString();

                          if (overallStatus == null ||
                              overallStatus.isEmpty ||
                              recommendationController.startingLocation !=
                                  fromName ||
                              recommendationController.destination != toName) {
                            Get.snackbar(
                              "Recommendations Required",
                              "Please generate AI recommendations for this journey before saving.",
                              snackPosition: SnackPosition.BOTTOM,
                            );
                            return;
                          }
                          await savedJourneysController.saveJourney({
                            "from": fromName,
                            "startLat": widget.startingLocation.latitude ??
                                31.5204,
                            "startLng": widget.startingLocation.longitude ??
                                74.3587,
                            "to": toName,
                            "destLat": widget.destination.latitude ?? 33.6844,
                            "destLng": widget.destination.longitude ?? 73.0479,

                            // Actual departure date and time
                            "departureDateTime":
                            widget.departureDateTime.toIso8601String(),

                            // Date displayed in Saved Journeys
                            "date": DateFormat('d MMM yyyy')
                                .format(widget.departureDateTime),

                            "distance": journeyController.routeDistance.value
                                .isEmpty
                                ? "380 km"
                                : journeyController.routeDistance.value,

                            "duration": journeyController.routeDuration.value
                                .isEmpty
                                ? "4 h 45 m"
                                : journeyController.routeDuration.value,

                            "weather": "Route weather saved",
                            "status": overallStatus,
                          });

                          if (!mounted) return;

                          setState(() {
                            isSaved = true;
                          });

                          Get.snackbar(
                            "Journey Saved",
                            "Route added to your Saved Journeys!",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.pureWhite,
                            colorText: AppColors.ink,
                          );
                        }
                      } catch (e) {
                        Get.snackbar(
                          "Error",
                          "Could not update saved journey. Please try again.",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.pureWhite,
                          colorText: AppColors.ink,
                        );

                        debugPrint("Saved journey error: $e");
                      }
                    },

                  ),
                ],
              ),
            ),
          ),


          // Bottom draggable sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            top: 0,
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.30,
              minChildSize: 0.20,
              maxChildSize: 0.50,
              builder: (context, scrollController) {
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.pureWhite,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.r),
                    ),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                      ),
                      child: Column(
                        children: [
                          10.verticalSpace,

                          // Drag handle
                          Container(
                            margin: EdgeInsets.all(8),
                            height: 5.h,
                            width: 45.w,
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),

                          15.verticalSpace,

                          // Journey information
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  spacing: 10,
                                  children: [
                                    Text(
                                      "${widget.startingLocation.name ??
                                          'starting point'} "
                                          "to ${widget.destination.name ??
                                          'Destination'}",
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.ink,
                                      ),
                                    ),

                                    Text(
                                      "${DateFormat('EEE d MMM').format(
                                          widget.departureDateTime)}"
                                          " · Depart "
                                          "${DateFormat('h:mm a').format(
                                          widget.departureDateTime)}",
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.muted_grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Obx(() {
                                final recommendationData =
                                    recommendationController.recommendations
                                        .value;

                                final status = recommendationData?['overall_status']
                                    ?.toString();

                                if (status == null || status.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return CustomStatusBadge(status: status);
                              }),
                            ],
                          ),

                          SizedBox(height: 15.h),

                          // Journey details
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Obx(
                                      () =>
                                      ShortDetailCard(
                                        "Distance",
                                        journeyController.routeDistance.value
                                            .isEmpty
                                            ? "Loading..."
                                            : journeyController.routeDistance
                                            .value,
                                      ),
                                ),
                              ),

                              Expanded(
                                child: Obx(
                                      () =>
                                      ShortDetailCard(
                                        "Duration",
                                        journeyController.routeDuration.value
                                            .isEmpty
                                            ? "Loading..."
                                            : journeyController.routeDuration
                                            .value,
                                      ),
                                ),
                              ),

                              Expanded(
                                child: Obx(() {
                                  return ShortDetailCard(
                                    "Weather points",
                                    journeyController.weatherPoints.length
                                        .toString(),
                                  );
                                }),
                              ),
                            ],
                          ),

                          SizedBox(height: 20.h),

                          // Weather Details button
                          Row(
                            spacing: 10.w,
                            children: [
                              Expanded(
                                child: Obx(() {
                                  return SizedBox(height: 55.h,
                                    width: double.infinity,
                                    child: _isWeatherLoading.value ? Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 3),
                                    ) : Custombutton(
                                      buttonText: "Weather Details",
                                      borderRadius: BorderRadius.circular(26.r),
                                      buttonColor: AppColors.pureWhite,
                                      TextColor: AppColors.primary,
                                      BorderColor: AppColors.primary,
                                      onButtonTap: () {
                                        _openWeatherOnRoute();
                                      },
                                    ),
                                  );
                                }),
                              ),
                              Expanded(
                                child: Obx(() {
                                  return SizedBox(height: 55.h,
                                    width: double.infinity,
                                    child: _isLoading.value ? Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 3),
                                    ) : Custombutton(
                                      buttonText: "AI Recommendations",
                                      borderRadius: BorderRadius.circular(26.r),
                                      buttonColor: AppColors.primary,
                                      TextColor: AppColors.pureWhite,
                                      showBoxShadow: true,
                                      onButtonTap: () {
                                        _openAiRecommendations();
                                      },
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),

                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Zoom buttons
          Positioned(
            bottom: 300,
            right: 15,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.pureWhite,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: ToggleButtons(
                direction: Axis.vertical,
                isSelected: [
                  selectedIndex == 0,
                  selectedIndex == 1,
                ],
                onPressed: (index) {
                  setState(() {
                    selectedIndex = index;
                  });

                  if (index == 0) {
                    zoomMap(1);
                  } else {
                    zoomMap(-1);
                  }
                },
                borderRadius: BorderRadius.circular(22.r),
                selectedColor: AppColors.ink,
                fillColor: AppColors.pureWhite,
                color: AppColors.ink,
                constraints: const BoxConstraints(
                  minHeight: 45,
                  minWidth: 45,
                ),
                children: const [
                  Icon(Icons.add),
                  Icon(Icons.remove),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Map creation
  void _onMapCreated(MapboxMap controller) async {
    mapboxMapController = controller;

    await mapboxMapController?.location.updateSettings(
      LocationComponentSettings(enabled: true),
    );
  }

  // Add starting and destination markers
  Future<void> _addLocationMarkers() async {
    final startGeoJson = jsonEncode({
      "type": "Feature",
      "properties": {},
      "geometry": {
        "type": "Point",
        "coordinates": [
          journeyController.startLocation.lng,
          journeyController.startLocation.lat,
        ],
      },
    });

    final endGeoJson = jsonEncode({
      "type": "Feature",
      "properties": {},
      "geometry": {
        "type": "Point",
        "coordinates": [
          journeyController.endLocation.lng,
          journeyController.endLocation.lat,
        ],
      },
    });

    await mapboxMapController?.addSource(
      GeoJsonSource(
        id: "start-marker-source",
        data: startGeoJson,
      ),
    );

    await mapboxMapController?.addSource(
      GeoJsonSource(
        id: "end-marker-source",
        data: endGeoJson,
      ),
    );

    await mapboxMapController?.addLayer(
      CircleLayer(
        id: "start-marker-layer",
        sourceId: "start-marker-source",
        circleRadius: 18,
        circleColor: AppColors.primary.value,
        circleStrokeColor: AppColors.pureWhite.value,
        circleStrokeWidth: 3,
      ),
    );

    await mapboxMapController?.addLayer(
      CircleLayer(
        id: "end-marker-layer",
        sourceId: "end-marker-source",
        circleRadius: 18,
        circleColor: AppColors.ink.value,
        circleStrokeColor: AppColors.pureWhite.value,
        circleStrokeWidth: 3,
      ),
    );

    await mapboxMapController?.addLayer(
      SymbolLayer(
        id: "start-letter-layer",
        sourceId: "start-marker-source",
        textField: "A",
        textSize: 15,
        textColor: AppColors.pureWhite.value,
        textAnchor: TextAnchor.CENTER,
        textAllowOverlap: true,
      ),
    );

    await mapboxMapController?.addLayer(
      SymbolLayer(
        id: "end-letter-layer",
        sourceId: "end-marker-source",
        textField: "B",
        textSize: 15,
        textColor: AppColors.pureWhite.value,
        textAnchor: TextAnchor.CENTER,
        textAllowOverlap: true,
      ),
    );

    debugPrint("Start and destination markers added!");
  }

  // // Add weather markers
  // Future<void> _addWeatherMarkers() async {
  //   final points = journeyController.weatherPoints;
  //
  //   final weatherGeoJson = jsonEncode({
  //     "type": "FeatureCollection",
  //     "features": List.generate(points.length, (index) {
  //       final point = points[index];
  //
  //       return {
  //         "type": "Feature",
  //         "properties": {
  //           "number": index + 1,
  //         },
  //         "geometry": {
  //           "type": "Point",
  //           "coordinates": [
  //             point.lng,
  //             point.lat,
  //           ],
  //         },
  //       };
  //     }),
  //   });
  //
  //   await mapboxMapController?.addSource(
  //     GeoJsonSource(
  //       id: "weather-points-source",
  //       data: weatherGeoJson,
  //     ),
  //   );
  //
  //   debugPrint("Weather points source added!");
  //
  //   await mapboxMapController?.addLayer(
  //     CircleLayer(
  //       id: "weather-points-circle-layer",
  //       sourceId: "weather-points-source",
  //       circleRadius: 14,
  //       circleColor: AppColors.pureWhite.value,
  //       circleStrokeColor: AppColors.primary.value,
  //       circleStrokeWidth: 3,
  //     ),
  //   );
  //
  //   await mapboxMapController?.addLayer(
  //     SymbolLayer(
  //       id: "weather-points-number-layer",
  //       sourceId: "weather-points-source",
  //       textField: "{number}",
  //       textSize: 13,
  //       textColor: AppColors.primary.value,
  //       textAnchor: TextAnchor.CENTER,
  //       textAllowOverlap: true,
  //       textIgnorePlacement: true,
  //     ),
  //   );
  // }

  // Load route when Mapbox style is ready
  Future<void> _onStyleLoaded(StyleLoadedEventData data) async {
    if (isRouteDrawn) return;

    try {
      await journeyController.fetchRoute();
      // Load weather for all route stops before displaying the markers
      try { // Update history only if this journey was opened from Journey History
        if (widget.historyId != null) {
          await historyController.updateHistory(
            widget.historyId!,
            {
              'distance': journeyController.routeDistance.value,
              'duration': journeyController.routeDuration.value,
            },
          );
        }
        await weatherController.getRouteWeather(
          startingLocation: widget.startingLocation,
          destination: widget.destination,
          departureDateTime: widget.departureDateTime,
          duration: journeyController.routeDuration.value,
          weatherPoints: journeyController.weatherPoints.toList(),
        );

        debugPrint(
          "Route weather loaded: ${weatherController.listOfStopsWeather
              .length} stops",
        );
      } catch (e) {
        debugPrint("Error loading route weather: $e");
      }

      final coordinates =
      journeyController.routeCoordinates.toList();

      if (coordinates.isEmpty) {
        debugPrint("No route coordinates received");
        return;
      }

      final geoJson = jsonEncode({
        "type": "Feature",
        "properties": {},
        "geometry": {
          "type": "LineString",
          "coordinates": coordinates,
        },
      });

      await mapboxMapController?.addSource(
        GeoJsonSource(
          id: "journey-route",
          data: geoJson,
        ),
      );

      await mapboxMapController?.addLayer(
        LineLayer(
          id: "journey-route-layer",
          sourceId: "journey-route",
          lineColor: AppColors.primary.value,
          lineWidth: 6.0,
          lineCap: LineCap.ROUND,
          lineJoin: LineJoin.ROUND,
        ),
      );

      await _addLocationMarkers();


      isRouteDrawn = true;

      await fitRouteOnMap();

      debugPrint("Route drawn successfully!");
    } catch (e) {
      debugPrint("Error drawing route: $e");
    }
  }

  // Update starting and destination label positions
  Future<void> updateLabelPositions() async {
    if (mapboxMapController == null) return;

    final start = await mapboxMapController!.pixelForCoordinate(
      Point(
        coordinates: journeyController.startLocation,
      ),
    );

    final end = await mapboxMapController!.pixelForCoordinate(
      Point(
        coordinates: journeyController.endLocation,
      ),
    );

    if (!mounted) return;

    setState(() {
      startLabelPosition = Offset(start.x + 23, start.y - 15);
      endLabelPosition = Offset(end.x + 23, end.y - 15);
    });
    await updateWeatherMarkerPositions();
  }

  // Fit complete route on map
  Future<void> fitRouteOnMap() async {
    if (mapboxMapController == null) return;

    final points = journeyController.routeCoordinates.map((coordinate) {
      return Point(
        coordinates: Position(
          coordinate[0],
          coordinate[1],
        ),
      );
    }).toList();

    final camera =
    await mapboxMapController!.cameraForCoordinatesPadding(
      points,
      CameraOptions(),
      MbxEdgeInsets(
        top: 100,
        left: 30,
        bottom: MediaQuery
            .of(context)
            .size
            .height * 0.35,
        right: 30,
      ),
      8,
      null,
    );

    await mapboxMapController!.setCamera(camera);

    await updateLabelPositions();
  }
}

// Journey detail card
Widget ShortDetailCard(String heading, String value) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
    decoration: BoxDecoration(
      color: AppColors.veryLightBlue,
      borderRadius: BorderRadius.circular(15.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4.h,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            heading,
            maxLines: 1,
            style: TextStyle(
              color: AppColors.muted_grey,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    ),
  );
}


// Map location label
Widget placeLabel(String name) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 7,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Text(
      name,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
