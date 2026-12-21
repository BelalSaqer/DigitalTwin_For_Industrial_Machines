import 'package:DigitalTwin/models/engine_telemetry_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the publisher message described in the README', () {
    final p = EngineTelemetryPayload.fromJson({
      'machineId': 'cnc-01',
      'engine_id': 34,
      'current_cycle': 75,
      'predicted_rul': 87.5,
      'healthScore': 70.0,
      'status': 'running',
      'temperature': 642.66,
      'timestamp': '2026-05-15T10:00:00Z',
      'current_sensor_readings': {'s_2': 642.66, 's_9': 9033.22},
      'ai_root_causes': {'s_3': 32.4, 's_14': 28.1},
    });

    expect(p.machineId, 'cnc-01');
    expect(p.engineId, 34);
    expect(p.currentCycle, 75);
    expect(p.predictedRul, 87.5);
    expect(p.healthScore, 70);
    expect(p.statusHint, 'running');
    expect(p.temperature, 642.66);
    expect(p.timestamp, DateTime.utc(2026, 5, 15, 10));
    expect(p.currentSensorReadings['s_9'], 9033.22);
    expect(p.aiRootCauses['s_3'], 32.4);
  });

  test('accepts aliases and numbers sent as text', () {
    final p = EngineTelemetryPayload.fromJson({
      'machine_id': 'cnc-01',
      'engineId': '3',
      'rul': '12.5',
      'health_score': 10,
    });

    expect(p.machineId, 'cnc-01');
    expect(p.engineId, 3);
    expect(p.predictedRul, 12.5);
    expect(p.healthScore, 10);
  });

  test('an empty or broken message falls back to safe values', () {
    final p = EngineTelemetryPayload.fromJson({
      'predicted_rul': 'n/a',
      'current_sensor_readings': 'none',
    });

    expect(p.machineId, isNull);
    expect(p.engineId, 0);
    expect(p.predictedRul, 0);
    expect(p.temperature, isNull);
    expect(p.currentSensorReadings, isEmpty);
  });
}
