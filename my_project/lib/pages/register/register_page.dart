import 'package:flutter/material.dart';

import '../../core/routing/app_routes.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "Create account",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 32),

        const AppTextField(hint: "Full name"),

        const SizedBox(height: 16),

        const AppTextField(hint: "Email"),

        const SizedBox(height: 16),

        const AppTextField(hint: "Password", obscure: true),

        const SizedBox(height: 16),

        const AppTextField(hint: "Confirm password", obscure: true),

        const SizedBox(height: 24),

        AppButton(
          text: "Register",
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.home);
          },
        ),

        const SizedBox(height: 16),

        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text("Back to login"),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          width: width > 500 ? 420 : double.infinity,
          child: content,
        ),
      ),
    );
  }
}
