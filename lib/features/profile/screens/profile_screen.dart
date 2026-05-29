import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../auth/screens/login_screen.dart';
import '../../system/screens/about_screen.dart';
import '../../system/screens/notifications_screen.dart';
import '../../system/screens/settings_screen.dart';
import 'achievements_screen.dart';
import 'edit_profile_screen.dart';
import 'leaderboard_screen.dart';
import 'search_users_screen.dart';
import 'statistics_screen.dart';

class ProfileScreen extends StatelessWidget {
  static const routeName = '/profile';
  const ProfileScreen({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    const Color accentColor = Color(0xFFFF006E);
    const Color purpleColor = Color(0xFF8338EC);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(
          child: Text('Please login first.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() ?? {};

          final displayName =
              data['displayName'] ?? user.displayName ?? 'Student';
          final email = data['email'] ?? user.email ?? 'No email';
          final streak = data['streak'] ?? 0;
          final wins = data['wins'] ?? 0;
          final totalDuels = data['totalDuels'] ?? 0;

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
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: Colors.white,
                      child: Text(
                        displayName.toString().isNotEmpty
                            ? displayName.toString()[0].toUpperCase()
                            : 'S',
                        style: const TextStyle(
                          color: accentColor,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      displayName.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      email.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Student ID: 090131553052',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      icon: Icons.local_fire_department_outlined,
                      value: '$streak',
                      label: 'Streak',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ProfileStatCard(
                      icon: Icons.emoji_events_outlined,
                      value: '$wins',
                      label: 'Wins',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ProfileStatCard(
                      icon: Icons.bolt_outlined,
                      value: '$totalDuels',
                      label: 'Duels',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.edit_outlined,
                color: accentColor,
                title: 'Edit Profile',
                subtitle: 'Update your name and profile data',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    EditProfileScreen.routeName,
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.search_outlined,
                color: purpleColor,
                title: 'Search Users',
                subtitle: 'Find classmates by name or email',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    SearchUsersScreen.routeName,
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Progress',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.leaderboard_outlined,
                color: accentColor,
                title: 'Leaderboard',
                subtitle: 'Compare wins with other students',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    LeaderboardScreen.routeName,
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.emoji_events_outlined,
                color: purpleColor,
                title: 'Achievements',
                subtitle: 'Badges and learning milestones',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AchievementsScreen.routeName,
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.bar_chart_outlined,
                color: accentColor,
                title: 'Statistics',
                subtitle: 'Track your study and duel progress',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    StatisticsScreen.routeName,
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'System',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.notifications_outlined,
                color: purpleColor,
                title: 'Notifications',
                subtitle: 'Practice reminders and updates',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    NotificationsScreen.routeName,
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.settings_outlined,
                color: accentColor,
                title: 'Settings',
                subtitle: 'App preferences',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    SettingsScreen.routeName,
                  );
                },
              ),
              _ProfileMenuItem(
                icon: Icons.info_outline,
                color: purpleColor,
                title: 'About / Identity',
                subtitle: 'Logo, project color and student ID',
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AboutScreen.routeName,
                  );
                },
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _ProfileStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFFFF006E);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(
              icon,
              color: accentColor,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
