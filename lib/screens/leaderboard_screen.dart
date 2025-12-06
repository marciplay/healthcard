import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  final List<LeaderboardUser> topUsers = [
    LeaderboardUser(
      name: 'Иван Сидоров',
      points: 2540,
      level: 25,
      city: 'Тула',
      avatar: '👑',
    ),
    LeaderboardUser(
      name: 'Мария Иванова',
      points: 1980,
      level: 20,
      city: 'Тула',
      avatar: '👩‍⚕️',
    ),
    LeaderboardUser(
      name: 'Алексей Петров',
      points: 1250,
      level: 12,
      city: 'Тула',
      avatar: '👨‍💻',
    ),
    LeaderboardUser(
      name: 'Ольга Смирнова',
      points: 980,
      level: 10,
      city: 'Щёкино',
      avatar: '👩‍🏫',
    ),
    LeaderboardUser(
      name: 'Дмитрий Козлов',
      points: 750,
      level: 8,
      city: 'Тула',
      avatar: '👨‍🔧',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рейтинг пользователей'),
      ),
      body: Column(
        children: [
          // Заголовок
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.amber.shade50,
            child: Row(
              children: [
                const Icon(Icons.leaderboard, color: Colors.amber),
                const SizedBox(width: 12),
                const Text(
                  'Топ-5 активных жителей',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: const Text('Тула и область'),
                  backgroundColor: Colors.amber.shade100,
                ),
              ],
            ),
          ),

          // Список лидеров
          Expanded(
            child: ListView.builder(
              itemCount: topUsers.length,
              itemBuilder: (context, index) {
                final user = topUsers[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getRankColor(index),
                      child: Text(
                        user.avatar,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    title: Text(
                      user.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${user.city} • Уровень ${user.level}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${user.points}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        const Text(
                          'баллов',
                          style: TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    onTap: () {
                      // Показать детали пользователя
                    },
                  ),
                );
              },
            ),
          ),

          // Фильтры
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.filter_list),
                    label: const Text('Фильтры'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh),
                    label: const Text('Обновить'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber.shade200;
      case 1:
        return Colors.grey.shade300;
      case 2:
        return Colors.orange.shade200;
      default:
        return Colors.blue.shade50;
    }
  }
}

class LeaderboardUser {
  final String name;
  final int points;
  final int level;
  final String city;
  final String avatar;

  LeaderboardUser({
    required this.name,
    required this.points,
    required this.level,
    required this.city,
    required this.avatar,
  });
}