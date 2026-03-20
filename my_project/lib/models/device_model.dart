import 'package:flutter/material.dart';

class DeviceModel {
  final String name;
  final String status;
  final IconData icon;

  const DeviceModel({
    required this.name,
    required this.status,
    required this.icon,
  });
}
