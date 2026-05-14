import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/domain/services/mqtt_service.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/confirm_dialog.dart';
import 'package:my_project/widgets/device_form_dialog.dart';
import 'package:my_project/widgets/home_body.dart';

class HomePage extends StatefulWidget {
  const HomePage({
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
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<DeviceModel>> _devicesFuture;

  @override
  void initState() {
    super.initState();
    _devicesFuture = _loadDevices();
  }

  Future<List<DeviceModel>> _loadDevices() async {
    final devices = await widget.deviceService.getDevices();
    if (devices.isNotEmpty) return devices;
    await widget.deviceService.seedDefaultDevicesIfEmpty();
    return widget.deviceService.getDevices();
  }

  Future<void> _refreshDevices() async {
    setState(() => _devicesFuture = _loadDevices());
    await _devicesFuture;
  }

  Future<void> _showDeviceDialog([DeviceModel? device]) async {
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => DeviceFormDialog(device: device),
    );
    if (result == null) return;
    if (device == null) {
      await widget.deviceService.addDevice(result);
    } else {
      await widget.deviceService.updateDevice(result);
    }
    if (!mounted) return;
    await _refreshDevices();
  }

  Future<void> _deleteDevice(String id) async {
    await widget.deviceService.deleteDevice(id);
    if (!mounted) return;
    await _refreshDevices();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Sign out',
        content: 'Are you sure you want to sign out?',
        confirmText: 'Sign out',
      ),
    );
    if (confirm != true) return;
    await widget.authService.logout();
    if (!mounted) return;
    await Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final columns = width > 700
        ? 3
        : width > 450
        ? 2
        : 1;
    return Scaffold(
      appBar: AppBar(
        title: const Text('CipherLink IoT'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
            icon: const Icon(Icons.person),
          ),
          IconButton(onPressed: _handleLogout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: HomeBody(
        connectivityService: widget.connectivityService,
        mqttService: widget.mqttService,
        devicesFuture: _devicesFuture,
        columns: columns,
        onRefresh: _refreshDevices,
        onEdit: _showDeviceDialog,
        onDelete: _deleteDevice,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showDeviceDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
