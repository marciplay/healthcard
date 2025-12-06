import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/leaderboard.dart';

class LeaderboardService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<List<UserRanking>> getLeaderboard() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/leaderboard/'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      print('Get leaderboard status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => UserRanking.fromJson(json)).toList();
      } else {
        throw Exception('Ошибка сервера: ${response.statusCode}');
      }
    } catch (e) {
      print('Ошибка загрузки рейтинга: $e');
      rethrow;
    }
  }
}