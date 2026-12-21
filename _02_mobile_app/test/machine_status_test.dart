import 'package:DigitalTwin/models/machine.dart';
import 'package:DigitalTwin/services/machine_status_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 1, 1, 12);

  MachineStatus resolve({Duration? age, bool hasReport = false}) =>
      MachineStatusResolver.resolve(
        lastSeen: age == null ? null : now.subtract(age),
        hasReport: hasReport,
        now: now,
      );

  test('data from the last 30 seconds means running', () {
    expect(resolve(age: Duration.zero), MachineStatus.running);
    expect(resolve(age: kLiveTelemetryWindow), MachineStatus.running);
    expect(resolve(age: Duration.zero, hasReport: true), MachineStatus.running);
  });

  test('old or missing data with a report means maintenance', () {
    expect(resolve(hasReport: true), MachineStatus.maintenance);
    expect(resolve(age: const Duration(seconds: 31), hasReport: true),
        MachineStatus.maintenance);
  });
}
