import 'package:DigitalTwin/app/state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Waits, in real time, for the app state to finish starting without Firebase.
Future<void> waitForStartup(AppState app) async {
  for (var i = 0; app.isBootstrapping && i < 100; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  expect(app.isBootstrapping, isFalse);
}
