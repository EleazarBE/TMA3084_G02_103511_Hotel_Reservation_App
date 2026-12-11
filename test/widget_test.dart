import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/app_theme.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

void main() {
  testWidgets('Hotel booking form loads successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const BookingFormPage()),
    );

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Guest Information'), findsOneWidget);
    expect(find.text('Guest Name'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Check-in Date'), findsOneWidget);
    expect(find.text('Reserve'), findsOneWidget);
  });
}
