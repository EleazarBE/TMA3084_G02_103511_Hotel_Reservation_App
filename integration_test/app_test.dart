import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hotel_reservation_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches and authentication screen works', (tester) async {
    app.main();

    await tester.pumpAndSettle(const Duration(seconds: 10));

    // Sign out if a previous Firebase session is still active.
    final logoutButton = find.byTooltip('Logout');

    if (logoutButton.evaluate().isNotEmpty) {
      await tester.tap(logoutButton);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    }

    // Verify the login screen.
    expect(find.text('THE VERDANT HOTEL'), findsOneWidget);
    expect(find.text('Welcome back. Sign in to continue.'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);

    // Open registration screen.
    await tester.tap(find.text("Don't have an account? Register"));
    await tester.pumpAndSettle();

    expect(find.text('Create an account to start your stay.'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
