import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  static const routeName = '/achievements';
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Achievements')),
        body: const Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() ?? {};

          final wins = data['wins'] ?? 0;
          final totalDuels = data['totalDuels'] ?? 0;
          final streak = data['streak'] ?? 0;

          final unlockedCount = [
            totalDuels >= 1,
            totalDuels >= 5,
            wins >= 1,
            wins >= 3,
            streak >= 3,
            streak >= 7,
          ].where((item) => item).length;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.emoji_events_outlined,
                      color: Colors.white,
                      size: 46,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Achievements',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Unlock badges by studying, winning duels, and keeping your streak alive.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _HeroBadgeStat(
                          value: '$unlockedCount',
                          label: 'Unlocked',
                        ),
                        const SizedBox(width: 12),
                        const _HeroBadgeStat(
                          value: '6',
                          label: 'Total',
                        ),
                        const SizedBox(width: 12),
                        _HeroBadgeStat(
                          value: '$streak',
                          label: 'Streak',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Your Badges',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Badges unlock automatically from your Firebase statistics.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 14),
              _AchievementCard(
                icon: Icons.play_circle_outline,
                color: accentColor,
                title: 'First Duel',
                subtitle: 'Complete your first real-time duel.',
                progressText: '$totalDuels / 1 duels',
                unlocked: totalDuels >= 1,
              ),
              _AchievementCard(
                icon: Icons.bolt_outlined,
                color: purpleColor,
                title: 'Duel Starter',
                subtitle: 'Complete 5 duels.',
                progressText: '$totalDuels / 5 duels',
                unlocked: totalDuels >= 5,
              ),
              _AchievementCard(
                icon: Icons.emoji_events_outlined,
                color: Colors.amber,
                title: 'First Win',
                subtitle: 'Win your first duel.',
                progressText: '$wins / 1 wins',
                unlocked: wins >= 1,
              ),
              _AchievementCard(
                icon: Icons.workspace_premium_outlined,
                color: accentColor,
                title: 'Winner Mindset',
                subtitle: 'Win 3 duels.',
                progressText: '$wins / 3 wins',
                unlocked: wins >= 3,
              ),
              _AchievementCard(
                icon: Icons.local_fire_department_outlined,
                color: Colors.orange,
                title: 'Hot Streak',
                subtitle: 'Reach a streak of 3.',
                progressText: '$streak / 3 streak',
                unlocked: streak >= 3,
              ),
              _AchievementCard(
                icon: Icons.whatshot_outlined,
                color: Colors.red,
                title: 'Study Beast',
                subtitle: 'Reach a streak of 7.',
                progressText: '$streak / 7 streak',
                unlocked: streak >= 7,
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _HeroBadgeStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroBadgeStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String progressText;
  final bool unlocked;

  const _AchievementCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.progressText,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Opacity(
        opacity: unlocked ? 1 : 0.55,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      progressText,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                unlocked ? Icons.check_circle_outline : Icons.lock_outline,
                color: unlocked ? Colors.green : Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
