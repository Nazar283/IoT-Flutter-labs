import 'package:flutter/material.dart';

import 'package:my_project/core/theme/theme_controller.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/domain/services/mqtt_service.dart';
import 'package:my_project/pages/home/home_page.dart';
import 'package:my_project/pages/login/login_page.dart';
import 'package:my_project/pages/profile/profile_page.dart';
import 'package:my_project/pages/register/register_page.dart';
import 'package:my_project/pages/splash/splash_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> routes(
    ThemeController themeController,
    AuthService authService,
    DeviceService deviceService,
    ConnectivityService connectivityService,
    MqttService mqttService,
  ) {
    return {
      splash: (_) => SplashPage(
        authService: authService,
        connectivityService: connectivityService,
      ),
      login: (_) => LoginPage(
        authService: authService,
        connectivityService: connectivityService,
      ),
      register: (_) => RegisterPage(authService: authService),
      home: (_) => HomePage(
        authService: authService,
        deviceService: deviceService,
        connectivityService: connectivityService,
        mqttService: mqttService,
      ),
      profile: (_) => ProfilePage(
        themeController: themeController,
        authService: authService,
      ),
    };
  }
}
