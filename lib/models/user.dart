import 'package:flutter/material.dart';

class User {
  final int id;
  final String name;
  final String email;
  final String avatarUrl;
  final int points;
  final int level;
  final int reviewsCount;
  final int facilitiesAdded;
  final int photosAdded;
  final List<UserBadge> badges;
  final List<UserActivity> recentActivities;
  final DateTime joinedDate;
  final String city;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl = '',
    required this.points,
    required this.level,
    this.reviewsCount = 0,
    this.facilitiesAdded = 0,
    this.photosAdded = 0,
    this.badges = const [],
    this.recentActivities = const [],
    required this.joinedDate,
    this.city = 'Тула',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      avatarUrl: json['avatar_url'] ?? '',
      points: json['points'] ?? 0,
      level: json['level'] ?? 1,
      reviewsCount: json['reviews_count'] ?? 0,
      facilitiesAdded: json['facilities_added'] ?? 0,
      photosAdded: json['photos_added'] ?? 0,
      badges: (json['badges'] as List?)
          ?.map((b) => UserBadge.fromJson(b))
          .toList() ?? [],
      recentActivities: (json['recent_activities'] as List?)
          ?.map((a) => UserActivity.fromJson(a))
          .toList() ?? [],
      joinedDate: DateTime.parse(json['joined_date']),
      city: json['city'] ?? 'Тула',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'avatar_url': avatarUrl,
      'points': points,
      'level': level,
      'reviews_count': reviewsCount,
      'facilities_added': facilitiesAdded,
      'photos_added': photosAdded,
      'joined_date': joinedDate.toIso8601String(),
      'city': city,
      'badges': badges.map((badge) => badge.toJson()).toList(),
      'recent_activities': recentActivities.map((activity) => activity.toJson()).toList(),
    };
  }

  double get levelProgress {
    final pointsForNextLevel = level * 100;
    return points > pointsForNextLevel ? 100 : (points / pointsForNextLevel * 100);
  }

  int get pointsToNextLevel {
    return (level * 100) - points;
  }

  int get totalActivity {
    return reviewsCount + facilitiesAdded + photosAdded;
  }

  String get title {
    if (level >= 20) return 'Легенда города';
    if (level >= 15) return 'Эксперт здоровья';
    if (level >= 10) return 'Активный житель';
    if (level >= 5) return 'Любитель города';
    return 'Новичок';
  }

  Color get titleColor {
    if (level >= 20) return Colors.purple;
    if (level >= 15) return Colors.red;
    if (level >= 10) return Colors.orange;
    if (level >= 5) return Colors.green;
    return Colors.blue;
  }
}

class UserBadge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final DateTime earnedDate;
  final Color color;

  UserBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.earnedDate,
    this.color = Colors.amber,
  });

  factory UserBadge.fromJson(Map<String, dynamic> json) {
    String colorHex = json['color'] ?? 'FFD700';
    // Если цвет уже содержит 'FF' в начале, убираем его
    if (colorHex.length == 8 && colorHex.startsWith('FF')) {
      colorHex = colorHex.substring(2);
    }
    return UserBadge(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      earnedDate: DateTime.parse(json['earned_date']),
      color: Color(int.parse('0xFF$colorHex')),
    );
  }

  Map<String, dynamic> toJson() {
    // Преобразуем цвет в шестнадцатеричное значение
    String colorHex = color.value.toRadixString(16).padLeft(8, '0');
    colorHex = colorHex.substring(2); // Убираем 'FF' в начале

    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'earned_date': earnedDate.toIso8601String(),
      'color': colorHex,
    };
  }

  String get formattedDate {
    return '${earnedDate.day}.${earnedDate.month}.${earnedDate.year}'; // Исправлено earnedMonth на earnedDate.month
  }
}

class UserActivity {
  final String id;
  final String type; // 'review', 'facility', 'photo', 'achievement'
  final String title;
  final String description;
  final int pointsEarned;
  final DateTime date;
  final String? targetName;
  final String? targetId;

  UserActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.pointsEarned,
    required this.date,
    this.targetName,
    this.targetId,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id'],
      type: json['type'],
      title: json['title'],
      description: json['description'],
      pointsEarned: json['points_earned'] ?? 0,
      date: DateTime.parse(json['date']),
      targetName: json['target_name'],
      targetId: json['target_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'points_earned': pointsEarned,
      'date': date.toIso8601String(),
      'target_name': targetName,
      'target_id': targetId,
    };
  }

  IconData get icon {
    switch (type) {
      case 'review':
        return Icons.comment;
      case 'facility':
        return Icons.add_location;
      case 'photo':
        return Icons.photo;
      case 'achievement':
        return Icons.emoji_events;
      default:
        return Icons.star;
    }
  }

  Color get iconColor {
    switch (type) {
      case 'review':
        return Colors.green;
      case 'facility':
        return Colors.blue;
      case 'photo':
        return Colors.purple;
      case 'achievement':
        return Colors.amber;
      default:
        return Colors.grey;
    }
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'Сегодня';
    if (difference.inDays == 1) return 'Вчера';
    if (difference.inDays < 7) return '${difference.inDays} дн. назад';

    return '${date.day}.${date.month}.${date.year}';
  }
}