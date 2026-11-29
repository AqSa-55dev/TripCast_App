
import 'package:get/get.dart';
import 'package:trip_cast/controller/weather_controller.dart';

import '../services/gemini_services/recommendation_service.dart';


class RecommendationController extends GetxController {

  final RecommendationService _service =
  RecommendationService();

  final WeatherController _weatherController =
  Get.find<WeatherController>();


  RxBool isLoading = false.obs;

  Rxn<Map<String, dynamic>> recommendations =
  Rxn<Map<String, dynamic>>();

  RxString errorMessage = ''.obs;
  String startingLocation = '';
  String destination = '';
  DateTime? departureDateTime;

  Future<void> generateRecommendations({

    required String startingLocation,
    required String destination,
    required DateTime departureDateTime,
    required String duration,

  }) async {

    try {

      isLoading.value = true;
      errorMessage.value = '';
      recommendations.value = null;
      this.startingLocation = startingLocation;
      this.destination = destination;
      this.departureDateTime = departureDateTime;

      final result = await _service.getRecommendations(

        weatherList: _weatherController.listOfStopsWeather,

        routeStops: _weatherController.dynamicRouteStops,

        startingLocation: startingLocation,

        destination: destination,

        departureDateTime: departureDateTime,

        duration: duration,

      );

      recommendations.value = result;

    } catch (e) {

      errorMessage.value = e.toString();

      Get.snackbar(
        'Recommendation Error',
        errorMessage.value,
      );

    } finally {

      isLoading.value = false;

    }
  }
}
