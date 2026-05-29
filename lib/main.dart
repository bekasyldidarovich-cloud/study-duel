import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/decks/screens/add_card_screen.dart';
import 'features/decks/screens/create_deck_screen.dart';
import 'features/decks/screens/deck_detail_screen.dart';
import 'features/decks/screens/edit_card_screen.dart';
import 'features/decks/screens/my_decks_screen.dart';
import 'features/decks/screens/study_mode_screen.dart';
import 'features/duels/screens/duel_game_screen.dart';
import 'features/duels/screens/duel_lobby_screen.dart';
import 'features/duels/screens/duel_result_screen.dart';
import 'features/profile/screens/achievements_screen.dart';
import 'features/profile/screens/edit_profile_screen.dart';
import 'features/profile/screens/leaderboard_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/profile/screens/search_users_screen.dart';
import 'features/profile/screens/statistics_screen.dart';
import 'features/system/screens/about_screen.dart';
import 'features/system/screens/home_shell.dart';
import 'features/system/screens/notifications_screen.dart';
import 'features/system/screens/settings_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const StudyDuelApp());
}

class StudyDuelApp extends StatelessWidget {
  const StudyDuelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return MaterialApp(
      title: 'StudyDuel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      initialRoute:
          user == null ? RegisterScreen.routeName : HomeShell.routeName,
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        HomeShell.routeName: (_) => const HomeShell(),
        MyDecksScreen.routeName: (_) => const MyDecksScreen(),
        CreateDeckScreen.routeName: (_) => const CreateDeckScreen(),
        DeckDetailScreen.routeName: (_) => const DeckDetailScreen(),
        AddCardScreen.routeName: (_) => const AddCardScreen(),
        EditCardScreen.routeName: (_) => const EditCardScreen(),
        StudyModeScreen.routeName: (_) => const StudyModeScreen(),
        DuelLobbyScreen.routeName: (_) => const DuelLobbyScreen(),
        DuelGameScreen.routeName: (_) => const DuelGameScreen(),
        DuelResultScreen.routeName: (_) => const DuelResultScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        EditProfileScreen.routeName: (_) => const EditProfileScreen(),
        LeaderboardScreen.routeName: (_) => const LeaderboardScreen(),
        SearchUsersScreen.routeName: (_) => const SearchUsersScreen(),
        AchievementsScreen.routeName: (_) => const AchievementsScreen(),
        StatisticsScreen.routeName: (_) => const StatisticsScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
        NotificationsScreen.routeName: (_) => const NotificationsScreen(),
        AboutScreen.routeName: (_) => const AboutScreen(),
      },
    );
  }
}
