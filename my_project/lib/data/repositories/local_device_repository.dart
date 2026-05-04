import 'dart:convert';

import 'package:my_project/data/abstractions/i_device_repository.dart';
import 'package:my_project/models/device_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalDeviceRepository implements IDeviceRepository {
  static const String _key = 'devices';

  @override
  Future<List<DeviceModel>> getDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];
    final list = jsonDecode(data) as List<dynamic>;
    return list
        .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addDevice(DeviceModel device) async {
    final devices = await getDevices();
    devices.add(device);
    await _save(devices);
  }

  @override
  Future<void> updateDevice(DeviceModel device) async {
    final devices = await getDevices();
    final index = devices.indexWhere((d) => d.id == device.id);
    if (index != -1) {
      devices[index] = device;
      await _save(devices);
    }
  }

  @override
  Future<void> deleteDevice(String id) async {
    final devices = await getDevices();
    devices.removeWhere((d) => d.id == id);
    await _save(devices);
  }

  Future<void> _save(List<DeviceModel> devices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(devices.map((d) => d.toJson()).toList()),
    );
  }
}
