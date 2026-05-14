import 'package:flutter/material.dart';

class DeviceModel {
  const DeviceModel({
    required this.id,
    required this.name,
    required this.status,
    required this.iconCodePoint,
  });

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
    id: json['id'] as String,
    name: json['name'] as String,
    status: json['status'] as String,
    iconCodePoint: json['iconCodePoint'] as int,
  );

  final String id;
  final String name;
  final String status;
  final int iconCodePoint;

  static const List<IconData> _supportedIcons = [
    Icons.lock,
    Icons.videocam,
    Icons.thermostat,
    Icons.sensors,
    Icons.lightbulb,
    Icons.router,
    Icons.smart_display,
    Icons.garage,
    Icons.water_drop,
    Icons.bolt,
  ];

  static final Map<int, IconData> _iconsByCodePoint = {
    for (final icon in _supportedIcons) icon.codePoint: icon,
  };

  IconData get icon => _iconsByCodePoint[iconCodePoint] ?? Icons.sensors;

  DeviceModel copyWith({String? name, String? status, int? iconCodePoint}) =>
      DeviceModel(
        id: id,
        name: name ?? this.name,
        status: status ?? this.status,
        iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'status': status,
    'iconCodePoint': iconCodePoint,
  };
}
