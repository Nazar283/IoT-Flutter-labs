import 'package:flutter/material.dart';

import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/domain/services/auth_service.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/device_card.dart';
import 'package:my_project/widgets/device_form_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.authService,
    required this.deviceService,
    super.key,
  });

  final AuthService authService;
  final DeviceService deviceService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<DeviceModel> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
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
        ],
      ),
      body: _isLoading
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
      floatingActionButton: FloatingActionButton(
        onPressed: _addDevice,
        child: const Icon(Icons.add),
      ),
    );
  }
}
