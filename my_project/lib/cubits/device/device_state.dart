import 'package:my_project/models/device_model.dart';

sealed class DeviceState {}

final class DeviceInitial extends DeviceState {}

final class DeviceLoading extends DeviceState {}

final class DeviceLoaded extends DeviceState {
  DeviceLoaded(this.devices, {this.filter = '', this.isSearching = false});

  final List<DeviceModel> devices;
  final String filter;
  final bool isSearching;

  List<DeviceModel> get filtered => filter.isEmpty
      ? devices
      : devices
            .where(
              (d) =>
                  d.name.toLowerCase().contains(filter.toLowerCase()) ||
                  d.status.toLowerCase().contains(filter.toLowerCase()),
            )
            .toList();
}

final class DeviceError extends DeviceState {
  DeviceError(this.message);
  final String message;
}
