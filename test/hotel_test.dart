import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/hotel.dart';

void main() {
  group('Hotel model tests', () {
    test('fromFirestore converts Firestore data correctly', () {
      final hotel = Hotel.fromFirestore('hotel-001', {
        'name': 'The Verdant Hotel',
        'description': 'A comfortable hotel near UNIMAS.',
        'latitude_longitude': const GeoPoint(1.468375, 110.428875),
        'imageUrl': 'https://example.com/hotel.jpg',
      });

      expect(hotel.id, 'hotel-001');
      expect(hotel.name, 'The Verdant Hotel');
      expect(hotel.description, 'A comfortable hotel near UNIMAS.');
      expect(hotel.latitude, 1.468375);
      expect(hotel.longitude, 110.428875);
      expect(hotel.imageUrl, 'https://example.com/hotel.jpg');
    });

    test('toFirestore converts Hotel into Firestore data', () {
      const hotel = Hotel(
        id: 'hotel-002',
        name: 'Roxy Hotel Aiman',
        description: 'Hotel accommodation in Kota Samarahan.',
        latitude: 1.454670,
        longitude: 110.442790,
        imageUrl: '',
      );

      final data = hotel.toFirestore();

      expect(data['name'], 'Roxy Hotel Aiman');
      expect(data['description'], 'Hotel accommodation in Kota Samarahan.');
      expect(data['latitude_longitude'], const GeoPoint(1.454670, 110.442790));
      expect(data['imageUrl'], '');
    });
  });
}
