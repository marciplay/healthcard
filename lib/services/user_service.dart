import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class UserService {
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<User> getCurrentUser() async {
    // Имитация загрузки с сервера
    await Future.delayed(const Duration(seconds: 1));

    return User(
      id: 1,
      name: 'Алексей Петров',
      email: 'alex@example.com',
      points: 1250,
      level: 12,
      reviewsCount: 47,
      facilitiesAdded: 8,
      photosAdded: 23,
      badges: _getDemoBadges(),
      recentActivities: _getDemoActivities(),
      joinedDate: DateTime.now().subtract(const Duration(days: 90)),
      city: 'Тула',
      avatarUrl: '',
    );
  }

  List<UserBadge> _getDemoBadges() {
    return [
      UserBadge(
        id: '1',
        name: 'Первопроходец',
        description: 'Добавил первый объект на карту',
        icon: '🥇',
        earnedDate: DateTime.now().subtract(const Duration(days: 85)),
        color: Colors.amber, // Убрали .value
      ),
      UserBadge(
        id: '2',
        name: 'Активный житель',
        description: 'Оставил более 20 отзывов',
        icon: '🏆',
        earnedDate: DateTime.now().subtract(const Duration(days: 45)),
        color: Colors.green, // Убрали .value
      ),
      UserBadge(
        id: '3',
        name: 'Фотограф города',
        description: 'Добавил более 10 фотографий',
        icon: '📸',
        earnedDate: DateTime.now().subtract(const Duration(days: 30)),
        color: Colors.purple, // Убрали .value
      ),
      UserBadge(
        id: '4',
        name: 'Эксперт здоровья',
        description: 'Достиг 10 уровня',
        icon: '👨‍⚕️',
        earnedDate: DateTime.now().subtract(const Duration(days: 15)),
        color: Colors.blue, // Убрали .value
      ),
      UserBadge(
        id: '5',
        name: 'Топ-10 города',
        description: 'Вошел в топ-10 активных пользователей',
        icon: '⭐',
        earnedDate: DateTime.now().subtract(const Duration(days: 7)),
        color: Colors.red, // Убрали .value
      ),
      UserBadge(
        id: '6',
        name: 'Картограф',
        description: 'Добавил 5+ новых объектов',
        icon: '🗺️',
        earnedDate: DateTime.now().subtract(const Duration(days: 60)),
        color: Colors.orange, // Убрали .value
      ),
    ];
  }

  List<UserActivity> _getDemoActivities() {
    return [
      UserActivity(
        id: '1',
        type: 'achievement',
        title: 'Получено достижение: "Топ-10 города"',
        description: 'Вы вошли в топ-10 активных пользователей Тулы',
        pointsEarned: 50,
        date: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      UserActivity(
        id: '2',
        type: 'review',
        title: 'Оставлен отзыв о поликлинике',
        description: 'Городская поликлиника №1',
        pointsEarned: 15,
        date: DateTime.now().subtract(const Duration(days: 1)),
        targetName: 'Городская поликлиника №1',
        targetId: '1',
      ),
      UserActivity(
        id: '3',
        type: 'photo',
        title: 'Добавлены фотографии',
        description: 'Аптека "Ригла" на проспекте Ленина',
        pointsEarned: 10,
        date: DateTime.now().subtract(const Duration(days: 1)),
        targetName: 'Аптека «Ригла»',
        targetId: '4',
      ),
      UserActivity(
        id: '4',
        type: 'facility',
        title: 'Добавлен новый объект',
        description: 'Новая аптека на улице Советской',
        pointsEarned: 50,
        date: DateTime.now().subtract(const Duration(days: 2)),
        targetName: 'Аптека на Советской',
        targetId: '15',
      ),
      UserActivity(
        id: '5',
        type: 'review',
        title: 'Оставлен отзыв о больнице',
        description: 'Областная клиническая больница',
        pointsEarned: 10,
        date: DateTime.now().subtract(const Duration(days: 3)),
        targetName: 'Областная клиническая больница',
        targetId: '3',
      ),
      UserActivity(
        id: '6',
        type: 'achievement',
        title: 'Получено достижение: "Фотограф города"',
        description: 'Вы добавили более 10 фотографий объектов',
        pointsEarned: 30,
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
      UserActivity(
        id: '7',
        type: 'review',
        title: 'Оставлен отзыв о спортзале',
        description: 'Фитнес-центр "Атлет"',
        pointsEarned: 10,
        date: DateTime.now().subtract(const Duration(days: 7)),
        targetName: 'Фитнес-центр "Атлет"',
        targetId: '25',
      ),
    ];
  }

  Future<User> updateUser(User user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/${user.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(user.toJson()), // Используем метод toJson из User
    );

    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else {
      throw Exception('Ошибка обновления пользователя');
    }
  }

  // Вспомогательный метод для частичного обновления
  Map<String, dynamic> _userToJson(User user) {
    return {
      'name': user.name,
      'email': user.email,
      'points': user.points,
      'level': user.level,
      'city': user.city,
    };
  }
}