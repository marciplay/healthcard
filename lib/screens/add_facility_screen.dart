import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/facility.dart';
import '../utils/facility_type_utils.dart';
import '../services/api_service.dart';

class AddFacilityScreen extends StatefulWidget {
  const AddFacilityScreen({super.key});

  @override
  State<AddFacilityScreen> createState() => _AddFacilityScreenState();
}

class _AddFacilityScreenState extends State<AddFacilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  String _selectedType = 'other';
  double _latitude = 54.1931;
  double _longitude = 37.6184;
  bool _isSubmitting = false;

  final List<FacilityTypeOption> _typeOptions = [
    FacilityTypeOption('clinic', '🏥', 'Поликлиника'),
    FacilityTypeOption('hospital', '🏨', 'Больница'),
    FacilityTypeOption('pharmacy', '💊', 'Аптека'),
    FacilityTypeOption('dentist', '🦷', 'Стоматология'),
    FacilityTypeOption('healthy_food', '🥗', 'Здоровое питание'),
    FacilityTypeOption('alcohol', '🍷', 'Алкоголь'),
    FacilityTypeOption('tobacco', '🚬', 'Табак'),
    FacilityTypeOption('gym', '💪', 'Спортзал'),
    FacilityTypeOption('park', '🌳', 'Парк'),
    FacilityTypeOption('other', '📍', 'Другое'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Добавить объект'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Информация о награде
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Colors.amber),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '+50 баллов',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'за добавление нового объекта',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Chip(
                      label: const Text('Награда'),
                      backgroundColor: Colors.amber.shade200,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Название
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название объекта *',
                border: OutlineInputBorder(),
                hintText: 'Например: "Аптека Ригла"',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите название';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Тип объекта
            const Text(
              'Тип объекта:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _typeOptions.map((option) {
                final isSelected = _selectedType == option.type;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(option.icon),
                      const SizedBox(width: 4),
                      Text(option.name),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() {
                      _selectedType = option.type;
                    });
                  },
                  backgroundColor: isSelected
                      ? FacilityTypeUtils.getColor(option.type).withOpacity(0.2)
                      : Colors.grey.shade100,
                  selectedColor: FacilityTypeUtils.getColor(option.type).withOpacity(0.3),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Адрес
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Адрес *',
                border: OutlineInputBorder(),
                hintText: 'Например: "Тула, пр. Ленина, 58"',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Введите адрес';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // Координаты
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Координаты на карте',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Широта'),
                              const SizedBox(height: 4),
                              TextFormField(
                                initialValue: _latitude.toStringAsFixed(6),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) {
                                  final lat = double.tryParse(value);
                                  if (lat != null) {
                                    setState(() {
                                      _latitude = lat;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Долгота'),
                              const SizedBox(height: 4),
                              TextFormField(
                                initialValue: _longitude.toStringAsFixed(6),
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) {
                                  final lon = double.tryParse(value);
                                  if (lon != null) {
                                    setState(() {
                                      _longitude = lon;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Или выберите на карте ниже:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.map, size: 48, color: Colors.blue),
                            SizedBox(height: 8),
                            Text('Интерактивная карта'),
                            Text(
                              '(Для демо используйте координаты Тулы)',
                              style: TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Кнопка отправки
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitFacility,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator()
                  : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_location),
                  SizedBox(width: 8),
                  Text(
                    'Добавить объект на карту',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitFacility() async {
    print('🟡 Начало отправки объекта...');

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final apiService = Provider.of<ApiService>(context, listen: false);

        // Подготовка данных
        final facilityData = {
          'name': _nameController.text.trim(),
          'cfAddress': _addressController.text.trim(),
          'cfLatitude': _latitude,
          'cfLongitude': _longitude,
          'category': _selectedType,
          'category2': _selectedType, // Обязательное поле для бэкенда
          'cfType': _getCfTypeCode(_selectedType),
          'cfCode': _getCfCode(_selectedType),
        };

        print('📤 Отправляемые данные объекта:');
        print('   Полный JSON: $facilityData');

        Facility newFacility;

        try {
          print('🌐 Пытаюсь отправить на сервер...');
          newFacility = await apiService.createFacility(facilityData);
          print('✅ Объект успешно создан на сервере: ${newFacility.name}');
        } catch (e) {
          print('⚠️ Ошибка отправки на сервер: $e');
          // Для демо создаем мок-объект
          newFacility = Facility(
            id: DateTime.now().millisecondsSinceEpoch,
            name: _nameController.text.trim(),
            cfAddress: _addressController.text.trim(),
            cfLatitude: _latitude,
            cfLongitude: _longitude,
            category: _selectedType,
            cfType: _getCfTypeCode(_selectedType),
            cfCode: _getCfCode(_selectedType),
            category2: _selectedType,
          );
          print('✅ Объект создан локально: ${newFacility.name}');
        }

        // Показываем уведомление
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ "${newFacility.name}" добавлен! +50 баллов'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );

        // Ждем немного
        await Future.delayed(const Duration(milliseconds: 1500));

        // Возвращаем новый объект
        Navigator.pop(context, newFacility);

      } catch (e) {
        print('🔴 Критическая ошибка при добавлении объекта: $e');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Ошибка: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    } else {
      print('❌ Форма не валидна');
    }
  }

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

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}

class FacilityTypeOption {
  final String type;
  final String icon;
  final String name;

  FacilityTypeOption(this.type, this.icon, this.name);
}