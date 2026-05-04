import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    required this.authService,
    required this.connectivityService,
    super.key,
  });

  final AuthService authService;
  final ConnectivityService connectivityService;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final loggedIn = await widget.authService.tryAutoLogin();
    if (!mounted) return;
    if (loggedIn) {
      final connected = await widget.connectivityService.isConnected();
      if (!mounted) return;
      await Navigator.pushReplacementNamed(context, AppRoutes.home);
      if (!connected && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No internet connection. Limited mode.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else {
      await Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
