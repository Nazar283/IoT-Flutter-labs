import 'package:flutter/material.dart';

import 'package:my_project/core/network/api_client.dart';
import 'package:my_project/data/abstractions/i_device_repository.dart';
import 'package:my_project/models/device_model.dart';

class RemoteDeviceRepository implements IDeviceRepository {
  RemoteDeviceRepository(this._apiClient, {this.tokenProvider});

  final ApiClient _apiClient;
  final Future<String?> Function()? tokenProvider;

  @override
  Future<List<DeviceModel>> getDevices() async {
    final data = await _apiClient.getJson('/todos?limit=12');
    final todos = (data['todos'] as List<dynamic>? ?? []);
    return todos.map((item) {
      final todo = item as Map<String, dynamic>;
      final done = todo['completed'] as bool? ?? false;
      return DeviceModel(
        id: '${todo['id']}',
        name: todo['todo'] as String? ?? 'Task Device',
        status: done ? 'Completed' : 'Pending',
        iconCodePoint: done
            ? Icons.check_circle.codePoint
            : Icons.sensors.codePoint,
      );
    }).toList();
  }

  @override
  Future<void> addDevice(DeviceModel device) async {
    await _apiClient.postJson('/todos/add', {
      'todo': device.name,
      'completed': device.status.toLowerCase().contains('complete'),
      'userId': 1,
    }, token: await _token());
  }

  @override
  Future<void> updateDevice(DeviceModel device) async {
    await _apiClient.putJson('/todos/${device.id}', {
      'todo': device.name,
      'completed': device.status.toLowerCase().contains('complete'),
    }, token: await _token());
  }

  @override
  Future<void> deleteDevice(String id) async {
    await _apiClient.delete('/todos/$id', token: await _token());
  }

  Future<String?> _token() async =>
      tokenProvider == null ? null : tokenProvider!();
}
