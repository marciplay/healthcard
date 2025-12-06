import 'package:flutter/material.dart';

class UserRanking {
  final String name;
  final int points;
  final int reviewsCount;
  final int level;
  final int rank;
  final String title;

  UserRanking({
    required this.name,
    required this.points,
    required this.reviewsCount,
    required this.level,
    required this.rank,
    required this.title,
  });

  factory UserRanking.fromJson(Map<String, dynamic> json) {
    return UserRanking(
      name: json['name'],
      points: json['points'] ?? 0,
      reviewsCount: json['reviews_count'] ?? 0,
      level: json['level'] ?? 1,
      rank: json['rank'] ?? 1,
      title: json['title'] ?? 'Новичок',
    );
  }

  Color get rankColor {
    switch (rank) {
      case 1: return Colors.amber.shade100;
      case 2: return Colors.grey.shade100;
      case 3: return Colors.orange.shade100;
      default: return Colors.white;
    }
  }

  String get rankIcon {
    switch (rank) {
      case 1: return '🥇';
      case 2: return '🥈';
      case 3: return '🥉';
      default: return '$rank';
    }
  }
}