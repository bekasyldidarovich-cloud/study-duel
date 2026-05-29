import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  static const routeName = '/about';
  const AboutScreen({super.key});

  static const Color accentColor = Color(0xFFFF006E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About / Identity'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/college_logo.png',
                  height: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  'StudyDuel Final Project',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const ListTile(
                  leading: Icon(Icons.badge_outlined),
                  title: Text('Student ID'),
                  subtitle: Text('090131553052'),
                ),
                const ListTile(
                  leading: Icon(Icons.palette_outlined),
                  title: Text('Accent Color'),
                  subtitle: Text('#FF006E • Hot Pink'),
                ),
                const ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text('College Logo'),
                  subtitle: Text('Included as project identity asset'),
                  iconColor: accentColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
