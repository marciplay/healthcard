import 'package:flutter/material.dart';

class Review {
  final int id;
  final int facilityId;
  final int property;
  final int convenience;
  final int cost;
  final int quality;
  final String? comment;
  final DateTime createdAt;
  final String? user;  // Измените с userName на user

  Review({
    required this.id,
    required this.facilityId,
    required this.property,
    required this.convenience,
    required this.cost,
    required this.quality,
    this.comment,
    required this.createdAt,
    this.user,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    print('Parsing review JSON: $json'); // Для отладки

    return Review(
      id: json['id'] ?? 0,
      facilityId: json['facility_id'] ?? 0,
      property: json['property'] ?? 5,
      convenience: json['convenience'] ?? 5,
      cost: json['cost'] ?? 5,
      quality: json['quality'] ?? 5,
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      user: json['user'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'facility_id': facilityId,
      'property': property,
      'convenience': convenience,
      'cost': cost,
      'quality': quality,
      'comment': comment,
      'user': user,
    };
  }

  double get averageRating {
    return (property + convenience + cost + quality) / 4.0;
  }

  String get displayName {
    if (user == null || user!.isEmpty) {
      return 'Анонимный пользователь';
    }
    return user!;
  }

  String get displayAvatar {
    if (user == null || user!.isEmpty) {
      return '👤';
    }
    return user![0].toUpperCase();
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) return 'Сегодня';
    if (difference.inDays == 1) return 'Вчера';
    if (difference.inDays < 7) return '${difference.inDays} дн. назад';

    return '${createdAt.day}.${createdAt.month}.${createdAt.year}';
  }
}