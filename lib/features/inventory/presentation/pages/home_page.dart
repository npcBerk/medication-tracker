import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(appStateProvider.select((s) => s.products));
    final reminderDays = ref.watch(
      appStateProvider.select((s) => s.reminderDays),
    );

    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.inventory_2_outlined, size: 64),
              SizedBox(height: 12),
              Text('No Products Added', textAlign: TextAlign.center),
              SizedBox(height: 6),
              Text(
                'Go to Profile to add your first product',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final List<Product> sorted = [...products]
      ..sort((a, b) => a.quantity.compareTo(b.quantity));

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
                    const Text('Piece'),
                  ],
                ),
                const SizedBox(height: 8),
                if (isOut || isLow)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Chip(
                      label: Text(
                        isOut
                            ? 'Out of Stock'
                            : '$daysUntilDepletion days left',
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
                      Text('Control: ${_nextControlTime(p)}'),
                      const Spacer(),
                      if (p.stockControlTimes.length > 1)
                        Text('+${p.stockControlTimes.length - 1} more times'),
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
