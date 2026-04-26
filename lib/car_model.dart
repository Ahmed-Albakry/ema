class Car {
  final String id;
  final String name;
  final String number;
  final double price;
  final String modelYear;

  Car({
    required this.id,
    required this.name,
    required this.number,
    required this.price,
    required this.modelYear,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'number': number,
      'price': price,
      'modelYear': modelYear,
    };
  }

  factory Car.fromMap(Map<String, dynamic> map, String documentId) {
    return Car(
      id: documentId,
      name: map['name'] ?? '',
      number: map['number'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      modelYear: map['modelYear'] ?? '',
    );
  }
}
