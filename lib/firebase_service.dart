import 'package:cloud_firestore/cloud_firestore.dart';
import 'car_model.dart';

class FirebaseService {
  final CollectionReference _carsCollection =
      FirebaseFirestore.instance.collection('cars');

  // Upload a list of cars to Firestore
  Future<void> uploadCars(List<Car> cars) async {
    final batch = FirebaseFirestore.instance.batch();

    for (var car in cars) {
      final docRef = _carsCollection.doc(); // Auto-generate ID
      batch.set(docRef, car.toMap());
    }

    await batch.commit();
  }

  // Fetch all cars from Firestore
  Future<List<Car>> fetchAllCars() async {
    final querySnapshot = await _carsCollection.get();
    return querySnapshot.docs.map((doc) {
      return Car.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  // Fetch filtered cars directly from Firestore (e.g., specific model year)
  // This satisfies the requirement to filter data on Firebase directly
  Future<List<Car>> fetchFilteredCars(String targetModelYear) async {
    final querySnapshot = await _carsCollection
        .where('modelYear', isEqualTo: targetModelYear)
        .get();

    return querySnapshot.docs.map((doc) {
      return Car.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }
}
