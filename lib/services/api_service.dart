import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/facility.dart';
import '../models/review.dart';
import '../models/leaderboard.dart';
import 'package:flutter/foundation.dart'; // Для kIsWeb

class ApiService {
  final String _baseUrl = 'http://127.0.0.1:8000';
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Установить авторизационный токен
  void setAuthToken(String token) {
    _headers['Authorization'] = 'Bearer $token';
    print('🔐 Установлен токен авторизации');
  }

  // Удалить авторизационный токен
  void clearAuthToken() {
    _headers.remove('Authorization');
    print('🔓 Токен авторизации удален');
  }

  // ==================== FACILITIES ====================

  /// Получить все объекты
  Future<List<Facility>> getFacilities() async {
    try {
      print('🔄 Загружаю объекты с сервера...');
      final response = await http.get(
        Uri.parse('$_baseUrl/facilities/'),
        headers: _headers,
      );

      print('📊 Статус ответа: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final facilities = data.map((json) => Facility.fromJson(json)).toList();
        print('✅ Загружено объектов: ${facilities.length}');
        return facilities;
      } else {
        print('❌ Ошибка сервера: ${response.statusCode} - ${response.body}');
        throw Exception('Ошибка загрузки объектов: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Ошибка загрузки объектов: $e');
      throw Exception('Сетевая ошибка: $e');
    }
  }

  /// Создать новый объект
  Future<Facility> createFacility(Map<String, dynamic> facilityData) async {
    try {
      print('🔄 Создаю новый объект...');
      print('📦 Отправляемые данные: $facilityData');

      // Определяем URL
      String baseUrl = kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

      final response = await http.post(
        Uri.parse('$baseUrl/facilities/'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: json.encode(facilityData),
      );

      print('📊 Статус ответа: ${response.statusCode}');
      print('📄 Тело ответа: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        try {
          final newFacility = Facility.fromJson(json.decode(response.body));
          print('✅ Объект создан успешно: ${newFacility.name}');
          return newFacility;
        } catch (e) {
          print('❌ Ошибка парсинга ответа: $e');
          throw Exception('Ошибка парсинга ответа: $e');
        }
      } else {
        print('❌ Ошибка сервера: ${response.statusCode} - ${response.body}');
        throw Exception('Ошибка создания объекта: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Сетевая ошибка создания объекта: $e');

      // Пробуем альтернативный URL
      print('🔄 Пробую альтернативный URL...');
      try {
        String altUrl = kIsWeb ? 'http://127.0.0.1:8000' : 'http://localhost:8000';
        final altResponse = await http.post(
          Uri.parse('$altUrl/facilities/'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(facilityData),
        );

        if (altResponse.statusCode == 200 || altResponse.statusCode == 201) {
          return Facility.fromJson(json.decode(altResponse.body));
        }
      } catch (e2) {
        print('❌ Альтернативный URL тоже не сработал: $e2');
      }

      throw Exception('Сетевая ошибка: $e');
    }
  }

  /// Получить объект по ID
  Future<Facility> getFacilityById(int id) async {
    try {
      print('🔄 Загружаю объект ID: $id');
      final response = await http.get(
        Uri.parse('$_baseUrl/facilities/$id/'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final facility = Facility.fromJson(json.decode(response.body));
        print('✅ Объект загружен: ${facility.name}');
        return facility;
      } else {
        throw Exception('Ошибка загрузки объекта: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Ошибка загрузки объекта: $e');
      throw Exception('Сетевая ошибка: $e');
    }
  }

  // ==================== REVIEWS ====================

  /// Получить отзывы для объекта
  Future<List<Review>> getReviewsForFacility(int facilityId) async {
    try {
      print('🔄 Загружаю отзывы для объекта ID: $facilityId');

      // Пробуем разные URL для разных платформ
      String baseUrl;

      // Для веб
      if (kIsWeb) {
        baseUrl = 'http://localhost:8000';
      }
      // Для Android эмулятора
      else {
        baseUrl = 'http://10.0.2.2:8000';
      }

      // Пробуем разные варианты
      List<String> urlsToTry = [
        '$baseUrl/reviews/$facilityId',          // Основной URL
        'http://localhost:8000/reviews/$facilityId',  // Локальный хост
        'http://127.0.0.1:8000/reviews/$facilityId',  // 127.0.0.1
        'http://10.0.2.2:8000/reviews/$facilityId',   // Android эмулятор
      ];

      for (int i = 0; i < urlsToTry.length; i++) {
        final url = Uri.parse(urlsToTry[i]);
        print('🔄 Пробую URL [$i]: $url');

        try {
          final response = await http.get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ).timeout(const Duration(seconds: 10));

          print('📊 Статус ответа: ${response.statusCode}');

          if (response.statusCode == 200) {
            print('✅ URL работает: ${urlsToTry[i]}');

            try {
              final List<dynamic> data = json.decode(response.body);
              print('📄 Получено данных: ${data.length} элементов');

              final reviews = data.map((json) => Review.fromJson(json)).toList();
              print('✅ Загружено отзывов: ${reviews.length}');

              // Логирование каждого отзыва
              for (var review in reviews) {
                print('   - ID: ${review.id}, Пользователь: ${review.user}, Комментарий: "${review.comment}"');
              }

              return reviews;
            } catch (e) {
              print('❌ Ошибка парсинга JSON: $e');
              print('   Тело ответа: ${response.body}');
              continue; // Пробуем следующий URL
            }
          } else if (response.statusCode != 200) {
            print('❌ HTTP ошибка ${response.statusCode} для URL: ${urlsToTry[i]}');
            continue; // Пробуем следующий URL
          }
        } catch (e) {
          print('❌ Ошибка сети для URL ${urlsToTry[i]}: $e');
          continue; // Пробуем следующий URL
        }
      }

      print('⚠️ Все URL не сработали, возвращаю пустой список');
      return [];

    } catch (e) {
      print('❌ Критическая ошибка загрузки отзывов: $e');
      return [];
    }
  }

  /// Создать отзыв
  Future<Review> createReview(Map<String, dynamic> reviewData) async {
    try {
      print('🔄 Создаю новый отзыв...');
      print('📦 Отправляемые данные: $reviewData');

      // Определяем базовый URL
      String baseUrl = kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

      final url = Uri.parse('$baseUrl/reviews/');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: json.encode(reviewData),
      );

      print('📊 Статус ответа: ${response.statusCode}');
      print('📄 Тело ответа: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        try {
          final newReview = Review.fromJson(json.decode(response.body));
          print('✅ Отзыв создан успешно: ID ${newReview.id}');
          return newReview;
        } catch (e) {
          print('❌ Ошибка парсинга ответа: $e');
          throw Exception('Ошибка парсинга ответа: $e');
        }
      } else {
        print('❌ Ошибка сервера: ${response.statusCode} - ${response.body}');
        throw Exception('Ошибка создания отзыва: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Сетевая ошибка создания отзыва: $e');

      // Подробная диагностика
      if (e is http.ClientException) {
        print('🔍 ClientException details: ${e.message}');
        print('🔍 URI: ${e.uri}');
      }

      // Пробуем альтернативный URL
      print('🔄 Пробую альтернативный URL...');
      try {
        String altUrl = kIsWeb ? 'http://127.0.0.1:8000' : 'http://localhost:8000';
        final altResponse = await http.post(
          Uri.parse('$altUrl/reviews/'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(reviewData),
        );

        if (altResponse.statusCode == 200 || altResponse.statusCode == 201) {
          return Review.fromJson(json.decode(altResponse.body));
        }
      } catch (e2) {
        print('❌ Альтернативный URL тоже не сработал: $e2');
      }

      throw Exception('Сетевая ошибка: $e');
    }
  }

  // ==================== LEADERBOARD ====================

  /// Получить рейтинг пользователей
  Future<List<UserRanking>> getLeaderboard() async {
    try {
      print('🔄 Загружаю рейтинг пользователей...');
      final response = await http.get(
        Uri.parse('$_baseUrl/leaderboard/'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final leaderboard = data.map((json) => UserRanking.fromJson(json)).toList();
        print('✅ Загружено пользователей в рейтинге: ${leaderboard.length}');
        return leaderboard;
      } else {
        print('❌ Ошибка загрузки рейтинга: ${response.statusCode}');
        // Возвращаем тестовые данные для демонстрации
        return _getMockLeaderboard();
      }
    } catch (e) {
      print('❌ Ошибка загрузки рейтинга: $e');
      // Возвращаем тестовые данные для демонстрации
      return _getMockLeaderboard();
    }
  }

  // Мок-данные для демонстрации
  List<UserRanking> _getMockLeaderboard() {
    return [
      UserRanking(
        name: 'Иван Сидоров',
        points: 2540,
        reviewsCount: 45,
        level: 25,
        rank: 1,
        title: 'Легенда города',
      ),
      UserRanking(
        name: 'Мария Иванова',
        points: 1980,
        reviewsCount: 32,
        level: 20,
        rank: 2,
        title: 'Эксперт здоровья',
      ),
      UserRanking(
        name: 'Алексей Петров',
        points: 1250,
        reviewsCount: 21,
        level: 12,
        rank: 3,
        title: 'Активный житель',
      ),
      UserRanking(
        name: 'Ольга Смирнова',
        points: 980,
        reviewsCount: 18,
        level: 10,
        rank: 4,
        title: 'Любитель города',
      ),
      UserRanking(
        name: 'Дмитрий Козлов',
        points: 750,
        reviewsCount: 15,
        level: 8,
        rank: 5,
        title: 'Новичок',
      ),
    ];
  }

  // ==================== MOCK DATA FOR TESTING ====================

  /// Мок-данные для тестирования (если сервер не доступен)
  Future<List<Facility>> getMockFacilities() async {
    print('📱 Использую мок-данные объектов');
    await Future.delayed(const Duration(seconds: 1));

    return [
      Facility(
        id: 1,
        name: 'Городская больница №1',
        cfAddress: 'Тула, ул. Первомайская, 13',
        cfLatitude: 54.1931,
        cfLongitude: 37.6184,
        category: 'Больница',
        cfType: 2,
        cfCode: 2,
      ),
      Facility(
        id: 2,
        name: 'Аптека №123',
        cfAddress: 'Тула, пр. Ленина, 58',
        cfLatitude: 54.2025,
        cfLongitude: 37.6210,
        category: 'Аптека',
        cfType: 7,
        cfCode: 7,
      ),
      Facility(
        id: 3,
        name: 'Стоматология Улыбка',
        cfAddress: 'Тула, ул. Советская, 25',
        cfLatitude: 54.1889,
        cfLongitude: 37.6150,
        category: 'Стоматология',
        cfType: 3,
        cfCode: 3,
      ),
      Facility(
        id: 4,
        name: 'Спортзал Атлант',
        cfAddress: 'Тула, ул. Кирова, 42',
        cfLatitude: 54.1950,
        cfLongitude: 37.6250,
        category: 'Спортзал',
        cfType: 5,
        cfCode: 5,
      ),
      Facility(
        id: 5,
        name: 'Парк Победы',
        cfAddress: 'Тула, Центральный парк',
        cfLatitude: 54.1850,
        cfLongitude: 37.6050,
        category: 'Парк',
        cfType: 6,
        cfCode: 6,
      ),
    ];
  }

  /// Мок-создание объекта
  Future<Facility> createMockFacility(Map<String, dynamic> facilityData) async {
    print('📱 Использую мок-создание объекта');
    await Future.delayed(const Duration(seconds: 2));

    return Facility(
      id: DateTime.now().millisecondsSinceEpoch,
      name: facilityData['name'] ?? 'Новый объект',
      cfAddress: facilityData['cfAddress'] ?? 'Адрес не указан',
      cfLatitude: facilityData['cfLatitude'] ?? 54.1931,
      cfLongitude: facilityData['cfLongitude'] ?? 37.6184,
      category: facilityData['category'] ?? 'Другое',
      cfType: _getCfTypeCode(facilityData['category'] ?? 'other'),
      cfCode: _getCfCode(facilityData['category'] ?? 'other'),
    );
  }

  // Вспомогательные методы для преобразования типов
  int _getCfTypeCode(String type) {
    switch (type) {
      case 'clinic': return 1;
      case 'hospital': return 2;
      case 'dentist': return 3;
      case 'pharmacy': return 7;
      case 'healthy_food': return 8;
      case 'alcohol': return 9;
      case 'tobacco': return 10;
      case 'gym': return 5;
      case 'park': return 6;
      default: return 0;
    }
  }

  int _getCfCode(String type) {
    return _getCfTypeCode(type);
  }
}