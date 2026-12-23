import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../l10n/app_lang.dart';
import '../models/crop_result.dart';
import 'offline_model.dart';

class ChatMessage {
  final bool fromUser;
  final String text;
  const ChatMessage(this.fromUser, this.text);
}

/// An error with text that is ready to show to the user.
class AiException implements Exception {
  final String message;
  const AiException(this.message);
}

class ApiService {
  // Local backend: flutter run --dart-define=API_URL=http://localhost:8000
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://agrismart-production-c589.up.railway.app',
  );

  /// Asks the server, and uses the model on the phone if it can't be reached.
  /// [readings] in the order of readingKeys.
  static Future<CropResult> predictCrop(List<double> readings) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/predict'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nitrogen': readings[0],
              'phosphorus': readings[1],
              'potassium': readings[2],
              'temperature': readings[3],
              'humidity': readings[4],
              'ph': readings[5],
              'rainfall': readings[6],
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        return CropResult.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
      }
    } catch (_) {
      // No internet, or the server is down.
    }
    return (await OfflineModel.load()).predict(readings);
  }

  static Future<String> chat(List<ChatMessage> messages) {
    final recent = messages.length > 10
        ? messages.sublist(messages.length - 10)
        : messages;
    return _ask('/chat', {
      'messages': [
        for (final m in recent)
          {'role': m.fromUser ? 'user' : 'model', 'text': m.text},
      ],
    });
  }

  static Future<String> checkLeaf(Uint8List image) {
    final mime = image.length > 1 && image[0] == 0x89
        ? 'image/png'
        : image.length > 1 && image[0] == 0x52
            ? 'image/webp'
            : 'image/jpeg';
    return _ask('/disease', {'image': base64Encode(image), 'mime_type': mime});
  }

  static Future<String> _ask(String path, Map<String, dynamic> body) async {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${token ?? ''}',
            },
            body: jsonEncode({...body, 'language': AppLang.isUrdu ? 'ur' : 'en'}),
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      throw AiException(tr('need_internet'));
    }
    switch (response.statusCode) {
      case 200:
        return jsonDecode(utf8.decode(response.bodyBytes))['reply'] as String;
      case 401:
        throw AiException(tr('sign_in_again'));
      case 429:
        throw AiException(tr('err_rate'));
      case 503:
        throw AiException(tr('ai_off'));
      default:
        throw AiException(tr('unexpected'));
    }
  }
}
