import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: const [
          SwitchListTile(
            value: true,
            onChanged: null,
            title: Text('Practice reminders'),
          ),
          SwitchListTile(
            value: false,
            onChanged: null,
            title: Text('Dark mode'),
          ),
        ],
      ),
    );
  }
}
