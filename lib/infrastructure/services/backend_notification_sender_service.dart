import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

const String _defaultBackendApiKey = 'garagehub_shared_secret_2026';

class BackendNotificationSenderService {
  BackendNotificationSenderService({Dio? dio}) : _dio = dio ?? Dio();

  static final BackendNotificationSenderService instance =
      BackendNotificationSenderService();

  final Dio _dio;

  String get _endpoint =>
      dotenv.env['BACKEND_NOTIFICATION_URL']?.trim() ??
      'https://garagehubnotifier.vercel.app/api/send-notification';

  String get _apiKey =>
      dotenv.env['BACKEND_API_KEY']?.trim() ?? _defaultBackendApiKey;

  bool get isConfigured => _endpoint.isNotEmpty;

  Future<void> sendToTokens({
    required List<String> tokens,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final List<String> uniqueTokens = tokens
        .map((String token) => token.trim())
        .where((String token) => token.isNotEmpty)
        .toSet()
        .toList();
    if (!isConfigured || uniqueTokens.isEmpty) {
      return;
    }

    try {
      await _dio.post<dynamic>(
        _endpoint,
        data: <String, dynamic>{
          'tokens': uniqueTokens,
          'title': title,
          'body': body,
          'data': data,
        },
        options: Options(
          headers: <String, dynamic>{
            'Content-Type': 'application/json',
            if (_apiKey.isNotEmpty) 'x-api-key': _apiKey,
          },
        ),
      );
    } catch (e, stackTrace) {
      log('❌ Backend notification send failed: $e');
      log(stackTrace.toString());
    }
  }
}
