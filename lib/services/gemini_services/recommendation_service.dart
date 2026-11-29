

import 'dart:convert';

import '../../model/weather_model.dart';
import 'gemini_services.dart';

class RecommendationService {

  final GeminiService _geminiService = GeminiService();

  Future<Map<String, dynamic>> getRecommendations({
    required List<WeatherModel> weatherList,
    required List<Map<String, String>> routeStops,
    required String startingLocation,
    required String destination,
    required DateTime departureDateTime,
    required String duration,
  }) async {

    List<Map<String, dynamic>> checkpoints = [];

    for (int i = 0; i < weatherList.length; i++) {

      final weather = weatherList[i];
      final stop = routeStops[i];

      final hourly = weather.hourly;

      // Find the forecast closest to the checkpoint arrival time.
      final arrivalTime = DateTime.parse(
        stop['arrivalDateTime']!,
      );

      int? bestIndex;
      int smallestDifference = 999999;

      for (int j = 0; j < (hourly?.time?.length ?? 0); j++) {

        final forecastTime = DateTime.parse(hourly!.time![j]);

        final difference = forecastTime
            .difference(arrivalTime)
            .inMinutes
            .abs();

        if (difference < smallestDifference) {
          smallestDifference = difference;
          bestIndex = j;
        }
      }

      if (bestIndex == null) {
        throw Exception(
          'No hourly forecast available for ${stop['city']}',
        );
      }

      // Prepare weather information for this checkpoint.
      checkpoints.add({

        'city': stop['city'],

        'arrival_time': stop['time'],

        'arrival_date_time': stop['arrivalDateTime'],

        'temperature': hourly!.temperature2M?[bestIndex],

        'feels_like': hourly.apparentTemperature?[bestIndex],

        'humidity': hourly.relativeHumidity2M?[bestIndex],

        'precipitation_probability':
        hourly.precipitationProbability?[bestIndex],

        'weather_code': hourly.weatherCode?[bestIndex],

        'wind_speed': hourly.windSpeed10M?[bestIndex],

        'uv_index': hourly.uvIndex?[bestIndex],

        'visibility': hourly.visibility?[bestIndex],

      });
    }

    // Combine journey information and weather information.
    final weatherData = {

      'starting_location': startingLocation,

      'destination': destination,

      'departure_datetime': departureDateTime.toIso8601String(),

      'journey_duration': duration,

      'checkpoints': checkpoints,

    };
    print('========== WEATHER DATA SENT TO GEMINI ==========');
    print(const JsonEncoder.withIndent('  ').convert(weatherData));

    // Send everything to Gemini.
    final result = await _geminiService.generateRecommendations(
      weatherData: weatherData,
    );

    return result;
  }
}
