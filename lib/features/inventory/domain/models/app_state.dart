import 'dart:convert';

import 'package:medication_tracker/features/inventory/domain/models/notification_settings.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';

class AppState {
  final List<Product> products;
  final String notes;
  final int reminderDays; // 3|5|7
  final bool isDarkMode;
  final String language; // 'en'|'tr'
  final NotificationSettings notifications;

  const AppState({
    required this.products,
    required this.notes,
    required this.reminderDays,
    required this.isDarkMode,
    required this.language,
    required this.notifications,
  });

  factory AppState.initial() {
    return AppState(
      products: const <Product>[],
      notes: '',
      reminderDays: 3,
      isDarkMode: false,
      language: 'en',
      notifications: const NotificationSettings(
        permissionGranted: false,
        mode: 'sound',
        lowStockEnabled: true,
        stockControlTimeEnabled: true,
      ),
    );
  }

  AppState copyWith({
    List<Product>? products,
    String? notes,
    int? reminderDays,
    bool? isDarkMode,
    String? language,
    NotificationSettings? notifications,
  }) {
    return AppState(
      products: products ?? this.products,
      notes: notes ?? this.notes,
      reminderDays: reminderDays ?? this.reminderDays,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'products': products.map((x) => x.toMap()).toList(),
      'notes': notes,
      'reminderDays': reminderDays,
      'isDarkMode': isDarkMode,
      'language': language,
      'notifications': notifications.toMap(),
    };
  }

  factory AppState.fromMap(Map<String, dynamic> map) {
    final List<Product> migratedProducts =
        (map['products'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic p) => Product.fromMap(p as Map<String, dynamic>))
            .toList();

    return AppState(
      products: migratedProducts,
      notes: (map['notes'] ?? '').toString(),
      reminderDays: (map['reminderDays'] ?? 3) as int,
      isDarkMode: (map['isDarkMode'] ?? false) as bool,
      language: (map['language'] ?? 'en').toString(),
      notifications: NotificationSettings.fromMap(
        (map['notifications'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory AppState.fromJson(String source) =>
      AppState.fromMap(json.decode(source) as Map<String, dynamic>);
}
