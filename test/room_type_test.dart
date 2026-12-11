import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_type.dart';

void main() {
  group('RoomTypeExtension tests', () {
    test('returns correct display names for all room types', () {
      expect(RoomType.single.displayName, 'Single Room');
      expect(RoomType.double.displayName, 'Double Room');
      expect(RoomType.family.displayName, 'Family Room');
    });
  });
}
