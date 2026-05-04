import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.authService,
    required this.connectivityService,
    super.key,
  });

  final AuthService authService;
  final ConnectivityService connectivityService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    final connected =
        await widget.connectivityService.isConnected();
    if (!connected) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'No internet connection. Check your network.';
      });
      return;
    }
    final error = await widget.authService.login(
      _emailController.text.trim().toLowerCase(),
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });
    if (error == null) {
      await Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(24),
            width: width > 500 ? 400 : double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CipherLink IoT',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Secure communication with IoT devices',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                AppTextField(
                  hint: 'Email',
                  controller: _emailController,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  hint: 'Password',
                  obscure: true,
                  controller: _passwordController,
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  AppButton(
                    text: 'Sign in',
                    onPressed: _handleLogin,
                  ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.register),
                  child: const Text('Create account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
