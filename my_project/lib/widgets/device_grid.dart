import 'package:flutter/material.dart';

import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/device_card.dart';

class DeviceGrid extends StatelessWidget {
  const DeviceGrid({
    required this.devices,
    required this.isLoading,
    required this.columns,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<DeviceModel> devices;
  final bool isLoading;
  final int columns;
  final Future<void> Function() onRefresh;
  final void Function(DeviceModel) onEdit;
  final void Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (devices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.devices_other, size: 64),
            const SizedBox(height: 16),
            Text(
              'No devices found',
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
  }
}
