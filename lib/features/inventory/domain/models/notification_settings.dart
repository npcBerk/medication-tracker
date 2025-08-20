import 'dart:convert';

class NotificationSettings {
  final bool permissionGranted;
  final String mode; // 'sound' | 'silent' | 'off'
  final bool lowStockEnabled;
  final bool stockControlTimeEnabled;

  const NotificationSettings({
    required this.permissionGranted,
    required this.mode,
    required this.lowStockEnabled,
    required this.stockControlTimeEnabled,
  });

  NotificationSettings copyWith({
    bool? permissionGranted,
    String? mode,
    bool? lowStockEnabled,
    bool? stockControlTimeEnabled,
  }) {
    return NotificationSettings(
      permissionGranted: permissionGranted ?? this.permissionGranted,
      mode: mode ?? this.mode,
      lowStockEnabled: lowStockEnabled ?? this.lowStockEnabled,
      stockControlTimeEnabled:
          stockControlTimeEnabled ?? this.stockControlTimeEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'permissionGranted': permissionGranted,
      'mode': mode,
      'lowStockEnabled': lowStockEnabled,
      'stockControlTimeEnabled': stockControlTimeEnabled,
    };
  }

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      permissionGranted: (map['permissionGranted'] ?? false) as bool,
      mode: (map['mode'] ?? 'sound').toString(),
      lowStockEnabled: (map['lowStockEnabled'] ?? true) as bool,
      stockControlTimeEnabled: (map['stockControlTimeEnabled'] ?? true) as bool,
    );
  }

  String toJson() => json.encode(toMap());

  factory NotificationSettings.fromJson(String source) =>
      NotificationSettings.fromMap(json.decode(source) as Map<String, dynamic>);
}
