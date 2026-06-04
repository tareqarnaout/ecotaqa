import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecotaqa/config/constants.dart';

class WeatherService {
  // Open-Meteo moved the archive endpoint to a dedicated host.
  static const String _baseUrl = 'https://archive-api.open-meteo.com/v1';

  /// Get historical weather data for a date range
  Future<List<Map<String, dynamic>>> getHistoricalWeather({
    required DateTime startDate,
    required DateTime endDate,
    double? latitude,
    double? longitude,
  }) async {
    final lat = latitude ?? AppConstants.jordanLatitude;
    final lon = longitude ?? AppConstants.jordanLongitude;

    final startStr = _formatDate(startDate);
    final endStr = _formatDate(endDate);

    final url = Uri.parse(
      '$_baseUrl/archive?'
      'latitude=$lat&longitude=$lon'
      '&start_date=$startStr&end_date=$endStr'
      '&daily=temperature_2m_max,temperature_2m_min,temperature_2m_mean,'
      'precipitation_sum,sunshine_duration'
      '&timezone=Asia/Amman'
    );

    try {
      final response = await http.get(url);

      if (response.statusCode != 200) {
        print('Open-Meteo archive error: HTTP ${response.statusCode}');
        print('URL: $url');
        print('Body: ${response.body}');
        return [];
      }

      final data = jsonDecode(response.body);
      final daily = data['daily'];
      if (daily == null) {
        print('Open-Meteo archive missing daily block. URL: $url');
        return [];
      }

      final dates = List<String>.from(daily['time'] ?? []);
      final sunshine = daily['sunshine_duration'];
      if (sunshine == null) {
        print('Open-Meteo archive missing sunshine_duration. URL: $url');
      }

      final List<Map<String, dynamic>> weatherData = [];
      for (int i = 0; i < dates.length; i++) {
        weatherData.add({
          'date': dates[i],
          'tempMax': daily['temperature_2m_max']?[i],
          'tempMin': daily['temperature_2m_min']?[i],
          'tempMean': daily['temperature_2m_mean']?[i],
          'precipitation': daily['precipitation_sum']?[i],
          'sunshineHours': (daily['sunshine_duration']?[i] ?? 0) / 3600,
        });
      }

      return weatherData;
    } catch (e) {
      print('Error fetching historical weather: $e');
      return [];
    }
  }

  /// Get current weather and 7-day forecast
  Future<Map<String, dynamic>> getCurrentAndForecast({
    double? latitude,
    double? longitude,
  }) async {
    final lat = latitude ?? AppConstants.jordanLatitude;
    final lon = longitude ?? AppConstants.jordanLongitude;

    final url = Uri.parse(
      '$_baseUrl/forecast?'
      'latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,weather_code,uv_index'
      '&daily=temperature_2m_max,temperature_2m_min,uv_index_max,'
      'precipitation_probability_max,weather_code'
      '&timezone=Asia/Amman'
    );

    try {
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        final current = data['current'];
        final daily = data['daily'];
        
        List<Map<String, dynamic>> forecast = [];
        if (daily != null) {
          final dates = List<String>.from(daily['time'] ?? []);
          for (int i = 0; i < dates.length && i < 7; i++) {
            forecast.add({
              'date': dates[i],
              'tempMax': daily['temperature_2m_max']?[i],
              'tempMin': daily['temperature_2m_min']?[i],
              'uvIndex': daily['uv_index_max']?[i],
              'precipProbability': daily['precipitation_probability_max']?[i],
              'weatherCode': daily['weather_code']?[i],
              'condition': _getWeatherCondition(daily['weather_code']?[i]),
            });
          }
        }
        
        return {
          'current': {
            'temperature': current?['temperature_2m'],
            'humidity': current?['relative_humidity_2m'],
            'uvIndex': current?['uv_index'],
            'weatherCode': current?['weather_code'],
            'condition': _getWeatherCondition(current?['weather_code']),
          },
          'forecast': forecast,
        };
      }
    } catch (e) {
      print('Error fetching forecast: $e');
    }
    
