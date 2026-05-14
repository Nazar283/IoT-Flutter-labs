import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:torch_plugin/torch_plugin.dart';

/// Wraps [child] with an invisible shake detector.
///
/// Light shake  (net-g > 12 m/s²): torch on for 3 seconds.
/// Strong shake (net-g > 20 m/s²): torch on for 5 seconds.
class ShakeTorchListener extends StatefulWidget {
  const ShakeTorchListener({required this.child, super.key});

  final Widget child;

  @override
  State<ShakeTorchListener> createState() => _ShakeTorchListenerState();
}

class _ShakeTorchListenerState extends State<ShakeTorchListener> {
  static const double _lightThreshold = 12;
  static const double _heavyThreshold = 20;
  static const double _gravity = 9.8;

  StreamSubscription<AccelerometerEvent>? _sub;
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _sub = accelerometerEventStream().listen(_onAccelerometer);
  }

  void _onAccelerometer(AccelerometerEvent e) {
    if (_active) return;
    final net = sqrt(e.x * e.x + e.y * e.y + e.z * e.z) - _gravity;
    if (net > _heavyThreshold) {
      _fireTorch(seconds: 5);
    } else if (net > _lightThreshold) {
      _fireTorch(seconds: 3);
    }
  }

  Future<void> _fireTorch({required int seconds}) async {
    if (_active || !mounted) return;
    _active = true;
    await TorchPlugin.turnOn(context);
    await Future<void>.delayed(Duration(seconds: seconds));
    if (!mounted) {
      await TorchPlugin.turnOffSafe();
      _active = false;
      return;
    }
    await TorchPlugin.turnOff(context);
    await Future<void>.delayed(const Duration(seconds: 2));
    _active = false;
  }

  @override
  void dispose() {
    _sub?.cancel();
    TorchPlugin.turnOffSafe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
