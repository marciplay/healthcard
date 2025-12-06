import 'package:flutter/material.dart';

class Facility {
  final int id;
  final String name;
  final String cfAddress;
  final double cfLatitude;
  final double cfLongitude;
  final String category;
  final int? cfType;
  final int? cfCode;
  final String? category2;

  const Facility({
    required this.id,
    required this.name,
    required this.cfAddress,
    required this.cfLatitude,
    required this.cfLongitude,
    required this.category,
    this.cfType,
    this.cfCode,
    this.category2,
  });

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      cfAddress: json['cfAddress'] ?? '',
      cfLatitude: (json['cfLatitude'] is String)
          ? double.tryParse(json['cfLatitude']) ?? 0.0
          : json['cfLatitude']?.toDouble() ?? 0.0,
      cfLongitude: (json['cfLongitude'] is String)
          ? double.tryParse(json['cfLongitude']) ?? 0.0
          : json['cfLongitude']?.toDouble() ?? 0.0,
      category: json['category'] ?? 'Другое',
      category2: json['category2'],
      cfType: json['cfType'] is int ? json['cfType'] : null,
      cfCode: json['cfCode'] is int ? json['cfCode'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cfAddress': cfAddress,
      'cfLatitude': cfLatitude,
      'cfLongitude': cfLongitude,
      'category': category,
      'category2': category2,
      'cfType': cfType,
      'cfCode': cfCode,
    };
  }

  // Геттеры для обратной совместимости
  String get address => cfAddress;
  double get lat => cfLatitude;
  double get lon => cfLongitude;

  // Проверка валидности координат
  bool get hasValidCoordinates {
    return cfLatitude != 0.0 && cfLongitude != 0.0;
  }

  String get categoryIcon {
    final code = cfCode ?? 0;
    switch (code) {
      case 1: // Поликлиники
      case 4: // Центры здоровья
        return '🏥';
      case 7: // Аптеки
        return '💊';
      case 2: // Больницы
        return '🏨';
      case 3: // Стоматологии
        return '🦷';
      case 5: // Спортзалы
        return '💪';
      case 6: // Парки
        return '🌳';
      case 8: // Здоровое питание
        return '🥗';
      case 9: // Алкоголь
        return '🍷';
      case 10: // Табак
        return '🚬';
      default:
        return '📍';
    }
  }

  String get categoryName {
    return category;
  }

  Color get categoryColor {
    final code = cfCode ?? 0;
    switch (code) {
      case 1: // Поликлиники
      case 4: // Центры здоровья
      case 2: // Больницы
        return Colors.blue;
      case 7: // Аптеки
        return Colors.purple;
      case 3: // Стоматологии
        return Colors.orange;
      case 8: // Здоровое питание
        return Colors.green;
      case 9: // Алкоголь
        return Colors.red;
      case 10: // Табак
        return Colors.brown;
      case 5: // Спортзалы
        return Colors.orange.shade800;
      case 6: // Парки
        return Colors.green.shade800;
      default:
        return Colors.grey;
    }
  }
}