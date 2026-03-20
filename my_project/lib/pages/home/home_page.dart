import 'package:flutter/material.dart';
import 'package:my_project/core/routing/app_routes.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/device_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const List<DeviceModel> _devices = [
    DeviceModel(
      name: 'Smart Lock',
      icon: Icons.lock,
      status: 'Encrypted channel active',
    ),
    DeviceModel(
      name: 'Security Camera',
      icon: Icons.videocam,
      status: 'Secure stream',
    ),
    DeviceModel(
      name: 'Thermostat',
      icon: Icons.thermostat,
      status: 'Encrypted control',
    ),
    DeviceModel(name: 'Sensor Hub', icon: Icons.sensors, status: 'Online'),
  ];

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
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: _devices.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.2,
          ),
          itemBuilder: (context, index) {
            final device = _devices[index];

            return DeviceCard(
              name: device.name,
              icon: device.icon,
              status: device.status,
            );
          },
        ),
      ),
    );
  }
}
