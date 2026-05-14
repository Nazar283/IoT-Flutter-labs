import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/cubits/auth/auth_cubit.dart';
import 'package:my_project/cubits/connectivity/connectivity_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  Future<void> _checkSession() async {
    // Auto-login exception: calling API via cubit is allowed here
    final loggedIn = await context.read<AuthCubit>().tryAutoLogin();
    if (!mounted) return;
    if (loggedIn) {
      await Navigator.pushReplacementNamed(context, AppRoutes.home);
      if (!mounted) return;
      if (!context.read<ConnectivityCubit>().state) {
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
