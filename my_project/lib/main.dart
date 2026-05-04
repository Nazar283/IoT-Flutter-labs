import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/theme/app_theme.dart';
import 'package:my_project/core/theme/theme_controller.dart';
import 'package:my_project/data/repositories/local_device_repository.dart';
import 'package:my_project/data/repositories/local_user_repository.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/device_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController _themeController = ThemeController();
  final AuthService _authService = AuthService(LocalUserRepository());
  final DeviceService _deviceService = DeviceService(LocalDeviceRepository());

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CipherLink IoT',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _themeController.themeMode,
          initialRoute: AppRoutes.login,
          routes: AppRoutes.routes(
            _themeController,
            _authService,
            _deviceService,
          ),
        );
      },
    );
  }
}
