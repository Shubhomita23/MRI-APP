import 'dart:io';
import 'package:dio/dio.dart';

class PredictionResult {
  final String predictedClass;
  final double confidence;
  final Map<String, double> allProbabilities;
  final String description;

  const PredictionResult({
    required this.predictedClass,
    required this.confidence,
    required this.allProbabilities,
    required this.description,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final rawProbs = json['all_probabilities'] as Map<String, dynamic>;
    return PredictionResult(
      predictedClass: json['predicted_class'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      allProbabilities: rawProbs.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      description: json['description'] as String,
    );
  }

  /// Severity level: 0 = none, 1 = very mild, 2 = mild, 3 = moderate
  int get severityLevel {
    const order = [
      'Non Demented',
      'Very Mild Demented',
      'Mild Demented',
      'Moderate Demented',
    ];
    return order.indexOf(predictedClass);
  }
}

class ApiService {
  // ──────────────────────────────────────────────────────────────────────────
  // Change this to your laptop's local IP when running on a real device.
  // Use 10.0.2.2 for Android Emulator (maps to localhost), or your LAN IP
  // e.g., http://192.168.1.42:8000 for a physical device on the same Wi-Fi.
  // ──────────────────────────────────────────────────────────────────────────
  static const String _baseUrl = 'http://10.0.2.2:8000';

  final Dio _dio;

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 30),
          ),
        );

  /// Upload an MRI image file and return the prediction.
  Future<PredictionResult> predict(File imageFile) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: imageFile.path.split('/').last,
      ),
    });

    try {
      final response = await _dio.post('/predict', data: formData);

      if (response.statusCode == 200) {
        return PredictionResult.fromJson(
          response.data as Map<String, dynamic>,
        );
      } else {
        throw ApiException(
          'Server returned ${response.statusCode}',
          response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ApiException('Connection timed out. Is the server running?');
      }
      if (e.type == DioExceptionType.connectionError) {
        throw ApiException(
          'Cannot connect to server.\n'
          'Make sure the server is running and the IP is correct in api_service.dart.',
        );
      }
      throw ApiException(e.message ?? 'Unknown network error');
    }
  }

  /// Health check — returns true if server is reachable.
  Future<bool> isServerReachable() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(sendTimeout: const Duration(seconds: 5)),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException: $message';
}