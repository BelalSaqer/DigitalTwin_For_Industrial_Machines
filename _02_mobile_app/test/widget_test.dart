import 'package:DigitalTwin/app/app.dart';
import 'package:DigitalTwin/app/state.dart';
import 'package:DigitalTwin/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('without Firebase the app shows login and refuses to sign in',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final app = AppState();
    addTearDown(app.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: app,
        child: const DigitalTwinApp(),
      ),
    );
    // Firebase has no platform here; its failure arrives in real time.
    await tester.runAsync(() async {
      for (var i = 0; app.isBootstrapping && i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(app.isBootstrapping, isFalse);
    expect(app.firebaseEnabled, isFalse);
    expect(find.text('Smart Factory Control'), findsOneWidget);
    expect(find.text('Enter Factory'), findsOneWidget);

    // No password can be checked, so even a listed admin stays signed out.
    await tester.enterText(find.byType(TextField).first, kAdminEmails.first);
    await tester.ensureVisible(find.text('Enter Factory'));
    await tester.tap(find.text('Enter Factory'));
    await tester.pump();

    expect(app.isLoggedIn, isFalse);
    expect(find.textContaining("Sign-in isn't available"), findsOneWidget);
    expect(find.text('Smart Factory Control'), findsOneWidget);
  });
}
