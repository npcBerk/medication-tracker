import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/core/localization/app_localizations.dart';

class AddProductSheet extends ConsumerStatefulWidget {
  const AddProductSheet({super.key});

  @override
  ConsumerState<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<AddProductSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _dailyCtrl = TextEditingController();
  final List<TextEditingController> _timeCtrls = List.generate(
    4,
    (_) => TextEditingController(),
  );

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _dailyCtrl.dispose();
    for (final ctrl in _timeCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          t.t('addNewProduct'),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.fontSize ?? 24) - 2,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t.t('fillProductDetails'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontSize: (Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.fontSize ?? 14) - 1,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(LucideIcons.x),
                    style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                t.t('productName'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: (Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.fontSize ?? 16) - 1,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  hintText: t.t('enterProductName'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Text(
                '${t.t('productQuantity')} (1-500)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: (Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.fontSize ?? 16) - 1,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: t.t('enterQuantity'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${t.t('dailyDecreaseAmount')} (1-500)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: (Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.fontSize ?? 16) - 1,
                    ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _dailyCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: t.t('enterDailyDecrease'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(
                    LucideIcons.clock3,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t.t('stockControlTimes'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: (Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.fontSize ?? 16) - 1,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildTimeInput(context, _timeCtrls[0], t.t('controlTime1')),
                        const SizedBox(height: 12),
                        _buildTimeInput(context, _timeCtrls[2], t.t('controlTime3')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        _buildTimeInput(context, _timeCtrls[1], t.t('controlTime2')),
                        const SizedBox(height: 12),
                        _buildTimeInput(context, _timeCtrls[3], t.t('controlTime4')),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                t.t('notifyBeforeTimes'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _addProduct,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(t.t('addProduct')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(t.t('cancel')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeInput(
    BuildContext context,
    TextEditingController controller,
    String label,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: '--:--',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        suffixIcon: Icon(LucideIcons.clock3, size: 20),
      ),
      onTap: () async {
        final TimeOfDay? time = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (time != null) {
          controller.text =
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        }
      },
      readOnly: true,
    );
  }

  void _addProduct() {
    final name = _nameCtrl.text.trim();
    final q = int.tryParse(_qtyCtrl.text) ?? 0;
    final d = int.tryParse(_dailyCtrl.text) ?? 0;

    if (name.isEmpty || q < 1 || q > 500 || d < 1 || d > 500) return;

    final times = _timeCtrls
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    ref
        .read(appStateProvider.notifier)
        .addProduct(
          name: name,
          quantity: q,
          dailyDecrease: d,
          stockControlTimes: times,
        );

    Navigator.pop(context);
  }
}
