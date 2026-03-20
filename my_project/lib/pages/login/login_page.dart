import 'package:flutter/material.dart';

import '../../core/routing/app_routes.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "CipherLink IoT",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 8),

        Text(
          "Secure communication with IoT devices",
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 40),

        const AppTextField(hint: "Email"),

        const SizedBox(height: 16),

        const AppTextField(hint: "Password", obscure: true),

        const SizedBox(height: 24),

        AppButton(
          text: "Sign in",
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.home);
          },
        ),

        const SizedBox(height: 16),

        TextButton(
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.register);
          },
          child: const Text("Create account"),
        ),
      ],
    );

    return Scaffold(
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          width: width > 500 ? 400 : double.infinity,
          child: content,
        ),
      ),
    );
  }
}
