import 'package:flutter/material.dart';

import '../../../shared/widgets/app_button.dart';

class EditProfileScreen extends StatelessWidget {
  static const routeName = '/edit-profile';
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const TextField(
                decoration: InputDecoration(labelText: 'Display name')),
            const SizedBox(height: 20),
            AppButton(
                label: 'Save profile', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }
}
