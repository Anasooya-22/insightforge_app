import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/models.dart';
import '../utils/api_config.dart';

class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';
  static const _userIdKey = 'user_id';

  // ─── Auth headers ──────────────────────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: _tokenKey);
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await _storage.write(key: _tokenKey, value: data['token']);
      await _storage.write(key: _userIdKey, value: data['respondent_id']);
      return {'success': true, 'data': data};
    }
    return {'success': false, 'message': data['message'] ?? 'Login failed'};
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required int age,
    required String gender,
    required String location,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConfig.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone_number': phoneNumber,
        'age': age,
        'gender': gender,
        'location': location,
        'device_type': 'App',
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) {
      await _storage.write(key: _tokenKey, value: data['token']);
      await _storage.write(key: _userIdKey, value: data['respondent_id']);
      return {'success': true, 'data': data};
    }
    return {'success': false, 'message': data['message'] ?? 'Registration failed'};
  }

  static Future<void> logout() async {
    await _storage.deleteAll();
  }

  static Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _tokenKey);
    return token != null;
  }

  static Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  // ─── Profile ───────────────────────────────────────────────────────────────
  static Future<Respondent?> getProfile() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.profile),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        return Respondent.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }

  // ─── Tasks ─────────────────────────────────────────────────────────────────
  static Future<List<Task>> getTasks() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.tasks),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Task.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ─── Study with questions ──────────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getStudyFull(String studyId) async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.studyFull(studyId)),
        headers: await _headers(),
      );
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  static Future<List<Question>> getQuestions(String studyId) async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.questions(studyId)),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Question.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  // ─── Submit response ───────────────────────────────────────────────────────
  static Future<bool> submitResponse(SurveyResponse response) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.submitResponse),
        headers: await _headers(),
        body: jsonEncode(response.toJson()),
      );
      return res.statusCode == 200 || res.statusCode == 201;
    } catch (_) {}
    return false;
  }

  // ─── Rewards ───────────────────────────────────────────────────────────────
  static Future<List<Reward>> getRewards() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.rewards),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Reward.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> withdrawReward() async {
    try {
      final res = await http.post(
        Uri.parse(ApiConfig.withdrawReward),
        headers: await _headers(),
      );
      return res.statusCode == 200;
    } catch (_) {}
    return false;
  }

  // ─── History ───────────────────────────────────────────────────────────────
  static Future<List<HistoryItem>> getHistory() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConfig.history),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => HistoryItem.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }
}
