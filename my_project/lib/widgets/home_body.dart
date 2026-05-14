import 'dart:async';

import 'package:flutter/material.dart';

import 'package:my_project/domain/services/connectivity_service.dart';
import 'package:my_project/domain/services/mqtt_service.dart';
import 'package:my_project/models/device_model.dart';
import 'package:my_project/widgets/connectivity_banner.dart';
import 'package:my_project/widgets/device_grid.dart';
import 'package:my_project/widgets/mqtt_sensor_card.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({
    required this.connectivityService,
    required this.mqttService,
    required this.devicesFuture,
    required this.columns,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final ConnectivityService connectivityService;
  final MqttService mqttService;
  final Future<List<DeviceModel>> devicesFuture;
  final int columns;
  final Future<void> Function() onRefresh;
  final void Function(DeviceModel) onEdit;
  final void Function(String) onDelete;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  bool _isOnline = true;
  String? _mqttValue;
  StreamSubscription<bool>? _connectivitySub;
  StreamSubscription<String>? _mqttSub;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _initMqtt();
  }

  Future<void> _initConnectivity() async {
    final connected = await widget.connectivityService.isConnected();
    if (!mounted) return;
    setState(() => _isOnline = connected);
    _connectivitySub = widget.connectivityService.onConnectivityChanged.listen((
      online,
    ) {
      if (mounted) setState(() => _isOnline = online);
    });
  }

  Future<void> _initMqtt() async {
    await widget.mqttService.connect();
    _mqttSub = widget.mqttService.onData.listen((value) {
      if (mounted) setState(() => _mqttValue = value);
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _mqttSub?.cancel();
    widget.mqttService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!_isOnline) const ConnectivityBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: MqttSensorCard(
            topic: MqttService.topic,
            value: _mqttValue,
            isConnected: widget.mqttService.isConnected,
          ),
        ),
        Expanded(
          child: DeviceGrid(
            devicesFuture: widget.devicesFuture,
            columns: widget.columns,
            onRefresh: widget.onRefresh,
            onEdit: widget.onEdit,
            onDelete: widget.onDelete,
          ),
        ),
      ],
    );
  }
}
