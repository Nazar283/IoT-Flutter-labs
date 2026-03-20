import 'package:flutter/material.dart';

class DeviceCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final String status;

  const DeviceCard({
    super.key,
    required this.name,
    required this.icon,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),

            const SizedBox(height: 12),

            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 6),

            Text(status, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
