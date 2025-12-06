import 'package:flutter/material.dart';

class FacilityTypeUtils {
  static List<String> getAllTypes() {
    return [
      'healthy_food',
      'alcohol',
      'tobacco',
      'clinic',
      'pharmacy',
      'gym',
      'park',
      'other',
    ];
  }

  static String getIcon(String type) {
    switch (type) {
      case 'healthy_food':
        return '🥗';
      case 'alcohol':
        return '🍷';
      case 'tobacco':
        return '🚬';
      case 'clinic':
        return '🏥';
      case 'pharmacy':
        return '💊';
      case 'gym':
        return '💪';
      case 'park':
        return '🌳';
      default:
        return '📍';
    }
  }

  static String getName(String type) {
    switch (type) {
      case 'healthy_food':
        return 'Здоровое питание';
      case 'alcohol':
        return 'Алкоголь';
      case 'tobacco':
        return 'Табак';
      case 'clinic':
        return 'Поликлиника';
      case 'pharmacy':
        return 'Аптека';
      case 'gym':
        return 'Спортзал';
      case 'park':
        return 'Парк';
      default:
        return 'Другое';
    }
  }

  static Color getColor(String type) {
    switch (type) {
      case 'healthy_food':
        return Colors.green;
      case 'alcohol':
        return Colors.red;
      case 'tobacco':
        return Colors.brown;
      case 'clinic':
        return Colors.blue;
      case 'pharmacy':
        return Colors.purple;
      case 'gym':
        return Colors.orange;
      case 'park':
        return Colors.green.shade800;
      default:
        return Colors.grey;
    }
  }
}