import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SearchUsersScreen extends StatefulWidget {
  static const routeName = '/search-users';
  const SearchUsersScreen({super.key});

  @override
  State<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends State<SearchUsersScreen> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool matchesQuery(Map<String, dynamic> data) {
    if (query.trim().isEmpty) return true;

    final q = query.toLowerCase();
    final name =
        (data['displayName'] ?? data['name'] ?? '').toString().toLowerCase();
    final email = (data['email'] ?? '').toString().toLowerCase();

    return name.contains(q) || email.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Users'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .limit(100)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load users.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs = snapshot.data?.docs ?? [];

          final users = docs.where((doc) {
            if (doc.id == currentUser?.uid) return false;
            return matchesQuery(doc.data());
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFF006E),
                      Color(0xFF8338EC),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.25),
                      blurRadius: 22,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.search_outlined,
                      color: Colors.white,
                      size: 46,
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Find Students',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Search classmates by name or email and compare their learning progress.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    query = value.trim();
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Search users',
                  hintText: 'Type name or email',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              query = '';
                            });
                          },
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _SearchStatCard(
                      icon: Icons.people_outline,
                      value: '${docs.length}',
                      label: 'Total users',
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SearchStatCard(
                      icon: Icons.filter_alt_outlined,
                      value: '${users.length}',
                      label: 'Results',
                      color: purpleColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Results',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              if (users.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: accentColor.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.person_search_outlined,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No users found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try another name or email.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final userDoc in users)
                _UserCard(
                  name: userDoc.data()['displayName'] ??
                      userDoc.data()['name'] ??
                      'Student',
                  email: userDoc.data()['email'] ?? '',
                  wins: userDoc.data()['wins'] ?? 0,
                  totalDuels: userDoc.data()['totalDuels'] ?? 0,
                  streak: userDoc.data()['streak'] ?? 0,
                ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _SearchStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SearchStatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final String name;
  final String email;
  final int wins;
  final int totalDuels;
  final int streak;

  const _UserCard({
    required this.name,
    required this.email,
    required this.wins,
    required this.totalDuels,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);
    final double winRate = totalDuels == 0 ? 0 : wins / totalDuels;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: accentColor.withValues(alpha: 0.12),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: accentColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _UserMiniStat(
                        icon: Icons.emoji_events_outlined,
                        value: '$wins',
                        label: 'Wins',
                      ),
                      const SizedBox(width: 10),
                      _UserMiniStat(
                        icon: Icons.bolt_outlined,
                        value: '$totalDuels',
                        label: 'Duels',
                      ),
                      const SizedBox(width: 10),
                      _UserMiniStat(
                        icon: Icons.percent_outlined,
                        value: '${(winRate * 100).round()}%',
                        label: 'Rate',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                const Icon(
                  Icons.local_fire_department_outlined,
                  color: accentColor,
                ),
                const SizedBox(height: 4),
                Text(
                  '$streak',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserMiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _UserMiniStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: accentColor,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
