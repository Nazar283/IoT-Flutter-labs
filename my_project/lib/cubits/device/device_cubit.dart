import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/cubits/device/device_state.dart';
import 'package:my_project/domain/services/device_service.dart';
import 'package:my_project/models/device_model.dart';

class DeviceCubit extends Cubit<DeviceState> {
  DeviceCubit(this._service) : super(DeviceInitial());

  final DeviceService _service;

  String get _currentFilter =>
      state is DeviceLoaded ? (state as DeviceLoaded).filter : '';

  bool get _isSearching =>
      state is DeviceLoaded && (state as DeviceLoaded).isSearching;

  Future<void> load() async {
    emit(DeviceLoading());
    try {
      var devices = await _service.getDevices();
      if (devices.isEmpty) {
        await _service.seedDefaultDevicesIfEmpty();
        devices = await _service.getDevices();
      }
      emit(DeviceLoaded(devices, filter: _currentFilter));
    } catch (e) {
      emit(DeviceError(e.toString()));
    }
  }

  Future<void> add(DeviceModel device) async {
    await _service.addDevice(device);
    await load();
  }

  Future<void> update(DeviceModel device) async {
    await _service.updateDevice(device);
    await load();
  }

  Future<void> delete(String id) async {
    await _service.deleteDevice(id);
    await load();
  }

  void search(String query) {
    if (state is DeviceLoaded) {
      final s = state as DeviceLoaded;
      emit(DeviceLoaded(s.devices, filter: query, isSearching: s.isSearching));
    }
  }

  void toggleSearch() {
    if (state is DeviceLoaded) {
      final s = state as DeviceLoaded;
      emit(
        DeviceLoaded(
          s.devices,
          filter: _isSearching ? '' : s.filter,
          isSearching: !_isSearching,
        ),
      );
    }
  }
}
