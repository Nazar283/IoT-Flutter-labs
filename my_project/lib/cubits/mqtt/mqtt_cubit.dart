import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/services/mqtt_service.dart';

class MqttCubit extends Cubit<String?> {
  MqttCubit(this._service) : super(null) {
    _init();
  }

  final MqttService _service;
  StreamSubscription<String>? _sub;

  Future<void> _init() async {
    await _service.connect();
    _sub = _service.onData.listen((value) {
      if (!isClosed) {
        emit(value);
      }
    });
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    _service.disconnect();
    return super.close();
  }
}
