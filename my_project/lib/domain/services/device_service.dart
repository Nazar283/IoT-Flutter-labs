import 'package:flutter/material.dart';

import 'package:my_project/data/abstractions/i_device_repository.dart';
import 'package:my_project/models/device_model.dart';

class DeviceService {
  DeviceService(this._repository);

  final IDeviceRepository _repository;

  Future<List<DeviceModel>> getDevices() => _repository.getDevices();

  Future<void> addDevice(DeviceModel device) => _repository.addDevice(device);

  Future<void> updateDevice(DeviceModel device) =>
      _repository.updateDevice(device);

  Future<void> deleteDevice(String id) => _repository.deleteDevice(id);

  Future<void> seedDefaultDevicesIfEmpty() async {
    final devices = await _repository.getDevices();
    if (devices.isNotEmpty) return;
    final defaults = [
      DeviceModel(
        id: '1',
        name: 'Smart Lock',
        status: 'Encrypted channel active',
        iconCodePoint: Icons.lock.codePoint,
      ),
      DeviceModel(
        id: '2',
        name: 'Security Camera',
        status: 'Secure stream',
        iconCodePoint: Icons.videocam.codePoint,
      ),
      DeviceModel(
        id: '3',
        name: 'Thermostat',
        status: 'Encrypted control',
        iconCodePoint: Icons.thermostat.codePoint,
      ),
      DeviceModel(
        id: '4',
        name: 'Sensor Hub',
        status: 'Online',
        iconCodePoint: Icons.sensors.codePoint,
      ),
    ];
    for (final device in defaults) {
      await _repository.addDevice(device);
    }
  }
}
