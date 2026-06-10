import 'package:dio/dio.dart';
import '../models/sensor_data.dart';

String baseUrl = '';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;

  // Update this with your server's IP address
  // For local development: use your computer's local IP (e.g., 192.168.1.100:5000)
  // Do NOT use localhost or 127.0.0.1 from a physical device

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptor for logging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        requestHeader: true,
        responseHeader: false,
      ),
    );
  }

  /// Update the base URL dynamically
  void updateBaseUrl(String newUrl) {
    baseUrl = newUrl;
    _dio.options.baseUrl = newUrl;
    print('ApiService: Base URL updated to $newUrl');
  }



  /// Send sensor data to the server (useful for testing)
  // Future<bool> sendSensorData({
  //   required int turbidity,
  //   required int tds,
  //   required double ph,
  //   String object = '',
  //   required int ir,
  // }) async {
  // try {
  //   final response = await _dio.post(
  //     '/data',
  //     data: {
  //       'turbidity': turbidity,
  //       'tds': tds,
  //       'ph': ph,
  //       'object': object,
  //       'ir': ir,
  //     },
  //   );

  //   return response.statusCode == 200;
  //   } on DioException catch (e) {
  //     print('Error sending sensor data: ${e.message}');
  //     return false;
  //   } catch (e) {
  //     print('Unexpected error: $e');
  //     return false;
  //   }
  // }

  /// Get command from the server
  Future<String?> getCommand() async {
    try {
      final response = await _dio.get('/get_command');

      if (response.statusCode == 200) {
        return response.data.toString();
      }
      return null;
    } on DioException catch (e) {
      print('Error getting command: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error: $e');
      return null;
    }
  }

  /// Send command to the server
  Future<bool> sendCommand(String command) async {
    try {
      final response = await _dio.post('/control', data: {'command': command});

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return true;
      }
      return false;
    } on DioException catch (e) {
      print('Error sending command: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error: $e');
      return false;
    }
  }

  Future<bool> sendAuto(String command) async {
    try {
      final response = await _dio.post(
        '/automatic',
        data: {'command': command},
      );

      if (response.statusCode == 200 && response.statusCode == 201) {
        return true;
      }
      return false;
    } on DioException catch (e) {
      print('Error sending command: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error: $e');
      return false;
    }
  }

  Future<bool> conveyerCommand(String command) async {
    try {
      final response = await _dio.post('/conveyer', data: {'command': command});

      if (response.statusCode == 200 && response.statusCode == 201) {
        return true;
      }
      return false;
    } on DioException catch (e) {
      print('Error sending command: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error: $e');
      return false;
    }
  }
  Future<String?> getPersonStatus() async {
  try {
    final response = await _dio.get('/person_status');

    if (response.statusCode == 200) {
      return response.data.toString();
    }

    return null;
  } catch (e) {
    print(e);
    return null;
  }
}Future<double> getDistance() async {
  try {
    final response = await _dio.get('/distance');

    print("RAW DISTANCE = ${response.data}");

    return double.tryParse(
          response.data.toString().trim(),
        ) ??
        0.0;
  } catch (e) {
    print("DISTANCE ERROR = $e");
    return 0.0;
  }
}
}
