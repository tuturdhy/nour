import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/child_profile.dart';
import '../models/chat_message.dart';
class ApiService {
  // Change this to your actual backend URL
  static const String baseUrl = 'http://10.0.2.2:8080/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:8080/api'; // iOS simulator

  static const Duration _timeout = Duration(seconds: 30);

  // ─── Chat with Gemini AI ───────────────────────────────────────────────────

  static Future<String> sendChatMessage({
    required String message,
    required ChildProfile profile,
    required List<ChatMessage> history,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chat/message'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: json.encode({
              'message': message,
              'childProfile': profile.toJson(),
              'history': history
                  .take(10)
                  .map((ChatMessage m) => {
  'text': m.text,
  'isUser': m.isUser,
})
                  .toList(),
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return data['reply'] ?? 'عذراً، لم أفهم ذلك. هل يمكنك المحاولة مرة أخرى؟';
      } else {
        return 'عذراً، حدث خطأ ما. دعنا نحاول مرة أخرى!';
      }
    } catch (e) {
      return 'لا يمكنني الاتصال الآن. تأكد من اتصالك بالإنترنت.';
    }
  }

  // ─── YouTube Videos ────────────────────────────────────────────────────────

  static Future<List<VideoItem>> getVideos({
    required ChildProfile profile,
    String? category,
    String? query,
  }) async {
    try {
      final params = {
        'childAge': profile.age.toString(),
        'language': profile.language,
        'interests': profile.interests.join(','),
        'hasAutism': profile.hasAutism.toString(),
        if (category != null) 'category': category,
        if (query != null) 'query': query,
      };

      final uri = Uri.parse('$baseUrl/videos/search').replace(queryParameters: params);
      final response = await http.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final List data = json.decode(utf8.decode(response.bodyBytes));
        return data.map((v) => VideoItem.fromJson(v)).toList();
      }
      return _fallbackVideos();
    } catch (e) {
      return _fallbackVideos();
    }
  }

  static List<VideoItem> _fallbackVideos() {
    // Shown when offline
    return [
      VideoItem(
        id: '1',
        title: 'هيا نتعلم الألوان',
        channelName: 'قناة تعليمية',
        thumbnailUrl: '',
        videoId: 'dQw4w9WgXcQ',
        duration: '05:30',
        category: 'colors',
        safetyScore: 1.0,
      ),
    ];
  }

  // ─── Create / Save Child Profile ──────────────────────────────────────────

  static Future<bool> saveProfileToServer(ChildProfile profile) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/profiles'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: json.encode(profile.toJson()),
          )
          .timeout(_timeout);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false; // offline mode ok
    }
  }

  // ─── Learning Content via Gemini ──────────────────────────────────────────

  static Future<Map<String, dynamic>> getLearningContent({
    required ChildProfile profile,
    required String topic, // 'numbers', 'colors', 'social_skills', etc.
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/learn/content'),
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: json.encode({
              'childProfile': profile.toJson(),
              'topic': topic,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes));
      }
    } catch (_) {}
    return {'content': '', 'activity': ''};
  }
}
