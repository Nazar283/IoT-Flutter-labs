import 'package:flutter/material.dart';

import '../../core/theme/theme_controller.dart';
import '../../widgets/info_tile.dart';

class ProfilePage extends StatelessWidget {
  final ThemeController themeController;

  const ProfilePage({super.key, required this.themeController});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),

      body: Center(
        child: Container(
          width: width > 600 ? 500 : double.infinity,
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CircleAvatar(
                radius: 40,
                child: Icon(Icons.person, size: 40),
              ),

              const SizedBox(height: 16),

              const Center(
                child: Text(
                  "Nazar Litkevych",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 30),

              const InfoTile(
                icon: Icons.email,
                title: "Email",
                value: "nazarlitkevych23@gmail.com",
              ),

              const InfoTile(
                icon: Icons.security,
                title: "Security Level",
                value: "End-to-End Encryption",
              ),

              const InfoTile(
                icon: Icons.lock,
                title: "Protocol",
                value: "AES-256 + RSA",
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Dark Mode", style: TextStyle(fontSize: 16)),

                  Switch(
                    value: themeController.isDark,
                    onChanged: (value) {
                      themeController.toggleTheme(value);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
