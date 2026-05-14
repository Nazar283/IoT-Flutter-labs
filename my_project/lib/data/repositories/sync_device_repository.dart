import 'package:my_project/data/abstractions/i_device_repository.dart';
import 'package:my_project/models/device_model.dart';

class SyncDeviceRepository implements IDeviceRepository {
  SyncDeviceRepository({required this.remote, required this.local});

  final IDeviceRepository remote;
  final IDeviceRepository local;

  @override
  Future<List<DeviceModel>> getDevices() async {
    try {
      final remoteDevices = await remote.getDevices();
      await _syncToLocal(remoteDevices);
      return remoteDevices;
    } catch (_) {
      return local.getDevices();
    }
  }

  @override
  Future<void> addDevice(DeviceModel device) async {
    try {
      await remote.addDevice(device);
    } catch (_) {}
    await local.addDevice(device);
  }

  @override
  Future<void> updateDevice(DeviceModel device) async {
    try {
      await remote.updateDevice(device);
    } catch (_) {}
    await local.updateDevice(device);
  }

  @override
  Future<void> deleteDevice(String id) async {
    try {
      await remote.deleteDevice(id);
    } catch (_) {}
    await local.deleteDevice(id);
  }

  Future<void> _syncToLocal(List<DeviceModel> devices) async {
    final localDevices = await local.getDevices();
    for (final device in localDevices) {
      await local.deleteDevice(device.id);
    }
    for (final device in devices) {
      await local.addDevice(device);
    }
  }
}
