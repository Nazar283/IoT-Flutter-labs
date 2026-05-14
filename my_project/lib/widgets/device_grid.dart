import 'package:flutter/material.dart';

import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/device_card.dart';

class DeviceGrid extends StatelessWidget {
  const DeviceGrid({
    required this.devices,
    required this.isLoading,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final List<DeviceModel> devices;
  final bool isLoading;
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
            Icon(
              Icons.devices_other,
              size: 64,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No devices found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: devices.length,
        itemBuilder: (context, index) {
          final device = devices[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DeviceCard(
              name: device.name,
              icon: device.icon,
              status: device.status,
              onEdit: () => onEdit(device),
              onDelete: () => onDelete(device.id),
            ),
          );
        },
      ),
    );
  }
}
