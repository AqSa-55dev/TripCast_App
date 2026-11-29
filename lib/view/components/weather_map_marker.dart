
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../model/weather_model.dart';
import '../../utils/app_colors.dart';

class WeatherMapMarker extends StatelessWidget {
  final WeatherModel weather;
  final DateTime arrivalTime;

  const WeatherMapMarker({
    super.key,
    required this.weather,
    required this.arrivalTime,
  });

  // Find forecast for the estimated arrival hour
  int _findHourlyIndex() {
    final hourlyTimes = weather.hourly?.time ?? [];

    for (int i = 0; i < hourlyTimes.length; i++) {
      try {
        final forecastTime = DateTime.parse(hourlyTimes[i]);

        if (forecastTime.year == arrivalTime.year &&
            forecastTime.month == arrivalTime.month &&
            forecastTime.day == arrivalTime.day &&
            forecastTime.hour == arrivalTime.hour) {
          return i;
        }
      } catch (e) {
        // Skip invalid forecast time
      }
    }

    return -1;
  }

  // Get marker status from weather code
  String _getStatus(int code) {
    // Unfavorable weather
    if (code == 65 ||
        code == 67 ||
        code == 82 ||
        code == 95 ||
        code == 96 ||
        code == 99) {
      return 'unfavorable';
    }

    // Caution weather
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 63) ||
        code == 66 ||
        code == 80 ||
        code == 81 ||
        code == 45 ||
        code == 48 ||
        (code >= 71 && code <= 77) ||
        code == 85 ||
        code == 86) {
      return 'caution';
    }

    return 'normal';
  }

  // Get marker colors
  Map<String, Color> _getColors(String status) {
    if (status == 'unfavorable') {
      return {
        'background': const Color(0xFFFFE5E5),
        'border': const Color(0xFFE53935),
      };
    }

    if (status == 'caution') {
      return {
        'background': const Color(0xFFFFF2CC),
        'border': const Color(0xFFFFB300),
      };
    }

    return {
      'background': AppColors.pureWhite,
      'border': AppColors.primary,
    };
  }

  // Get weather icon
  IconData _getWeatherIcon(int code) {
    if (code == 95 || code == 96 || code == 99) {
      return Icons.thunderstorm;
    }

    if (code == 65 ||
        code == 67 ||
        code == 82 ||
        (code >= 51 && code <= 57) ||
        (code >= 61 && code <= 63) ||
        code == 66 ||
        code == 80 ||
        code == 81) {
      return Icons.cloud;
    }

    if (code == 45 || code == 48) {
      return Icons.cloud;
    }

    if ((code >= 71 && code <= 77) ||
        code == 85 ||
        code == 86) {
      return Icons.ac_unit;
    }

    if (code == 1 || code == 2) {
      return Icons.wb_cloudy;
    }

    if (code == 0) {
      return Icons.wb_sunny;
    }

    return Icons.cloud;
  }

  @override
  Widget build(BuildContext context) {
    final int hourIndex = _findHourlyIndex();

    final hourly = weather.hourly;

    final int code =
    hourIndex >= 0 &&
        hourly?.weatherCode != null &&
        hourIndex < hourly!.weatherCode!.length
        ? hourly.weatherCode![hourIndex]
        : -1;

    final double temperature =
    hourIndex >= 0 &&
        hourly?.temperature2M != null &&
        hourIndex < hourly!.temperature2M!.length
        ? hourly.temperature2M![hourIndex]
        : weather.current?.temperature2M ?? 0;

    final String status = _getStatus(code);
    final colors = _getColors(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 9.w,
        vertical: 6.h,
      ),
      decoration: BoxDecoration(
        color: colors['background'],
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: colors['border']!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getWeatherIcon(code),
            color: colors['border'],
            size: 15.sp,
          ),
          SizedBox(width: 5.w),
          Text(
            '${temperature.round()}°',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
