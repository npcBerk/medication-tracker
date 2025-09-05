import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:medication_tracker/core/storage/shared_prefs_storage.dart';
import 'package:medication_tracker/features/inventory/domain/models/app_state.dart';
import 'package:medication_tracker/features/inventory/domain/models/notification_settings.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';
import 'package:medication_tracker/features/inventory/application/notification_planner.dart';
import 'package:medication_tracker/core/notifications/notification_service.dart';

final appStateProvider = StateNotifierProvider<AppStateController, AppState>((
  ref,
) {
  return AppStateController(storage: SharedPrefsStorage());
});

class AppStateController extends StateNotifier<AppState> {
  final SharedPrefsStorage storage;
  Timer? _dateCheckTimer;

  AppStateController({required this.storage}) : super(AppState.initial()) {
    _init();
  }

  Future<void> _init() async {
    // Load app state
    final Map<String, dynamic>? map = await storage.readAppState();
    if (map != null) {
      state = AppState.fromMap(map);
    }

    // Apply daily decrement if needed
    await _applyDailyDecrementIfNeeded();

    // Start periodic date check (hourly)
    _dateCheckTimer?.cancel();
    _dateCheckTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => _applyDailyDecrementIfNeeded(),
    );

    // Plan notifications initially
    await NotificationPlanner(NotificationService()).replan(state);
  }

  Future<void> _persist() async {
    await storage.writeAppState(state.toMap());
    // Replan notifications on any state change relevant for notifications
    await NotificationPlanner(NotificationService()).replan(state);
  }

  Future<bool> requestNotificationPermission() async {
    final bool granted = await NotificationService().requestNotificationPermission();
    state = state.copyWith(
      notifications: state.notifications.copyWith(permissionGranted: granted),
    );
    await _persist();
    return granted;
  }

  Future<void> _applyDailyDecrementIfNeeded() async {
    final String today = DateFormat('EEE, dd MMM yyyy').format(DateTime.now());
    final String? lastUpdate = await storage.readLastStockUpdate();
    if (lastUpdate != today) {
      state = state.copyWith(
        products: state.products
            .map(
              (Product p) => p.copyWith(
                quantity: (p.quantity - p.dailyDecrease).clamp(0, 1 << 31),
              ),
            )
            .toList(),
      );
      await storage.writeLastStockUpdate(today);
      await _persist();
    }
  }

  // Product operations
  void addProduct({
    required String name,
    required int quantity,
    required int dailyDecrease,
    required List<String> stockControlTimes,
  }) {
    if (state.products.length >= 20) return;
    final Product newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      quantity: quantity,
      initialQuantity: quantity,
      dailyDecrease: dailyDecrease,
      stockControlTimes: stockControlTimes,
      dateAdded: DateTime.now(),
    );
    state = state.copyWith(products: [...state.products, newProduct]);
    _persist();
  }

  void deleteProduct(String id) {
    state = state.copyWith(
      products: state.products.where((p) => p.id != id).toList(),
    );
    _persist();
  }

  void updateProduct(
    String id, {
    String? name,
    int? quantity,
    int? dailyDecrease,
    List<String>? stockControlTimes,
  }) {
    state = state.copyWith(
      products: state.products.map((Product p) {
        if (p.id != id) return p;
        int newInitial = p.initialQuantity;
        if (quantity != null) {
          final int quantityChange = quantity - p.quantity;
          newInitial = p.initialQuantity + quantityChange;
        }
        return p.copyWith(
          name: name?.trim(),
          quantity: quantity,
          initialQuantity: newInitial,
          dailyDecrease: dailyDecrease,
          stockControlTimes: stockControlTimes,
        );
      }).toList(),
    );
    _persist();
  }

  // Notes
  void updateNotes(String notes) {
    state = state.copyWith(
      notes: notes.length <= 1000 ? notes : notes.substring(0, 1000),
    );
    _persist();
  }

  // Settings
  void updateReminderDays(int days) {
    state = state.copyWith(reminderDays: days);
    _persist();
  }

  void updateLanguage(String language) {
    state = state.copyWith(language: language);
    _persist();
  }

  void updateNotificationSettings(NotificationSettings updates) {
    NotificationSettings newSettings = state.notifications.copyWith(
      permissionGranted: updates.permissionGranted,
      mode: updates.mode,
      lowStockEnabled: updates.lowStockEnabled,
      stockControlTimeEnabled: updates.stockControlTimeEnabled,
    );
    if (updates.mode == 'off') {
      newSettings = newSettings.copyWith(
        lowStockEnabled: false,
        stockControlTimeEnabled: false,
      );
    }
    state = state.copyWith(notifications: newSettings);
    _persist();
  }

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    _persist();
  }

  @override
  void dispose() {
    _dateCheckTimer?.cancel();
    super.dispose();
  }
}
