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

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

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
