import 'package:flutter/material.dart';

import 'package:my_project/models/device_model.dart';

class DeviceFormDialog extends StatefulWidget {
  const DeviceFormDialog({super.key, this.device});

  final DeviceModel? device;

  @override
  State<DeviceFormDialog> createState() => _DeviceFormDialogState();
}

class _DeviceFormDialogState extends State<DeviceFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _statusController;
  late int _selectedIconCodePoint;

  static const List<(String, IconData)> _icons = [
    ('Lock', Icons.lock),
    ('Camera', Icons.videocam),
    ('Thermostat', Icons.thermostat),
    ('Sensors', Icons.sensors),
    ('Light', Icons.lightbulb),
    ('Router', Icons.router),
    ('Display', Icons.smart_display),
    ('Garage', Icons.garage),
    ('Water', Icons.water_drop),
    ('Power', Icons.bolt),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.device?.name ?? '');
    _statusController = TextEditingController(
      text: widget.device?.status ?? '',
    );
    _selectedIconCodePoint =
        widget.device?.iconCodePoint ?? Icons.sensors.codePoint;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final status = _statusController.text.trim();
    final result = DeviceModel(
      id: widget.device?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      status: status.isEmpty ? 'Online' : status,
      iconCodePoint: _selectedIconCodePoint,
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.device == null;
    final primary = Theme.of(context).colorScheme.primary;
    return AlertDialog(
      title: Text(isNew ? 'Add Device' : 'Edit Device'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Device name'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _statusController,
              decoration: const InputDecoration(hintText: 'Status'),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select icon:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _icons.map((entry) {
                final isSelected = _selectedIconCodePoint == entry.$2.codePoint;
                return InkWell(
                  onTap: () => setState(
                    () => _selectedIconCodePoint = entry.$2.codePoint,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? primary.withValues(alpha: 0.2) : null,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? primary : Colors.transparent,
                      ),
                    ),
                    child: Icon(entry.$2),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: Text(isNew ? 'Add' : 'Save')),
      ],
    );
  }
}
