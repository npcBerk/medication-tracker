import 'package:lucide_icons/lucide_icons.dart';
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
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.t('stockCounter')),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${products.length} ${t.t('entries')}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: products.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.packageOpen, size: 64),
                    const SizedBox(height: 12),
                    Text(t.t('noProductsAdded'), textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text(t.t('goToProfileToAdd'), textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: products.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 15),
                      itemBuilder: (context, index) {
                        final p = products[index];
                        return StockItem(
                          product: p,
                          reminderDays: reminderDays,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class StockItem extends ConsumerWidget {
  final Product product;
  final int reminderDays;

  const StockItem({
    super.key,
    required this.product,
    required this.reminderDays,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);

    final int daysUntilDepletion = product.dailyDecrease == 0
        ? 999999
        : (product.quantity ~/ product.dailyDecrease);
    final bool isOut = product.quantity == 0;
    final bool isLow = !isOut && daysUntilDepletion <= reminderDays;

    Color progressColor = Colors.black;
    String? warningText;
    bool showWarning = false;
    Widget? trailingWidget;
    String? extraInfo;

    if (isOut) {
      progressColor = Colors.red;
      warningText = t.t('outOfStock');
      showWarning = true;
      trailingWidget = Icon(LucideIcons.alertTriangle, color: Colors.red, size: 18);
    } else if (isLow) {
      progressColor = Colors.red;
      warningText = '${t.t('itEndsIn')} $daysUntilDepletion ${t.t('daysLeft')}';
      showWarning = true;
      trailingWidget = Icon(LucideIcons.alertTriangle, color: Colors.red, size: 18);
    } else if (product.stockControlTimes.length > 1) {
      extraInfo =
          '+${product.stockControlTimes.length - 1} ${t.t('moreTimes')}';
    }

    final nextTime = _nextControlTime(product);
    final timeToShow = nextTime ?? '';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
        ),
      ),
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst row: İsim, adet ve uyarı vs
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${product.quantity}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      t.t('piece'),
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    if (showWarning && trailingWidget != null) ...[
                      const SizedBox(width: 8),
                      trailingWidget,
                    ],
                    if (showWarning && warningText != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.shade700,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          warningText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                    if (!showWarning && extraInfo != null) ...[
                      const SizedBox(width: 10),
                      Text(
                        extraInfo,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (timeToShow.isNotEmpty)
              Row(
                children: [
                  Icon(
                    LucideIcons.clock3,
                    size: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    timeToShow,
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: product.initialQuantity == 0
                    ? 0
                    : (product.quantity / product.initialQuantity)
                          .clamp(0, 1)
                          .toDouble(),
                color: progressColor,
                backgroundColor: progressColor.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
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
