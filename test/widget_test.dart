import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('Hotel booking form loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.text('Guest Information'), findsOneWidget);
    expect(find.text('Guest Name'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Check-in Date'), findsOneWidget);
    expect(find.text('Reserve'), findsOneWidget);
  });
}
