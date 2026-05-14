import 'package:flutter/material.dart';

import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/device_card.dart';

class DeviceGrid extends StatelessWidget {
  const DeviceGrid({
    required this.devicesFuture,
    required this.columns,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Future<List<DeviceModel>> devicesFuture;
  final int columns;
  final Future<void> Function() onRefresh;
  final void Function(DeviceModel) onEdit;
  final void Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<DeviceModel>>(
      future: devicesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load devices',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }
        final devices = snapshot.data ?? [];
        if (devices.isEmpty) {
          return Center(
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
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              itemCount: devices.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemBuilder: (context, index) {
                final device = devices[index];
                return DeviceCard(
                  name: device.name,
                  icon: device.icon,
                  status: device.status,
                  onEdit: () => onEdit(device),
                  onDelete: () => onDelete(device.id),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