    return {};
  }

  /// Analyze weather impact on energy consumption
  Map<String, dynamic> analyzeWeatherImpact(List<Map<String, dynamic>> weatherData) {
    if (weatherData.isEmpty) {
      return {'needsHeating': 0, 'needsCooling': 0, 'idealDays': 0};
    }
    
    int heatingDays = 0;
    int coolingDays = 0;
    int idealDays = 0;
    double avgTemp = 0;
    
    for (final day in weatherData) {
      final temp = (day['tempMean'] as num?)?.toDouble() ?? 20;
      avgTemp += temp;
      
      if (temp < AppConstants.idealTempMin) {
        heatingDays++;
      } else if (temp > AppConstants.idealTempMax) {
        coolingDays++;
      } else {
        idealDays++;
      }
    }
    
    avgTemp /= weatherData.length;
    
    return {
      'needsHeating': heatingDays,
      'needsCooling': coolingDays,
      'idealDays': idealDays,
      'avgTemperature': avgTemp,
      'totalDays': weatherData.length,
      'heatingPercent': (heatingDays / weatherData.length * 100).round(),
      'coolingPercent': (coolingDays / weatherData.length * 100).round(),
    };
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _getWeatherCondition(int? code) {
    if (code == null) return 'Unknown';
    
    if (code == 0) return 'Clear';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 49) return 'Foggy';
    if (code <= 59) return 'Drizzle';
    if (code <= 69) return 'Rain';
    if (code <= 79) return 'Snow';
    if (code <= 84) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  /// Check if tomorrow is a good solar day
  Future<Map<String, dynamic>> getSolarForecast({
    double? latitude,
    double? longitude,
  }) async {
    final forecast = await getCurrentAndForecast(
      latitude: latitude,
      longitude: longitude,
    );

    if (forecast.isEmpty) {
      return {'isGoodSolarDay': true, 'uvIndex': 6.0, 'recommendation': ''};
    }

    final list = (forecast['forecast'] as List?) ?? const [];
    final tomorrow = list.isNotEmpty ? list.first as Map<String, dynamic>? : null;
    if (tomorrow == null) {
      return {'isGoodSolarDay': true, 'uvIndex': 6.0, 'recommendation': ''};
    }

    final uvIndex = (tomorrow['uvIndex'] as num?)?.toDouble() ?? 0;
    final precipProb = (tomorrow['precipProbability'] as num?)?.toDouble() ?? 0;

    final isGoodSolarDay = uvIndex >= 5 && precipProb < 30;

    String recommendation = '';
    if (isGoodSolarDay) {
      recommendation = 'High UV tomorrow! Great day to rely on solar water heating.';
    } else if (precipProb > 50) {
      recommendation = 'Rain expected. Consider pre-heating water today.';
    }

    return {
      'isGoodSolarDay': isGoodSolarDay,
      'uvIndex': uvIndex,
      'precipProbability': precipProb,
      'recommendation': recommendation,
    };
  }

  /// Returns 12 monthly sunshine-hour totals for the previous calendar year.
  ///
  /// Uses Open-Meteo archive `sunshine_duration` (seconds/day) and aggregates per month.
  /// This avoids guesswork and makes the solar calculator reflect actual sun availability.
  Future<List<double>> getLastYearMonthlySunshineHours({
    double? latitude,
    double? longitude,
  }) async {
    final now = DateTime.now();
    final start = DateTime(now.year - 1, 1, 1);
    final end = DateTime(now.year - 1, 12, 31);

    final daily = await getHistoricalWeather(
      startDate: start,
      endDate: end,
      latitude: latitude,
      longitude: longitude,
    );

    final monthly = List<double>.filled(12, 0.0);

    for (final day in daily) {
      final dateStr = day['date']?.toString();
      if (dateStr == null) continue;
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;

      final hours = (day['sunshineHours'] as num?)?.toDouble() ?? 0.0;
      final idx = date.month - 1;
      if (idx >= 0 && idx < 12) {
        monthly[idx] += hours;
      }
    }

    return monthly;
  }
}
