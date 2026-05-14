import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:my_project/cubits/connectivity/connectivity_cubit.dart';
import 'package:my_project/cubits/device/device_cubit.dart';
import 'package:my_project/cubits/device/device_state.dart';
import 'package:my_project/cubits/mqtt/mqtt_cubit.dart';
import 'package:my_project/domain/services/mqtt_service.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/connectivity_banner.dart';
import 'package:my_project/widgets/device_grid.dart';
import 'package:my_project/widgets/mqtt_sensor_card.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({
    required this.columns,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final int columns;
  final void Function(DeviceModel) onEdit;
  final void Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state;
    final mqttValue = context.watch<MqttCubit>().state;
    final deviceState = context.watch<DeviceCubit>().state;

    final devices = deviceState is DeviceLoaded
        ? deviceState.filtered
        : <DeviceModel>[];
    final isLoading = deviceState is DeviceLoading;

    return Column(
      children: [
        if (!isOnline) const ConnectivityBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: MqttSensorCard(
            topic: MqttService.topic,
            value: mqttValue,
            isConnected: mqttValue != null,
          ),
        ),
        Expanded(
          child: DeviceGrid(
            devices: devices,
            isLoading: isLoading,
            columns: columns,
            onRefresh: () => context.read<DeviceCubit>().load(),
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }
}
