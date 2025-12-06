import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart'; // Добавьте этот импорт
import '../services/api_service.dart'; // Добавьте этот импорт
import '../models/review.dart';

class AddReviewScreen extends StatefulWidget {
  final int facilityId;
  final String facilityName;
  final Function(Review)? onReviewAdded;

  const AddReviewScreen({
    super.key,
    required this.facilityId,
    required this.facilityName,
    this.onReviewAdded,
  });

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  final _nicknameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  // Оценки по критериям (1-10)
  int _condition = 5;
  int _convenience = 5;
  int _price = 5;
  int _safety = 5;

  // Настройки пользователя
  bool _isAnonymous = true;
  String _userName = '';

  // Загруженные фотографии
  final List<XFile> _selectedImages = [];
  final List<String> _photoCaptions = [];

  // Состояние загрузки
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Имитация авторизованного пользователя
    _userName = 'Алексей П.';
    _nicknameController.text = _userName;
  }

  @override
  Widget build(BuildContext context) {
    final double averageRating = (_condition + _convenience + _price + _safety) / 4.0;
    final totalPoints = _calculateTotalPoints();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Оставить отзыв'),
        actions: [
          if (_isSubmitting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Информация об объекте
              _buildFacilityInfo(),
              const SizedBox(height: 24),

              // Настройки пользователя
              _buildUserSettings(),
              const SizedBox(height: 24),

              // Система оценок
              _buildRatingSection(averageRating),
              const SizedBox(height: 24),

              // Комментарий
              _buildCommentSection(),
              const SizedBox(height: 24),

              // Фотографии
              _buildPhotosSection(),
              const SizedBox(height: 32),

              // Информация о баллах
              _buildPointsInfo(totalPoints),
              const SizedBox(height: 24),

              // Кнопка отправки
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '👤 Настройки отзыва',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // Переключатель анонимности
            SwitchListTile(
              title: const Text('Опубликовать анонимно'),
              subtitle: const Text('Ваше имя не будет отображаться'),
              value: _isAnonymous,
              onChanged: (value) {
                setState(() {
                  _isAnonymous = value;
                });
              },
              secondary: const Icon(Icons.visibility_off),
            ),

            // Поле для никнейма (если не анонимно)
            if (!_isAnonymous) ...[
              const SizedBox(height: 16),
              const Text(
                'Ваш никнейм:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nicknameController,
                decoration: InputDecoration(
                  hintText: 'Введите ваш никнейм',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                onChanged: (value) {
                  setState(() {
                    _userName = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.info, size: 16, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    'Будет отображаться как: ${_nicknameController.text.isNotEmpty ? _nicknameController.text : "Не указан"}',
                    style: const TextStyle(fontSize: 12, color: Colors.blue),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFacilityInfo() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.location_on, color: Colors.blue, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.facilityName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ваш отзыв поможет другим жителям города',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isAnonymous ? 'Отзыв будет анонимным' : 'От имени: ${_nicknameController.text}',
                    style: TextStyle(
                      fontSize: 12,
                      color: _isAnonymous ? Colors.orange : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSection(double averageRating) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 Оценка по критериям',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Оцените объект по 4 критериям от 1 до 10 баллов',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Критерии
            _buildRatingSlider(
              title: 'Состояние объекта (property)',
              icon: Icons.clean_hands,
              value: _condition,
              onChanged: (value) => setState(() => _condition = value),
            ),
            _buildRatingSlider(
              title: 'Удобство (convenience)',
              icon: Icons.accessibility_new,
              value: _convenience,
              onChanged: (value) => setState(() => _convenience = value),
            ),
            _buildRatingSlider(
              title: 'Стоимость (cost)',
              icon: Icons.attach_money,
              value: _price,
              onChanged: (value) => setState(() => _price = value),
            ),
            _buildRatingSlider(
              title: 'Качество (quality)',
              icon: Icons.security,
              value: _safety,
              onChanged: (value) => setState(() => _safety = value),
            ),

            // Итоговая оценка
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getRatingColor(averageRating).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getRatingColor(averageRating),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Средняя оценка:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Chip(
                    label: Text(
                      '${averageRating.toStringAsFixed(1)}/10',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: _getRatingColor(averageRating),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSlider({
    required String title,
    required IconData icon,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    final double doubleValue = value.toDouble(); // Преобразуем для цвета
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getRatingColor(doubleValue),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$value/10',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: value.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: value.toString(),
            activeColor: _getRatingColor(doubleValue),
            inactiveColor: Colors.grey[300],
            onChanged: (newValue) => onChanged(newValue.toInt()),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💬 Комментарий',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Поделитесь вашими впечатлениями (необязательно)',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commentController,
              maxLines: 5,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: 'Напишите ваш отзыв здесь...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                Text(
                  '${_commentController.text.length}/1000 символов',
                  style: const TextStyle(fontSize: 12, color: Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '📸 Фотографии',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('+${_selectedImages.length * 5} баллов'),
                  backgroundColor: Colors.amber.shade100,
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Добавьте до 5 фотографий объекта',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Сетка фотографий
            if (_selectedImages.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 2,
                  ), // Убрали style: BorderStyle.dashed
                ),
                child: Column(
                  children: [
                    const Icon(Icons.photo_library, size: 48, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'Пока нет фотографий',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: const Text('Добавить фото'),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: _selectedImages.length,
                    itemBuilder: (context, index) {
                      return _buildPhotoItem(index);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_selectedImages.length < 5)
                    OutlinedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.add),
                      label: const Text('Добавить еще фото'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoItem(int index) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: DecorationImage(
              image: FileImage(File(_selectedImages[index].path)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => _removeImage(index),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: TextFormField(
              maxLength: 50,
              style: const TextStyle(color: Colors.white, fontSize: 10),
              decoration: InputDecoration(
                hintText: 'Подпись...',
                hintStyle: const TextStyle(color: Colors.white70),
                counterStyle: const TextStyle(color: Colors.white70),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              onChanged: (value) {
                if (_photoCaptions.length <= index) {
                  _photoCaptions.add(value);
                } else {
                  _photoCaptions[index] = value;
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPointsInfo(int totalPoints) {
    return Card(
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.emoji_events, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'Баллы за активность',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('За отзыв:'),
                const Text('+10 баллов'),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('За ${_selectedImages.length} фото:'),
                Text('+${_selectedImages.length * 5} баллов'),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Итого:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Chip(
                  label: Text(
                    '+$totalPoints баллов',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  backgroundColor: Colors.amber,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting ? null : _submitReview,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        backgroundColor: Colors.green,
      ),
      child: _isSubmitting
          ? const CircularProgressIndicator(color: Colors.white)
          : const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.send, size: 24),
          SizedBox(width: 12),
          Text(
            'Отправить отзыв',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImages() async {
    if (_selectedImages.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Можно добавить не более 5 фотографий'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка при выборе фото: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
      if (_photoCaptions.length > index) {
        _photoCaptions.removeAt(index);
      }
    });
  }

  int _calculateTotalPoints() {
    return 10 + (_selectedImages.length * 5);
  }

  Color _getRatingColor(double rating) {
    if (rating >= 8) return Colors.green;
    if (rating >= 6) return Colors.yellow.shade700;
    if (rating >= 4) return Colors.orange;
    return Colors.red;
  }

  Future<void> _submitReview() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final ApiService apiService = ApiService();

        // Создаем данные для отправки
        final reviewData = {
          'facility_id': widget.facilityId,  // ← ВАЖНО: должно быть facility_id, а не facilityId
          'property': _condition,
          'convenience': _convenience,
          'cost': _price,
          'quality': _safety,
          'comment': _commentController.text.isNotEmpty ? _commentController.text : null,
          'user': _isAnonymous ? null : _nicknameController.text,
        };

        print('🔵 Отправляю отзыв на сервер:');
        print('   facility_id: ${widget.facilityId}');
        print('   property: $_condition');
        print('   convenience: $_convenience');
        print('   cost: $_price');
        print('   quality: $_safety');
        print('   comment: ${_commentController.text}');
        print('   user: ${_isAnonymous ? null : _nicknameController.text}');
        print('   Полный JSON: $reviewData');

        // Отправляем на сервер
        final Review newReview = await apiService.createReview(reviewData);

        print('🟢 Отзыв успешно создан: $newReview');

        // Успешное завершение
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Отзыв успешно отправлен!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );

          // Возвращаем новый отзыв обратно на предыдущий экран
          Navigator.pop(context, newReview);
        }
      } catch (e) {
        print('🔴 Ошибка отправки отзыва: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка отправки: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }
}