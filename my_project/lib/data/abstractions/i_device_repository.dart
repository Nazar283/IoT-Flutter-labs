import 'package:my_project/models/device_model.dart';

abstract class IDeviceRepository {
  Future<List<DeviceModel>> getDevices();
  Future<void> addDevice(DeviceModel device);
  Future<void> updateDevice(DeviceModel device);
  Future<void> deleteDevice(String id);
}
