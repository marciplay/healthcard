import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'services/leaderboard_service.dart';
import 'screens/map_screen.dart';
import 'screens/facilities_list_screen.dart';
import 'screens/add_facility_screen.dart';
import 'screens/facility_detail_screen.dart';
import 'screens/add_review_screen.dart';
import 'screens/statistics_screen.dart';
import 'models/facility.dart';

void main() {
  runApp(const HealthMapApp());
}


class HealthMapApp extends StatelessWidget {
  const HealthMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),
        Provider<LeaderboardService>(
          create: (_) => LeaderboardService(),
        ),
      ],
      child: MaterialApp(
        title: 'Карта здоровья Тулы',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const MainScreen(),
          '/add_facility': (context) => const AddFacilityScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/facility_detail') {
            final facility = settings.arguments as Facility;
            return MaterialPageRoute(
              builder: (context) => FacilityDetailScreen(facility: facility),
            );
          }
          if (settings.name == '/add_review') {
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => AddReviewScreen(
                facilityId: args['facilityId'],
                facilityName: args['facilityName'],
              ),
            );
          }
          return null;
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  // ОБЯЗАТЕЛЬНО: массив должен содержать 3 элемента
  List<Widget> get _screens => [
    const MapScreen(),
    const FacilitiesListScreen(),
    const StatisticsScreen(), // ТРЕТИЙ ЭЛЕМЕНТ
  ];

  void _onItemTapped(int index) {
    print('Нажата вкладка: $index');

    // Проверяем что индекс в пределах массива
    if (index >= 0 && index < _screens.length) {
      setState(() {
        _selectedIndex = index;
      });
    } else {
      print('ОШИБКА: индекс $index вне диапазона (0-${_screens.length - 1})');
    }
  }

  @override
  Widget build(BuildContext context) {
    print('Строим MainScreen');
    print('Количество экранов: ${_screens.length}');
    print('Выбранный индекс: $_selectedIndex');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта здоровья Тулы'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/add_facility');
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Карта',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Список',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Статистика',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}