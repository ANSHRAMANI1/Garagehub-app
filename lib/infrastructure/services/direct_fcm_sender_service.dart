import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class DirectFCMSenderService {
  DirectFCMSenderService({Dio? dio}) : _dio = dio ?? Dio();

  static final DirectFCMSenderService instance = DirectFCMSenderService();

  final Dio _dio;

  String get _serverKey => dotenv.env['FCM_SERVER_KEY']?.trim() ?? '';

  bool get isConfigured => _serverKey.isNotEmpty;

  Future<void> sendToTokens({
    required List<String> tokens,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    if (!isConfigured) {
      log('⚠️ Direct FCM sender skipped: FCM_SERVER_KEY is missing');
      return;
    }

    final List<String> uniqueTokens = tokens
        .map((String token) => token.trim())
        .where((String token) => token.isNotEmpty)
        .toSet()
        .toList();
    if (uniqueTokens.isEmpty) {
      return;
    }

    for (final String token in uniqueTokens) {
      try {
        await _dio.post<dynamic>(
          'https://fcm.googleapis.com/fcm/send',
          data: <String, dynamic>{
            'to': token,
            'priority': 'high',
            'notification': <String, dynamic>{
              'title': title,
              'body': body,
              'sound': 'default',
            },
            'data': data,
          },
          options: Options(
            headers: <String, dynamic>{
              'Content-Type': 'application/json',
              'Authorization': 'key=$_serverKey',
            },
          ),
        );
      } catch (e, stackTrace) {
        log('❌ Direct FCM send failed for token: $e');
        log(stackTrace.toString());
      }
    }
  }
}
