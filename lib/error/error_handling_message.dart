import 'package:flutter/material.dart';
import 'package:qrcode_scanner/api/api_reponse.dart';
import 'package:qrcode_scanner/constant/app_colors.dart';

class ErrorHandlingMessage extends StatelessWidget {
  const ErrorHandlingMessage({super.key, required this.error, this.onRetry});

  final ApiError error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, suggestions) = switch (error.type) {
      NetWorkErrorType.noConnection => (
        Icons.wifi_off,
        AppColors.primaryColor,
        'No Internet',
        [
          'Check your WIFI or mobile data',
          'Move to an area with better signal',
          'Try again in a moment',
        ],
      ),
      NetWorkErrorType.timeout => (
        Icons.access_time,
        Colors.orange,
        'Request Timed Out',
        [
          'Check your internet speed',
          'Try again with a better connection',
          'The server might be slow',
        ],
      ),

      NetWorkErrorType.notFound => (
        Icons.search_off,
        Colors.grey,
        'Content Not Found',
        [
          'The requested content may have been removed',
          'Check if you have the correct informaton',
          'Try refreshing the page',
        ],
      ),
      NetWorkErrorType.unauthorized => (
        Icons.lock,
        Colors.red,
        'Access Denied',
        [
          'You may need to log in',
          'Check your permissions',
          'Contact support if this persists',
        ],
      ),

      NetWorkErrorType.serverError => (
        Icons.error_outline,
        Colors.purple,
        'Server Error',
        [
          'The server is experiencing issues',
          'Try again in few minutes',
          'Contact support if this continues',
        ],
      ),
      NetWorkErrorType.parseError => (
        Icons.code_off,
        Colors.amber,
        'Data Format Error',
        [
          'The server returned invalid data',
          'Try refreshing to get fresh data',
          'Report this issue if it persists',
        ],
      ),

      _ => (
        Icons.warning,
        Colors.grey,
        'Something went wrong',
        [
          'An unexpected error occured',
          'Try again later',
          'Contact support if need',
        ],
      ),
    };

    return Container(
      padding: EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        children: [
          Icon(icon, size: 64, color: color),
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            textAlign: TextAlign.center,
          ),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                spacing: 8,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: Colors.orange),
                      Text(
                        'Try These Solutions',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  ...suggestions.map(
                    (suggestion) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('*', style: TextStyle(color: color)),
                          Expanded(child: Text(suggestion)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 10),
          if (onRetry != null)
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh),
              label: Text('Try again'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
        ],
      ),
    );
  }
}
