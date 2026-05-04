import 'dart:async';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static const String _broker = 'broker.hivemq.com';
  static const int _port = 1883;
  static const String topic = 'sensor/temperature';

  MqttServerClient? _client;
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get onData => _controller.stream;

  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  Future<void> connect() async {
    final clientId = 'cipherlink_${DateTime.now().millisecondsSinceEpoch}';
    _client = MqttServerClient(_broker, clientId)
      ..port = _port
      ..keepAlivePeriod = 20
      ..logging(on: false)
      ..onDisconnected = _onDisconnected;

    final connMsg = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);
    _client!.connectionMessage = connMsg;

    try {
      await _client!.connect();
    } catch (_) {
      _client?.disconnect();
      return;
    }

    if (!isConnected) return;

    _client!.subscribe(topic, MqttQos.atMostOnce);
    _client!.updates?.listen(_onMessage);
  }

  void _onMessage(List<MqttReceivedMessage<MqttMessage>> messages) {
    final msg = messages.first.payload as MqttPublishMessage;
    final payload = MqttPublishPayload.bytesToStringAsString(
      msg.payload.message,
    );
    if (!_controller.isClosed) {
      _controller.add(payload);
    }
  }

  void _onDisconnected() {}

  void disconnect() {
    _client?.disconnect();
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
