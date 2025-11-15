import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';

class FcmSenderService {
  final String projectId;
  late Map<String, dynamic> _serviceAccountJson;

  static const List<String> _scopes = ['https://www.googleapis.com/auth/firebase.messaging'];

  FcmSenderService(this.projectId);
  Future<void> loadServiceAccountJson(String assetPath) async {
    final jsonString = await rootBundle.loadString(assetPath);
    _serviceAccountJson = json.decode(jsonString);
  }
  Future<AutoRefreshingAuthClient> _getAuthenticatedClient() async {
    final accountCredentials = ServiceAccountCredentials.fromJson(_serviceAccountJson);
    final client = await clientViaServiceAccount(accountCredentials, _scopes, baseClient: http.Client());
    return client;
  }
  Future<bool> sendFcmMessage({
    required String token,
    required String title,
    required String body,
    required String sound,
    String channelId = 'notification_channel',
  }) async {
    final client = await _getAuthenticatedClient();

    final postUrl = 'https://fcm.googleapis.com/v1/projects/$projectId/messages:send';

    final messagePayload = {
  "message": {
    "token": token,
    "notification": {
      "title": title,
      "body": body,
    },
    "android": {
      "notification": {
        "channel_id": channelId,
        "sound": sound,
        "default_sound": false,
      }
    },
    "apns": {
      "payload": {
        "aps": {"sound": sound},
      }
    },
    "data": {
      "click_action": "FLUTTER_NOTIFICATION_CLICK",
      "sound": sound,
    },
  },
};

    try {
      final response = await client.post(
        Uri.parse(postUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(messagePayload),
      );

      print('FCM Send response: ${response.statusCode} ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending FCM message: $e');
      return false;
    } finally {
      client.close();
    }
  }
}
