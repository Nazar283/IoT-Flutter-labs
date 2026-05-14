import 'package:flutter/material.dart';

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

  static Map<String, WidgetBuilder> routes() {
    return {
      splash: (_) => const SplashPage(),
      login: (_) => const LoginPage(),
      register: (_) => const RegisterPage(),
      home: (_) => const HomePage(),
      profile: (_) => const ProfilePage(),
    };
  }
}
