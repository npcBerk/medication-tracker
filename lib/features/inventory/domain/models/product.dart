import 'dart:convert';

class Product {
  final String id;
  final String name;
  final int quantity;
  final int initialQuantity;
  final int dailyDecrease;
  final List<String> stockControlTimes; // format: HH:mm
  final DateTime dateAdded;

  const Product({
    required this.id,
    required this.name,
    required this.quantity,
    required this.initialQuantity,
    required this.dailyDecrease,
    required this.stockControlTimes,
    required this.dateAdded,
  });

  Product copyWith({
    String? id,
    String? name,
    int? quantity,
    int? initialQuantity,
    int? dailyDecrease,
    List<String>? stockControlTimes,
    DateTime? dateAdded,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      initialQuantity: initialQuantity ?? this.initialQuantity,
      dailyDecrease: dailyDecrease ?? this.dailyDecrease,
      stockControlTimes: stockControlTimes ?? this.stockControlTimes,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'quantity': quantity,
      'initialQuantity': initialQuantity,
      'dailyDecrease': dailyDecrease,
      'stockControlTimes': stockControlTimes,
      'dateAdded': dateAdded.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    // Migration: stockControlTime (single string) -> stockControlTimes (list)
    List<String> times = [];
    if (map['stockControlTimes'] is List) {
      times = List<String>.from(map['stockControlTimes'].whereType<String>());
    } else if (map['stockControlTime'] is String &&
        (map['stockControlTime'] as String).isNotEmpty) {
      times = <String>[map['stockControlTime'] as String];
    }

    return Product(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      quantity: (map['quantity'] ?? 0) as int,
      initialQuantity:
          (map['initialQuantity'] ?? (map['quantity'] ?? 0)) as int,
      dailyDecrease: (map['dailyDecrease'] ?? 1) as int,
      stockControlTimes: times,
      dateAdded:
          DateTime.tryParse((map['dateAdded'] ?? '') as String) ??
          DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory Product.fromJson(String source) =>
      Product.fromMap(json.decode(source) as Map<String, dynamic>);
}
