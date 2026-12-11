import 'package:cloud_firestore/cloud_firestore.dart';

import 'hotel.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _hotelsCollection {
    return _firestore.collection('hotels');
  }

  Future<void> addHotel(Hotel hotel) async {
    await _hotelsCollection.doc(hotel.id).set(hotel.toFirestore());
  }

  Stream<List<Hotel>> getHotels() {
    return _hotelsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return Hotel.fromFirestore(document.id, document.data());
      }).toList();
    });
  }

  Future<void> updateHotel(Hotel hotel) async {
    await _hotelsCollection.doc(hotel.id).update(hotel.toFirestore());
  }

  Future<void> deleteHotel(String hotelId) async {
    await _hotelsCollection.doc(hotelId).delete();
  }
}
