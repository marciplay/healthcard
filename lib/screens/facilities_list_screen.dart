import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/facility.dart';
import '../widgets/facility_card.dart';

class FacilitiesListScreen extends StatefulWidget {
  const FacilitiesListScreen({super.key});

  @override
  State<FacilitiesListScreen> createState() => _FacilitiesListScreenState();
}

class _FacilitiesListScreenState extends State<FacilitiesListScreen> {
  List<Facility> _facilities = [];
  List<Facility> _filteredFacilities = [];
  bool _isLoading = true;
  String? _selectedCategory;
  String _searchQuery = '';

  // Контроллер для прокрутки фильтров
  final ScrollController _filterScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  @override
  void dispose() {
    _filterScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFacilities() async {
    try {
      print('🔄 Загружаю объекты для списка...');
      final apiService = Provider.of<ApiService>(context, listen: false);
      final facilities = await apiService.getFacilities();

      setState(() {
        _facilities = facilities;
        _filteredFacilities = facilities;
        _isLoading = false;
      });

      print('✅ Объекты загружены для списка: ${_facilities.length}');
    } catch (e) {
      print('❌ Ошибка загрузки объектов для списка: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterFacilities() {
    List<Facility> result = _facilities;

    // Фильтр по категории
    if (_selectedCategory != null) {
      result = result.where((f) => f.category == _selectedCategory).toList();
    }

    // Фильтр по поиску
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((facility) {
        return facility.name.toLowerCase().contains(query) ||
            facility.cfAddress.toLowerCase().contains(query) ||
            facility.category.toLowerCase().contains(query);
      }).toList();
    }

    setState(() {
      _filteredFacilities = result;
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
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Список объектов'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFacilities,
            tooltip: 'Обновить список',
          ),
        ],
      ),
      body: Column(
        children: [
          // Панель поиска и фильтров
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Поиск
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Поиск объектов...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _filterFacilities();
                  },
                ),

                const SizedBox(height: 12),

                // Фильтр по категориям с горизонтальной прокруткой
                Container(
                  height: 60, // Увеличенная высота для удобства касания
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    controller: _filterScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        const SizedBox(width: 4), // Отступ слева

                        // Кнопка "Все"
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('Все'),
                            selected: _selectedCategory == null,
                            onSelected: (_) {
                              setState(() {
                                _selectedCategory = null;
                              });
                              _filterFacilities();
                            },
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
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategory = category;
                                });
                                _filterFacilities();
                              },
                              selectedColor: Colors.blue,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),

                        const SizedBox(width: 4), // Отступ справа
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Информация о результатах
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Найдено объектов: ${_filteredFacilities.length}',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 14,
                  ),
                ),
                if (_searchQuery.isNotEmpty || _selectedCategory != null)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                        _selectedCategory = null;
                        _filteredFacilities = _facilities;
                      });
                    },
                    child: const Text('Сбросить фильтры'),
                  ),
              ],
            ),
          ),

          // Список объектов
          Expanded(
            child: _filteredFacilities.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Объекты не найдены',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _searchQuery.isNotEmpty
                        ? 'Попробуйте изменить запрос "$_searchQuery"'
                        : 'Измените фильтры поиска',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                        _selectedCategory = null;
                        _filteredFacilities = _facilities;
                      });
                    },
                    child: const Text('Показать все объекты'),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: _loadFacilities,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _filteredFacilities.length,
                itemBuilder: (context, index) {
                  final facility = _filteredFacilities[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FacilityCard(
                      facility: facility,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/facility_detail',
                          arguments: facility,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}