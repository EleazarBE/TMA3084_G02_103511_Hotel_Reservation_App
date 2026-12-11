import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/firestore_service.dart';
import 'package:hotel_reservation_app/hotel.dart';

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late FirestoreService firestoreService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    firestoreService = FirestoreService(firestore: fakeFirestore);
  });

  group('FirestoreService tests', () {
    const hotel = Hotel(
      id: 'hotel-001',
      name: 'The Verdant Hotel',
      description: 'A hotel near UNIMAS.',
      latitude: 1.468375,
      longitude: 110.428875,
      imageUrl: '',
    );

    test('addHotel saves hotel data to Firestore', () async {
      await firestoreService.addHotel(hotel);

      final document = await fakeFirestore
          .collection('hotels')
          .doc('hotel-001')
          .get();

      expect(document.exists, isTrue);
      expect(document.data()?['name'], 'The Verdant Hotel');
    });

    test('getHotels returns hotel documents', () async {
      await firestoreService.addHotel(hotel);

      final hotels = await firestoreService.getHotels().first;

      expect(hotels.length, 1);
      expect(hotels.first.id, 'hotel-001');
      expect(hotels.first.name, 'The Verdant Hotel');
    });

    test('updateHotel updates existing hotel data', () async {
      await firestoreService.addHotel(hotel);

      const updatedHotel = Hotel(
        id: 'hotel-001',
        name: 'Updated Verdant Hotel',
        description: 'Updated hotel description.',
        latitude: 1.468375,
        longitude: 110.428875,
        imageUrl: '',
      );

      await firestoreService.updateHotel(updatedHotel);

      final document = await fakeFirestore
          .collection('hotels')
          .doc('hotel-001')
          .get();

      expect(document.data()?['name'], 'Updated Verdant Hotel');
      expect(document.data()?['description'], 'Updated hotel description.');
    });

    test('deleteHotel removes hotel document', () async {
      await firestoreService.addHotel(hotel);

      await firestoreService.deleteHotel('hotel-001');

      final document = await fakeFirestore
          .collection('hotels')
          .doc('hotel-001')
          .get();

      expect(document.exists, isFalse);
    });
  });
}
