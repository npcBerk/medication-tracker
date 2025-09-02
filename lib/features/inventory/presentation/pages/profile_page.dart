import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';
import 'package:medication_tracker/core/localization/app_localizations.dart';
import 'package:medication_tracker/features/inventory/presentation/widgets/add_product_dialog.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final TextEditingController _notesCtrl = TextEditingController();
  final int noteCharLimit = 1000;

  @override
  void initState() {
    super.initState();
    _notesCtrl.text = ref.read(appStateProvider).notes;
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final products = state.products;
    final t = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: ClipRect(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                t.t('profileAndSettings'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Product Management Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.12),
                ),
              ),
              margin: const EdgeInsets.only(bottom: 16),
              color: Theme.of(context).colorScheme.surface,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.inbox, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          t.t('productManagement'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${products.length}/20 ${t.t('products')}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                        ),
                        onPressed: products.length >= 20
                            ? null
                            : () => _openAddProductDialog(context),
                        icon: Icon(LucideIcons.plus),
                        label: Text(t.t('addProduct')),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      t.t('yourProducts'),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ...products.map((product) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(product.name)),
                            IconButton(
                              icon: Icon(
                                LucideIcons.edit,
                                size: 16,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.5),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 36,
                              ),
                              onPressed: () =>
                                  _openEditProductDialog(context, product),
                            ),
                            IconButton(
                              icon: Icon(
                                LucideIcons.trash2,
                                size: 16,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withOpacity(0.5),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 36,
                                height: 36,
                              ),
                              onPressed: () => ref
                                  .read(appStateProvider.notifier)
                                  .deleteProduct(product.id),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Notes Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.12),
                ),
              ),
              margin: const EdgeInsets.only(bottom: 16),
              color: Theme.of(context).colorScheme.surface,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.fileText, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          t.t('notes'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 4,
                      maxLength: noteCharLimit,
                      decoration: InputDecoration(
                        hintText: t.t('addNotesHere'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                        fillColor: Theme.of(context).colorScheme.surfaceVariant,
                        filled: true,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.35),
                            width: 1,
                          ),
                        ),
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.8),
                      ),
                      onChanged: (v) =>
                          ref.read(appStateProvider.notifier).updateNotes(v),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t.t('maxCharactersSupported'),
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${_notesCtrl.text.length}/$noteCharLimit',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Settings Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.12),
                ),
              ),
              margin: const EdgeInsets.only(bottom: 24),
              color: Theme.of(context).colorScheme.surface,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.settings, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          t.t('settings'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Notification Settings Title
                    Row(
                      children: [
                        Icon(LucideIcons.bell, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          t.t('notificationSettings'),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${t.t('notificationPermissions')}\n'
                      '${t.t('enableNotificationsDescription')}',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Align(
                      alignment: Alignment.center,
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        onPressed: () async {
                          await ref
                              .read(appStateProvider.notifier)
                              .requestNotificationPermission();
                        },
                        child: Text(
                          state.notifications.permissionGranted
                              ? t.t('permissionGranted')
                              : t.t('allowNotifications'),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Notification Modes
                    Text(
                      t.t('notificationModes'),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),

                    const SizedBox(height: 8),

                    Column(
                      children: [
                        RadioListTile<String>(
                          title: Row(
                            children: [
                              Icon(LucideIcons.volume2, size: 18),
                              const SizedBox(width: 6),
                              Text(t.t('sound')),
                            ],
                          ),
                          value: 'sound',
                          groupValue: state.notifications.mode,
                          selected: state.notifications.mode == 'sound',
                          tileColor: state.notifications.mode == 'sound'
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).colorScheme.surfaceVariant,
                          selectedTileColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.grey.shade400,
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.12),
                            ),
                          ),
                          onChanged: (value) {
                            ref
                                .read(appStateProvider.notifier)
                                .updateNotificationSettings(
                                  state.notifications.copyWith(mode: value!),
                                );
                          },
                        ),
                        const SizedBox(height: 8),
                        RadioListTile<String>(
                          title: Row(
                            children: [
                              Icon(LucideIcons.volumeX, size: 18),
                              const SizedBox(width: 6),
                              Text(t.t('silent')),
                            ],
                          ),
                          value: 'silent',
                          groupValue: state.notifications.mode,
                          selected: state.notifications.mode == 'silent',
                          tileColor: state.notifications.mode == 'silent'
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).colorScheme.surfaceVariant,
                          selectedTileColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.grey.shade300,
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.12),
                            ),
                          ),
                          onChanged: (value) {
                            ref
                                .read(appStateProvider.notifier)
                                .updateNotificationSettings(
                                  state.notifications.copyWith(mode: value!),
                                );
                          },
                        ),
                        const SizedBox(height: 8),
                        RadioListTile<String>(
                          title: Row(
                            children: [
                              Icon(LucideIcons.bellOff, size: 18),
                              const SizedBox(width: 6),
                              Text(t.t('off')),
                            ],
                          ),
                          value: 'off',
                          groupValue: state.notifications.mode,
                          selected: state.notifications.mode == 'off',
                          tileColor: state.notifications.mode == 'off'
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).colorScheme.surfaceVariant,
                          selectedTileColor:
                              Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.grey.shade300,
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                            side: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.12),
                            ),
                          ),
                          onChanged: (value) {
                            ref
                                .read(appStateProvider.notifier)
                                .updateNotificationSettings(
                                  state.notifications.copyWith(mode: value!),
                                );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Notification Types
                    Text(
                      t.t('notificationTypes'),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),

                    SwitchListTile(
                      secondary: Icon(LucideIcons.packageOpen, size: 18),
                      title: Text(t.t('lowStockReminders')),
                      value: state.notifications.lowStockEnabled,
                      onChanged: state.notifications.mode == 'off'
                          ? null
                          : (val) {
                              ref
                                  .read(appStateProvider.notifier)
                                  .updateNotificationSettings(
                                    state.notifications.copyWith(
                                      lowStockEnabled: val,
                                    ),
                                  );
                            },
                    ),

                    SwitchListTile(
                      secondary: Icon(LucideIcons.clock3, size: 18),
                      title: Text(t.t('stockControlTimeNotifications')),
                      value: state.notifications.stockControlTimeEnabled,
                      onChanged: state.notifications.mode == 'off'
                          ? null
                          : (val) {
                              ref
                                  .read(appStateProvider.notifier)
                                  .updateNotificationSettings(
                                    state.notifications.copyWith(
                                      stockControlTimeEnabled: val,
                                    ),
                                  );
                            },
                    ),

                    const Divider(),

                    // Low Stock Reminders Options
                    Row(
                      children: [
                        Icon(LucideIcons.bellRing, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          t.t('lowStockReminders'),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    Text(
                      t.t('showAlertsWhen'),
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),

                    RadioListTile<int>(
                      title: Text(t.t('oneWeekBefore')),
                      value: 7,
                      groupValue: state.reminderDays,
                      onChanged: (value) {
                        ref
                            .read(appStateProvider.notifier)
                            .updateReminderDays(value!);
                      },
                    ),

                    RadioListTile<int>(
                      title: Text(t.t('fiveDaysBefore')),
                      value: 5,
                      groupValue: state.reminderDays,
                      onChanged: (value) {
                        ref
                            .read(appStateProvider.notifier)
                            .updateReminderDays(value!);
                      },
                    ),

                    RadioListTile<int>(
                      title: Text(t.t('threeDaysBefore')),
                      value: 3,
                      groupValue: state.reminderDays,
                      onChanged: (value) {
                        ref
                            .read(appStateProvider.notifier)
                            .updateReminderDays(value!);
                      },
                    ),

                    const Divider(),

                    // Language Settings
                    Row(
                      children: [
                        Icon(LucideIcons.languages, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          t.t('language'),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    RadioListTile<String>(
                      title: Text(t.t('english')),
                      value: 'en',
                      groupValue: state.language,
                      onChanged: (val) {
                        ref
                            .read(appStateProvider.notifier)
                            .updateLanguage(val!);
                      },
                    ),
                    RadioListTile<String>(
                      title: Text(t.t('turkish')),
                      value: 'tr',
                      groupValue: state.language,
                      onChanged: (val) {
                        ref
                            .read(appStateProvider.notifier)
                            .updateLanguage(val!);
                      },
                    ),

                    const Divider(),

                    // Theme Settings
                    Row(
                      children: [
                        Icon(LucideIcons.sunMedium, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          t.t('themeSettings'),
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      title: Text(t.t('darkMode')),
                      value: state.isDarkMode,
                      onChanged: (val) {
                        ref.read(appStateProvider.notifier).toggleTheme();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAddProductDialog(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const AddProductSheet(),
    );
  }

  Future<void> _openEditProductDialog(BuildContext context, Product p) async {
    final nameCtrl = TextEditingController(text: p.name);
    final qtyCtrl = TextEditingController(text: p.quantity.toString());
    final dailyCtrl = TextEditingController(text: p.dailyDecrease.toString());
    final timeCtrls = List.generate(
      4,
      (i) => TextEditingController(
        text: i < p.stockControlTimes.length ? p.stockControlTimes[i] : '',
      ),
    );
    final t = AppLocalizations.of(context);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.t('editProduct')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: t.t('productName')),
                controller: nameCtrl,
              ),
              TextField(
                decoration: InputDecoration(
                  labelText: t.t('productQuantityRange'),
                ),
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
              ),
              TextField(
                decoration: InputDecoration(
                  labelText: t.t('dailyDecreaseAmount'),
                ),
                controller: dailyCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(t.t('stockControlTimes')),
              ),
              for (int i = 0; i < 4; i++)
                TextField(
                  decoration: InputDecoration(
                    labelText: '${t.t('control')} ${i + 1}',
                  ),
                  controller: timeCtrls[i],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.t('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final q = int.tryParse(qtyCtrl.text) ?? p.quantity;
              final d = int.tryParse(dailyCtrl.text) ?? p.dailyDecrease;
              if (name.isEmpty || q < 1 || q > 500 || d < 1 || d > 500) return;
              final times = timeCtrls
                  .map((c) => c.text.trim())
                  .where((t) => t.isNotEmpty)
                  .toList();
              ref
                  .read(appStateProvider.notifier)
                  .updateProduct(
                    p.id,
                    name: name,
                    quantity: q,
                    dailyDecrease: d,
                    stockControlTimes: times,
                  );
              Navigator.pop(context);
            },
            child: Text(t.t('saveChanges')),
          ),
        ],
      ),
    );
    for (final c in [nameCtrl, qtyCtrl, dailyCtrl, ...timeCtrls]) {
      c.dispose();
    }
  }
}
