import 'dart:async';

import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/domain/services/mqtt_service.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/connectivity_banner.dart';
import 'package:my_project/widgets/device_card.dart';
import 'package:my_project/widgets/device_form_dialog.dart';
import 'package:my_project/widgets/mqtt_sensor_card.dart';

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
  List<DeviceModel> _devices = [];
  bool _isLoading = true;
  bool _isOnline = true;
  String? _mqttValue;
  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<String>? _mqttSub;

  @override
  void initState() {
    super.initState();
    _loadDevices();
    _initConnectivity();
    _initMqtt();
  }

  Future<void> _initConnectivity() async {
    final connected = await widget.connectivityService.isConnected();
    if (!mounted) return;
    setState(() => _isOnline = connected);
    _connectivitySub = widget.connectivityService.onConnectivityChanged.listen((
      online,
    ) {
      if (mounted) setState(() => _isOnline = online);
    });
  }

  Future<void> _initMqtt() async {
    await widget.mqttService.connect();
    _mqttSub = widget.mqttService.onData.listen((value) {
      if (mounted) setState(() => _mqttValue = value);
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _mqttSub?.cancel();
    widget.mqttService.disconnect();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    await widget.deviceService.seedDefaultDevicesIfEmpty();
    final devices = await widget.deviceService.getDevices();
    if (!mounted) return;
    setState(() {
      _devices = devices;
      _isLoading = false;
    });
  }

  Future<void> _addDevice() async {
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => const DeviceFormDialog(),
    );
    if (result == null) return;
    await widget.deviceService.addDevice(result);
    if (!mounted) return;
    setState(() => _devices.add(result));
  }

  Future<void> _editDevice(DeviceModel device) async {
    final result = await showDialog<DeviceModel>(
      context: context,
      builder: (_) => DeviceFormDialog(device: device),
    );
    if (result == null) return;
    await widget.deviceService.updateDevice(result);
    if (!mounted) return;
    setState(() {
      final index = _devices.indexWhere((d) => d.id == result.id);
      if (index != -1) _devices[index] = result;
    });
  }

  Future<void> _deleteDevice(String id) async {
    await widget.deviceService.deleteDevice(id);
    if (!mounted) return;
    setState(() => _devices.removeWhere((d) => d.id == id));
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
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
      body: Column(
        children: [
          if (!_isOnline) const ConnectivityBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: MqttSensorCard(
              topic: MqttService.topic,
              value: _mqttValue,
              isConnected: widget.mqttService.isConnected,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _devices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.devices_other, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          'No devices yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: GridView.builder(
                      itemCount: _devices.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemBuilder: (context, index) {
                        final device = _devices[index];
                        return DeviceCard(
                          name: device.name,
                          icon: device.icon,
                          status: device.status,
                          onEdit: () => _editDevice(device),
                          onDelete: () => _deleteDevice(device.id),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDevice,
        child: const Icon(Icons.add),
      ),
    );
  }
}
