import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/services/connectivity_service.dart';

class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._service) : super(true) {
    _init();
  }

  final ConnectivityService _service;
  StreamSubscription<bool>? _sub;

  Future<void> _init() async {
    final connected = await _service.isConnected();
    if (!isClosed) {
      emit(connected);
    }
    _sub = _service.onConnectivityChanged.listen((online) {
      if (!isClosed) {
        emit(online);
      }
    });
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
