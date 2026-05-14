import 'package:flutter/material.dart';

import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_text_field.dart';

class RegisterForm extends StatelessWidget {
  const RegisterForm({
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onRegister,
    required this.isLoading,
    this.nameError,
    this.emailError,
    this.passwordError,
    this.confirmPasswordError,
    this.generalError,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onRegister;
  final bool isLoading;
  final String? nameError;
  final String? emailError;
  final String? passwordError;
  final String? confirmPasswordError;
  final String? generalError;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Center(
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          width: width > 500 ? 420 : double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create account',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              AppTextField(
                hint: 'Full name',
                controller: nameController,
                errorText: nameError,
              ),
              const SizedBox(height: 16),
              AppTextField(
                hint: 'Email',
                controller: emailController,
                errorText: emailError,
              ),
              const SizedBox(height: 16),
              AppTextField(
                hint: 'Password',
                obscure: true,
                controller: passwordController,
                errorText: passwordError,
              ),
              const SizedBox(height: 16),
              AppTextField(
                hint: 'Confirm password',
                obscure: true,
                controller: confirmPasswordController,
                errorText: confirmPasswordError,
              ),
              if (generalError != null) ...[
                const SizedBox(height: 12),
                Text(
                  generalError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else
                AppButton(text: 'Register', onPressed: onRegister),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
