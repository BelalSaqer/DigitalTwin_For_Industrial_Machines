import 'package:DigitalTwin/app/state.dart';
import 'package:DigitalTwin/models/engine_telemetry_payload.dart';
import 'package:DigitalTwin/models/machine.dart';
import 'package:DigitalTwin/screens/machines_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  late AppState app;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    app = AppState();
    await waitForStartup(app);
  });
  tearDown(() => app.dispose());

  void send(String machineId, String status) => app.ingestTelemetry(
        EngineTelemetryPayload.fromJson(
            {'machineId': machineId, 'status': status, 'predicted_rul': 100}),
      );

  test('no machine runs or faults until telemetry arrives', () {
    expect(app.runningCount, 0);
    expect(app.faultCount, 0);

    send('cnc-01', 'running');
    expect(app.resolvedStatusFor('cnc-01'), MachineStatus.running);
    expect(app.runningCount, 1);

    send('cnc-01', 'fault');
    expect(app.resolvedStatusFor('cnc-01'), MachineStatus.fault);
    expect(app.faultCount, 1);
  });

  testWidgets('the No data filter lists only machines without data',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    send('cnc-01', 'running');

    await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(
      value: app,
      child: const MaterialApp(home: MachineListScreen()),
    ));
    final silent = app.machines
        .where((m) => app.resolvedStatusFor(m.id) == MachineStatus.offline);
    expect(silent, isNotEmpty);
    final running = app.machines.firstWhere((m) => m.id == 'cnc-01');
    expect(find.text(running.name), findsWidgets);

    await tester.tap(find.text('No data').first);
    await tester.pump();

    expect(find.text(running.name), findsNothing);
    expect(find.text(silent.first.name), findsWidgets);
  });
}
