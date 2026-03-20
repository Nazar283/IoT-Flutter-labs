import 'package:flutter/material.dart';

import '../../pages/home/home_page.dart';
import '../../pages/login/login_page.dart';
import '../../pages/profile/profile_page.dart';
import '../../pages/register/register_page.dart';
import '../theme/theme_controller.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';

  static Map<String, WidgetBuilder> routes(ThemeController themeController) {
    return {
      login: (_) => const LoginPage(),
      register: (_) => const RegisterPage(),
      home: (_) => const HomePage(),
      profile: (_) => ProfilePage(themeController: themeController),
    };
  }
}
