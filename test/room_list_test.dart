import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  Widget buildRoomListPage() {
    return MaterialApp(
      home: RoomListPage(
        guestName: 'Alex Johnson',
        phone: '0123456789',
        checkInDate: DateTime(2027, 1, 15),
        guestCount: 2,
        roomType: RoomType.double,
        breakfastIncluded: true,
      ),
    );
  }

  testWidgets('Displays booking summary and all available room types',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(buildRoomListPage());
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Room'), findsOneWidget);
    expect(find.text('Booking Summary'), findsOneWidget);
    expect(find.text('Alex Johnson'), findsOneWidget);
    expect(find.text('0123456789'), findsOneWidget);
    expect(find.text('15/1/2027'), findsOneWidget);
    expect(find.text('Double Room'), findsNWidgets(2));
    expect(find.text('Included'), findsOneWidget);

    expect(find.text('Single Room'), findsOneWidget);
    expect(find.text('Family Room'), findsOneWidget);
  });

  testWidgets('Family Room is initially expanded and can be selected',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(buildRoomListPage());
    await tester.pumpAndSettle();

    expect(
      find.text('A large room with extra space for families and groups.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Select Room').last);
    await tester.pumpAndSettle();

    expect(find.text('Family Room selected'), findsOneWidget);
  });
}


