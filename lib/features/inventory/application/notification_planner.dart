import 'package:medication_tracker/core/notifications/notification_service.dart';
import 'package:medication_tracker/features/inventory/domain/models/app_state.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationPlanner {
  final NotificationService _service;
  NotificationPlanner(this._service);

  Future<void> replan(AppState state) async {
    await _service.cancelAll();
    if (!state.notifications.permissionGranted) return;
    if (state.notifications.mode == 'off') return;

    final bool playSound = state.notifications.mode == 'sound';

    if (state.notifications.stockControlTimeEnabled) {
      int id = 1000;
      for (final p in state.products) {
        for (final time in p.stockControlTimes) {
          if (time.isEmpty) continue;
          final parts = time.split(':');
          if (parts.length != 2) continue;
          final int h = int.tryParse(parts[0]) ?? 0;
          final int m = int.tryParse(parts[1]) ?? 0;
          final now = tz.TZDateTime.now(tz.local);
          var scheduled = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day,
            h,
            m,
          );
          // 10 dakika önce
          scheduled = scheduled.subtract(const Duration(minutes: 10));
          if (scheduled.isBefore(now)) {
            scheduled = scheduled.add(const Duration(days: 1));
          }
          await _service.scheduleNotification(
            id++,
            p.name,
            'Control time approaching ($time)',
            scheduled,
            playSound: playSound,
            channelId: 'med_channel',
            channelName: 'Medication',
            channelDescription: 'Medication notifications',
          );
        }
      }
    }
  }
}
