import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:qrcode_scanner/api/api_reponse.dart';

class ApiService {
  static const String _baseUrl = 'https://africansm-formation.com/#/';
  static const Duration _timeout = Duration(seconds: 20);

  static final http.Client _client = http.Client();

  static ApiError<T> _handleError<T>(dynamic error, {http.Response? response}) {
    return switch (error) {
      SocketException() => ApiError<T>(
        message: 'No internet Connection',
        originalError: error,
        type: NetWorkErrorType.noConnection,
      ),

      TimeoutException() => ApiError<T>(
        message: 'Request timeout',
        originalError: error,
        type: NetWorkErrorType.timeout,
      ),

      FormatException() => ApiError<T>(
        message: 'Invalid data format',
        originalError: error,
        type: NetWorkErrorType.parseError,
      ),

      _ when response != null => switch (response.statusCode) {
        400 => ApiError<T>(
          message: 'Bad Request',
          type: NetWorkErrorType.badRequest,
          statusCode: response.statusCode,
        ),

        401 => ApiError<T>(
          message: 'Unauthorised',
          type: NetWorkErrorType.unauthorized,
          statusCode: response.statusCode,
        ),

        404 => ApiError<T>(
          message: 'Not Found',
          type: NetWorkErrorType.notFound,
          statusCode: response.statusCode,
        ),

        500 => ApiError<T>(
          message: 'Server Error',
          type: NetWorkErrorType.serverError,
          statusCode: response.statusCode,
        ),

        _ => ApiError<T>(
          message: 'HTTP ${response.statusCode} : ${response.reasonPhrase}',
          type: NetWorkErrorType.unknown,
          statusCode: response.statusCode,
        ),
      },

      _ => ApiError<T>(
        message: 'Unknown Error',
        type: NetWorkErrorType.unknown,
        originalError: error,
      ),
    };
  }

  // GET
  static Future<ApiReponse<T>> get<T>(
    String endPoint,
    T Function(dynamic json) parser,
  ) async {
    final url = '$_baseUrl$endPoint';

    try {
      final response = await _client
          .get(
            Uri.parse(url),
            headers: {
              'content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout);

      return switch (response.statusCode) {
        >= 200 && 300 => () {
          try {
            final jsonData = json.decode(response.body);
            final parsedData = parser(jsonData);

            return ApiSuccess(
              data: parsedData,
              headers: response.headers,
              statusCode: response.statusCode,
            );
          } catch (parseError) {
            return _handleError<T>(parseError, response: response);
          }
        }(),
        _ => _handleError<T>('HTTP ${response.statusCode}', response: response),
      };
    } catch (error) {
      return _handleError(error);
    }
  }

  // POST
  static Future<ApiReponse<T>> post<T>(
    String endPoint,
    Map<String, dynamic> body,
    T Function(dynamic json) parser,
  ) async {
    final url = '$_baseUrl$endPoint';

    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: json.encode(body),
          )
          .timeout(_timeout);

      return switch (response.statusCode) {
        200 || 200 => () {
          try {
            final jsonData = json.decode(response.body);
            final parsedData = parser(jsonData);

            return ApiSuccess<T>(
              data: parsedData,
              headers: response.headers,
              statusCode: response.statusCode,
            );
          } catch (parseError) {
            return _handleError<T>(parseError, response: response);
          }
        }(),

        _ => _handleError('HTTP ${response.statusCode}', response: response),
      };
    } catch (error) {
      return _handleError<T>(error);
    }
  }
}
