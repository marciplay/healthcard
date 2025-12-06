import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/facility.dart';
import '../models/review.dart';
import '../widgets/review_card.dart';
import 'add_review_screen.dart';

class FacilityDetailScreen extends StatefulWidget {
  final Facility facility;

  const FacilityDetailScreen({super.key, required this.facility});

  @override
  State<FacilityDetailScreen> createState() => _FacilityDetailScreenState();
}

class _FacilityDetailScreenState extends State<FacilityDetailScreen> {
  final ApiService _apiService = ApiService();
  List<Review> _reviews = [];
  List<Review> _localReviews = []; // Локальные отзывы (до загрузки)
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    print('🔄 Загружаю отзывы для объекта ID: ${widget.facility.id}');
    setState(() {
      _isLoading = true;
    });

    try {
      final reviews = await _apiService.getReviewsForFacility(widget.facility.id);
      print('✅ Получено отзывов: ${reviews.length}');
      for (var review in reviews) {
        print('   - Отзыв ID: ${review.id}, Пользователь: ${review.user}, Комментарий: ${review.comment}');
      }

      setState(() {
        _reviews = reviews;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Ошибка загрузки отзывов: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshReviews() async {
    await _loadReviews();
  }

  Future<void> _navigateToAddReview() async {
    print('🚀 Переход на экран добавления отзыва');

    final newReview = await Navigator.push<Review>(
      context,
      MaterialPageRoute(
        builder: (context) => AddReviewScreen(
          facilityId: widget.facility.id,
          facilityName: widget.facility.name,
        ),
      ),
    );

    // Если вернулся новый отзыв, обновляем список
    if (newReview != null) {
      print('🆕 Получен новый отзыв от AddReviewScreen: $newReview');

      // Обновляем список локально
      setState(() {
        _reviews.insert(0, newReview); // Добавляем в начало
      });

      // Также загружаем свежие данные с сервера
      await _loadReviews();
    } else {
      print('⚠️ Вернулся null, отзыв не создан');
    }
  }

  // Добавьте этот метод для расчета среднего рейтинга
  double _calculateAverageRating(List<double> ratings) {
    if (ratings.isEmpty) return 0;
    return ratings.reduce((a, b) => a + b) / ratings.length;
  }

  @override
  Widget build(BuildContext context) {
    print('🏗️ Building FacilityDetailScreen');
    print('   Object ID: ${widget.facility.id}');
    print('   Reviews count: ${_reviews.length}');
    print('   Is loading: $_isLoading');

    // Преобразуем динамический список в List<double>
    final propertyAvg = _calculateAverageRating(
        _reviews.map((r) => r.property.toDouble()).toList());
    final convenienceAvg = _calculateAverageRating(
        _reviews.map((r) => r.convenience.toDouble()).toList());
    final costAvg = _calculateAverageRating(
        _reviews.map((r) => r.cost.toDouble()).toList());
    final qualityAvg = _calculateAverageRating(
        _reviews.map((r) => r.quality.toDouble()).toList());

    final overallAvg = _reviews.isNotEmpty
        ? _calculateAverageRating(_reviews.map((r) => r.averageRating).toList())
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.facility.name),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshReviews,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Информация об объекте
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: widget.facility.categoryColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.facility.categoryColor,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              widget.facility.categoryIcon,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.facility.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.facility.category,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: widget.facility.categoryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.facility.cfAddress,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Рейтинги (если есть отзывы)
                    if (_reviews.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Средние оценки:',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildRatingRow('Общая', overallAvg),
                                  _buildRatingRow('Состояние', propertyAvg),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildRatingRow('Удобство', convenienceAvg),
                                  _buildRatingRow('Стоимость', costAvg),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildRatingRow('Качество', qualityAvg),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${_reviews.length} отзывов',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info, color: Colors.amber),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Пока нет отзывов. Будьте первым, кто оставит отзыв об этом объекте!',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),

              // Заголовок отзывов
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Отзывы пользователей',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_reviews.isNotEmpty)
                      Text(
                        '${_reviews.length} отзывов',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),

              // Список отзывов
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_reviews.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.comment, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'Пока нет отзывов',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Будьте первым, кто оставит отзыв!',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _navigateToAddReview,
                          icon: const Icon(Icons.add_comment),
                          label: const Text('Оставить отзыв'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._reviews.map((review) => ReviewCard(review: review)).toList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddReview,
        icon: const Icon(Icons.add_comment),
        label: const Text('Оставить отзыв'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildRatingRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 12),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _getRatingColor(value),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(double rating) {
    if (rating >= 8) return Colors.green;
    if (rating >= 6) return Colors.yellow.shade700;
    if (rating >= 4) return Colors.orange;
    return Colors.red;
  }
}