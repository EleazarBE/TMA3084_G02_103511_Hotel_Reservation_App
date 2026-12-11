import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/app_theme.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

void main() {
  Future<void> openBookingForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BookingFormPage(
          currentUserIdProvider: () => 'test-user-123',
          reservationWriter: (data) async {},
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> enterValidDetails(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Name'),
      'Alex Johnson',
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '0123456789',
    );

    await tester.tap(find.widgetWithText(TextFormField, 'Check-in Date'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('I agree to the hotel policies'));
    await tester.tap(find.text('I agree to the hotel policies'));
    await tester.pumpAndSettle();
  }

  group('REQ-12: Booking form validation', () {
    testWidgets('AC1: Empty submission displays all validation errors', (
      tester,
    ) async {
      await openBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Phone number is required'), findsOneWidget);
      expect(find.text('Please select a check-in date'), findsOneWidget);
      expect(find.text('Please accept the hotel policy'), findsOneWidget);
    });

    testWidgets('AC2: Invalid phone number displays validation error', (
      tester,
    ) async {
      await openBookingForm(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Guest Name'),
        'Alex Johnson',
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone Number'),
        '123456789',
      );

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
    });

    testWidgets('AC3: Short name displays validation error', (tester) async {
      await openBookingForm(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Guest Name'),
        'Al',
      );

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);
    });

    testWidgets('AC4: Valid details navigate to Choose Your Room', (
      tester,
    ) async {
      await openBookingForm(tester);

      await enterValidDetails(tester);

      await tester.ensureVisible(find.text('Reserve'));
      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Choose Your Room'), findsOneWidget);
      expect(find.text('Alex Johnson'), findsOneWidget);
    });

    testWidgets('AC5: Name error disappears after valid name is entered', (
      tester,
    ) async {
      await openBookingForm(tester);

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Guest Name'),
        'Alex Johnson',
      );
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsNothing);
    });
  });
}
