import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/facility.dart';
import '../widgets/facility_card.dart';
import 'add_facility_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<Facility> _facilities = [];
  List<Facility> _filteredFacilities = [];
  Facility? _selectedFacility;
  bool _isLoading = true;
  double _currentZoom = 10.0;
  String? _selectedCategory;

  // Контроллер для прокрутки фильтров
  final ScrollController _filterScrollController = ScrollController();

  // Центр Тульской области
  static const LatLng _tulaCenter = LatLng(54.1931, 37.6184);

  @override
  void initState() {
    super.initState();
    _loadFacilities();
    _setupMapController();
  }

  @override
  void dispose() {
    _filterScrollController.dispose();
    super.dispose();
  }

  void _setupMapController() {
    _mapController.mapEventStream.listen((event) {
      if (event is MapEventMoveEnd) {
        setState(() {
          _currentZoom = _mapController.camera.zoom;
        });
      }
    });
  }

  Future<void> _navigateToAddFacility() async {
    print('🚀 Переход на экран добавления объекта');

    final result = await Navigator.push<Facility>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddFacilityScreen(),
      ),
    );

    if (result != null) {
      print('🆕 Получен новый объект от AddFacilityScreen:');
      print('   ID: ${result.id}');
      print('   Name: ${result.name}');
      print('   Category: ${result.category}');

      // Добавляем в список даже если ID совпадает (новый объект)
      setState(() {
        // Проверяем по имени и координатам, а не только по ID
        final isDuplicate = _facilities.any((f) =>
        f.name == result.name &&
            f.cfLatitude == result.cfLatitude &&
            f.cfLongitude == result.cfLongitude
        );

        if (!isDuplicate) {
          _facilities.insert(0, result);
          if (_selectedCategory == null || result.category == _selectedCategory) {
            _filteredFacilities.insert(0, result);
          }

          print('✅ Объект добавлен на карту');
          print('   Всего объектов: ${_facilities.length}');
          print('   Показано объектов: ${_filteredFacilities.length}');

          // Показываем уведомление
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ "${result.name}" добавлен на карту'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );

          // Центрируем карту
          _mapController.move(
            LatLng(result.cfLatitude, result.cfLongitude),
            14.0,
          );

          // Выбираем этот объект
          setState(() {
            _selectedFacility = result;
          });
        } else {
          print('⚠️ Такой объект уже существует');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⚠️ "${result.name}" уже есть на карте'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      });
    } else {
      print('⚠️ Вернулся null, объект не создан');
    }
  }

  Future<void> _loadFacilities() async {
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      final facilities = await apiService.getFacilities();

      setState(() {
        _facilities = facilities;
        _filteredFacilities = facilities;
        _isLoading = false;
      });

      print('Загружено объектов на карту: ${_facilities.length}');

      // Автоматически центрируем на первом объекте с координатами
      if (_facilities.isNotEmpty) {
        final firstValid = _facilities.firstWhere(
              (f) => f.hasValidCoordinates,
          orElse: () => _facilities.first,
        );

        _mapController.move(
          LatLng(firstValid.cfLatitude, firstValid.cfLongitude),
          _currentZoom,
        );
      }
    } catch (e) {
      print('Ошибка загрузки: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      if (category == null) {
        _filteredFacilities = _facilities;
      } else {
        _filteredFacilities = _facilities
            .where((f) => f.category == category)
            .toList();
      }
    });
  }

  List<String> get _availableCategories {
    final categories = _facilities.map((f) => f.category).toSet().toList();
    categories.sort();
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            center: _tulaCenter,
            zoom: _currentZoom,
            maxZoom: 18.0,
            minZoom: 8.0,
            interactiveFlags: InteractiveFlag.all,
            onTap: (_, __) {
              setState(() {
                _selectedFacility = null;
              });
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.health_map',
              tileProvider: NetworkTileProvider(),
            ),
            MarkerLayer(
              markers: _filteredFacilities.map((facility) {
                return Marker(
                  width: _currentZoom > 12 ? 40.0 : 30.0,
                  height: _currentZoom > 12 ? 40.0 : 30.0,
                  point: LatLng(facility.cfLatitude, facility.cfLongitude),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFacility = facility;
                      });
                      _mapController.move(
                        LatLng(facility.cfLatitude, facility.cfLongitude),
                        _currentZoom > 14 ? _currentZoom : 14.0,
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: facility.categoryColor.withOpacity(0.9),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          facility.categoryIcon,
                          style: TextStyle(
                            fontSize: _currentZoom > 12 ? 16.0 : 12.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        // Легенда и фильтры
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Статистика
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Карта Тульской области',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Объектов: ${_facilities.length}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          if (_selectedCategory != null)
                            Text(
                              'Категория: $_selectedCategory',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Chip(
                      label: Text('${_filteredFacilities.length} показано'),
                      backgroundColor: Colors.blue.shade100,
                    ),
                  ],
                ),
              ),

              // Фильтры по категориям
              if (_availableCategories.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        const SizedBox(width: 8),

                        // Кнопка "Все"
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('Все'),
                            selected: _selectedCategory == null,
                            onSelected: (_) => _filterByCategory(null),
                            selectedColor: Colors.blue,
                            labelStyle: TextStyle(
                              color: _selectedCategory == null ? Colors.white : Colors.black,
                            ),
                          ),
                        ),

                        // Категории
                        ..._availableCategories.map((category) {
                          final count = _facilities
                              .where((f) => f.category == category)
                              .length;

                          final isSelected = _selectedCategory == category;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('$category ($count)'),
                              selected: isSelected,
                              onSelected: (_) => _filterByCategory(category),
                              selectedColor: Colors.blue,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),

                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Кнопки управления
        Positioned(
          bottom: 100,
          right: 16,
          child: Column(
            children: [
              FloatingActionButton.small(
                onPressed: () {
                  _mapController.move(_tulaCenter, _currentZoom);
                },
                heroTag: 'center',
                child: const Icon(Icons.center_focus_strong),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                onPressed: () {
                  _mapController.move(
                    _mapController.camera.center,
                    _currentZoom + 1,
                  );
                },
                heroTag: 'zoom_in',
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                onPressed: () {
                  _mapController.move(
                    _mapController.camera.center,
                    _currentZoom - 1,
                  );
                },
                heroTag: 'zoom_out',
                child: const Icon(Icons.remove),
              ),
            ],
          ),
        ),

        // Кнопка добавления нового объекта
        Positioned(
          bottom: 16,
          left: 16,
          child: FloatingActionButton(
            onPressed: _navigateToAddFacility,
            heroTag: 'add_facility',
            child: const Icon(Icons.add_location),
          ),
        ),

        // Карточка выбранного объекта
        if (_selectedFacility != null)
          Positioned(
            bottom: 80,
            left: 16,
            right: 16,
            child: FacilityCard(
              facility: _selectedFacility!,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/facility_detail',
                  arguments: _selectedFacility,
                );
              },
              onClose: () {
                setState(() {
                  _selectedFacility = null;
                });
              },
            ),
          ),
      ],
    );
  }
}