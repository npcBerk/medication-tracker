import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';
import 'package:medication_tracker/core/localization/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show StateProvider;

final dismissedBannerProvider = StateProvider<Set<String>>((ref) => <String>{});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(appStateProvider.select((s) => s.products));
    final reminderDays = ref.watch(
      appStateProvider.select((s) => s.reminderDays),
    );
    final now = DateTime.now();
    final t = AppLocalizations.of(context);
    final dismissed = ref.watch(dismissedBannerProvider);

    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inventory_2_outlined, size: 64),
              const SizedBox(height: 12),
              Text(t.t('noProductsAdded'), textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(t.t('goToProfileToAdd'), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    final List<Product> sorted = [...products]
      ..sort((a, b) => a.quantity.compareTo(b.quantity));

    final approaching = products.where((p) {
      if (p.stockControlTimes.isEmpty) return false;
      return p.stockControlTimes.any((t) {
        final parts = t.split(':');
        if (parts.length != 2) return false;
        final h = int.tryParse(parts.first) ?? 0;
        final m = int.tryParse(parts.last) ?? 0;
        final control = DateTime(now.year, now.month, now.day, h, m);
        final tenBefore = control.subtract(const Duration(minutes: 10));
        return now.isAfter(tenBefore) && now.isBefore(control);
      });
    }).toList();

    final lowStock = products.where((p) {
      if (p.dailyDecrease <= 0) return false;
      final daysUntilDepletion = p.quantity ~/ p.dailyDecrease;
      return daysUntilDepletion <= reminderDays || p.quantity == 0;
    }).toList();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final p = sorted[index];
        final int daysUntilDepletion = p.dailyDecrease == 0
            ? 999999
            : (p.quantity ~/ p.dailyDecrease);
        final bool isOut = p.quantity == 0;
        final bool isLow = !isOut && daysUntilDepletion <= reminderDays;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lowStock.contains(p) && !isOut)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${p.name}: $daysUntilDepletion ${t.t('daysLeft')}',
                          ),
                        ),
                      ],
                    ),
                  ),
                if (approaching.contains(p) && !dismissed.contains(p.id))
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${t.t('controlTimeApproaching')} (${_nextControlTime(p)})',
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ref.read(dismissedBannerProvider.notifier).state = {
                              ...dismissed,
                              p.id,
                            };
                          },
                          icon: const Icon(Icons.close, size: 16),
                          tooltip: t.t('dismiss'),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      '${p.quantity}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(width: 4),
                    Text(t.t('piece')),
                  ],
                ),
                const SizedBox(height: 8),
                if (isOut || isLow)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Chip(
                      label: Text(
                        isOut
                            ? t.t('outOfStock')
                            : '$daysUntilDepletion ${t.t('daysLeft')}',
                      ),
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.error.withOpacity(0.15),
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.error.withOpacity(0.3),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: p.initialQuantity == 0
                      ? 0
                      : (p.quantity / p.initialQuantity).clamp(0, 1).toDouble(),
                  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                ),
                const SizedBox(height: 8),
                if (p.stockControlTimes.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Text('${t.t('control')}: ${_nextControlTime(p)}'),
                      const Spacer(),
                      if (p.stockControlTimes.length > 1)
                        Text(
                          '+${p.stockControlTimes.length - 1} ${t.t('moreTimes')}',
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _nextControlTime(Product p) {
    if (p.stockControlTimes.isEmpty) return null;
    final DateTime now = DateTime.now();
    final int currentMins = now.hour * 60 + now.minute;
    final List<(String time, int mins)> times = p.stockControlTimes
        .where((t) => t.isNotEmpty)
        .map((t) {
          final parts = t.split(':');
          final h = int.tryParse(parts.first) ?? 0;
          final m = int.tryParse(parts.last) ?? 0;
          return (t, h * 60 + m);
        })
        .toList();
    times.sort((a, b) => a.$2.compareTo(b.$2));
    final next = times.firstWhere(
      (e) => e.$2 > currentMins,
      orElse: () => times.first,
    );
    return next.$1;
  }
}
