import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:my_project/core/network/api_client.dart';
import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/core/theme/app_theme.dart';
import 'package:my_project/cubits/auth/auth_cubit.dart';
import 'package:my_project/cubits/connectivity/connectivity_cubit.dart';
import 'package:my_project/cubits/device/device_cubit.dart';
import 'package:my_project/cubits/mqtt/mqtt_cubit.dart';
import 'package:my_project/cubits/theme/theme_cubit.dart';
import 'package:my_project/data/repositories/local_device_repository.dart';
import 'package:my_project/data/repositories/local_user_repository.dart';
import 'package:my_project/data/repositories/remote_device_repository.dart';
import 'package:my_project/data/repositories/sync_device_repository.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/domain/services/mqtt_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  try {
    await dotenv.load();
  } catch (_) {}

  final apiClient = ApiClient();
  final authService = AuthService(LocalUserRepository());
  final deviceService = DeviceService(
    SyncDeviceRepository(
      remote: RemoteDeviceRepository(
        apiClient,
        tokenProvider: () async => authService.accessToken,
      ),
      local: LocalDeviceRepository(),
    ),
  );

  runApp(
    MyApp(
      authService: authService,
      deviceService: deviceService,
      connectivityService: ConnectivityService(),
      mqttService: MqttService(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    required this.authService,
    required this.deviceService,
    required this.connectivityService,
    required this.mqttService,
    super.key,
  });

  final AuthService authService;
  final DeviceService deviceService;
  final ConnectivityService connectivityService;
  final MqttService mqttService;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(create: (_) => AuthCubit(authService)),
        BlocProvider(create: (_) => DeviceCubit(deviceService)),
        BlocProvider(create: (_) => ConnectivityCubit(connectivityService)),
        BlocProvider(create: (_) => MqttCubit(mqttService)),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (_, themeMode) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CipherLink IoT',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          initialRoute: AppRoutes.splash,
          routes: AppRoutes.routes(),
        ),
      ),
    );
  }
}
