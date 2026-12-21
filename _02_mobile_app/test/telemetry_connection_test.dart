import 'dart:async';

import 'package:DigitalTwin/app/routes.dart';
import 'package:DigitalTwin/app/state.dart';
import 'package:DigitalTwin/models/engine_telemetry_payload.dart';
import 'package:DigitalTwin/models/machine.dart';
import 'package:DigitalTwin/services/mqtt_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

/// A broker connection that never touches the network.
class FakeMqtt extends MqttService {
  final _messages = StreamController<EngineTelemetryPayload>.broadcast();
  Completer<void>? gate;
  bool connected = false;
  int connects = 0;

  @override
  Stream<EngineTelemetryPayload> get telemetryStream => _messages.stream;
  @override
  bool get isConnected => connected;
  @override
  Future<void> connect() async {
    connects++;
    await gate?.future;
    connected = true;
  }

  @override
  Future<void> disconnect() async => connected = false;
  @override
  Future<void> dispose() async => connected = false;

  void send(String machineId) => _messages.add(EngineTelemetryPayload.fromJson(
      {'machineId': machineId, 'status': 'running', 'predicted_rul': 100}));
}

void main() {
  late FakeMqtt mqtt;
  late AppState app;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    mqtt = FakeMqtt();
    app = AppState(mqtt: mqtt);
    await waitForStartup(app);
  });
  tearDown(() => app.dispose());

  testWidgets('data keeps arriving after leaving the Dashboard tab',
      (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(
      value: app,
      child: const MaterialApp(home: AppShell()),
    ));
    await tester.pump();
    expect(mqtt.connects, 1);
    expect(find.text('Awaiting telemetry'), findsOneWidget);

    app.setTab(AppTab.machines);
    await tester.pump();
    expect(mqtt.connected, isTrue);

    mqtt.send('cnc-01');
    await tester.pump();
    expect(app.resolvedStatusFor('cnc-01'), MachineStatus.running);

    app.setTab(AppTab.dashboard);
    await tester.pump();
    expect(mqtt.connects, 1, reason: 'the open connection is reused');

    // A dropped connection is retried when the dashboard opens again.
    mqtt.connected = false;
    app.setTab(AppTab.alerts);
    await tester.pump();
    app.setTab(AppTab.dashboard);
    await tester.pump();
    expect(mqtt.connects, 2);
  });

  test('signing out closes the connection', () async {
    await app.connectTelemetry();
    expect(mqtt.connected, isTrue);

    app.logout();
    mqtt.send('cnc-01');
    await pumpEventQueue();

    expect(mqtt.connected, isFalse);
    expect(app.lastSeenFor('cnc-01'), isNull);
  });

  test('signing out while connecting does not leave a connection open',
      () async {
    mqtt.gate = Completer<void>();
    final connecting = app.connectTelemetry();
    app.logout();
    mqtt.gate!.complete();
    await connecting;

    expect(mqtt.connected, isFalse);
  });

  test('signing out and back in while connecting ends up connected', () async {
    mqtt.gate = Completer<void>();
    app.connectTelemetry();
    app.logout();
    final again = app.connectTelemetry();
    mqtt.gate!.complete();
    await again;

    expect(mqtt.connected, isTrue);
    expect(app.telemetryConnection, 'Awaiting telemetry');
    mqtt.send('cnc-01');
    await pumpEventQueue();
    expect(app.lastSeenFor('cnc-01'), isNotNull);
  });
}
