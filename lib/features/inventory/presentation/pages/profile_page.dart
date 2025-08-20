import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/domain/models/product.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final TextEditingController _notesCtrl = TextEditingController();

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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Text(
          'Product Management',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: products.length >= 20
              ? null
              : () => _openAddProductDialog(context),
          icon: const Icon(Icons.add),
          label: Text(
            'Add Product ${products.length >= 20 ? "(Limit Reached)" : ""}',
          ),
        ),
        const SizedBox(height: 8),
        for (final p in products)
          Card(
            child: ListTile(
              title: Text(p.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _openEditProductDialog(context, p),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () =>
                        ref.read(appStateProvider.notifier).deleteProduct(p.id),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),
        Text('Notes', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        TextField(
          controller: _notesCtrl,
          maxLength: 1000,
          maxLines: 4,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Add your notes here...',
          ),
          onChanged: (v) => ref.read(appStateProvider.notifier).updateNotes(v),
        ),

        const SizedBox(height: 16),
        Text('Settings', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),

        // Reminder Days
        ListTile(
          leading: const Icon(Icons.notifications_none),
          title: const Text('Low Stock Reminders'),
          subtitle: const Text('Show alerts when products will run out in:'),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('7 days'),
              selected: state.reminderDays == 7,
              onSelected: (_) =>
                  ref.read(appStateProvider.notifier).updateReminderDays(7),
            ),
            ChoiceChip(
              label: const Text('5 days'),
              selected: state.reminderDays == 5,
              onSelected: (_) =>
                  ref.read(appStateProvider.notifier).updateReminderDays(5),
            ),
            ChoiceChip(
              label: const Text('3 days'),
              selected: state.reminderDays == 3,
              onSelected: (_) =>
                  ref.read(appStateProvider.notifier).updateReminderDays(3),
            ),
          ],
        ),

        const Divider(height: 32),

        // Language
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Language'),
          subtitle: Text(state.language == 'en' ? 'English' : 'Turkish'),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('English'),
              selected: state.language == 'en',
              onSelected: (_) =>
                  ref.read(appStateProvider.notifier).updateLanguage('en'),
            ),
            ChoiceChip(
              label: const Text('Türkçe'),
              selected: state.language == 'tr',
              onSelected: (_) =>
                  ref.read(appStateProvider.notifier).updateLanguage('tr'),
            ),
          ],
        ),

        const Divider(height: 32),

        // Theme
        SwitchListTile(
          value: state.isDarkMode,
          onChanged: (_) => ref.read(appStateProvider.notifier).toggleTheme(),
          title: const Text('Dark Mode'),
          secondary: const Icon(Icons.dark_mode_outlined),
        ),

        const Divider(height: 32),

        // Notification settings (izin/mode/toggles) — yerel bildirim entegrasyonundan sonra aktifleşecek
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Notification Settings'),
          subtitle: Text('Mode: ${state.notifications.mode}'),
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Sound'),
              selected: state.notifications.mode == 'sound',
              onSelected: (_) => ref
                  .read(appStateProvider.notifier)
                  .updateNotificationSettings(
                    state.notifications.copyWith(mode: 'sound'),
                  ),
            ),
            ChoiceChip(
              label: const Text('Silent'),
              selected: state.notifications.mode == 'silent',
              onSelected: (_) => ref
                  .read(appStateProvider.notifier)
                  .updateNotificationSettings(
                    state.notifications.copyWith(mode: 'silent'),
                  ),
            ),
            ChoiceChip(
              label: const Text('Off'),
              selected: state.notifications.mode == 'off',
              onSelected: (_) => ref
                  .read(appStateProvider.notifier)
                  .updateNotificationSettings(
                    state.notifications.copyWith(mode: 'off'),
                  ),
            ),
          ],
        ),
        SwitchListTile(
          value: state.notifications.lowStockEnabled,
          onChanged: state.notifications.mode == 'off'
              ? null
              : (v) => ref
                    .read(appStateProvider.notifier)
                    .updateNotificationSettings(
                      state.notifications.copyWith(lowStockEnabled: v),
                    ),
          title: const Text('Low Stock Reminders'),
        ),
        SwitchListTile(
          value: state.notifications.stockControlTimeEnabled,
          onChanged: state.notifications.mode == 'off'
              ? null
              : (v) => ref
                    .read(appStateProvider.notifier)
                    .updateNotificationSettings(
                      state.notifications.copyWith(stockControlTimeEnabled: v),
                    ),
          title: const Text('Stock Control Time Notifications'),
        ),
      ],
    );
  }

  Future<void> _openAddProductDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final dailyCtrl = TextEditingController();
    final timeCtrls = List.generate(4, (_) => TextEditingController());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Product Name'),
                controller: nameCtrl,
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Quantity (1–500)',
                ),
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Daily Decrease (1–500)',
                ),
                controller: dailyCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Stock Control Times (Optional)'),
              ),
              for (int i = 0; i < 4; i++)
                TextField(
                  decoration: InputDecoration(labelText: 'HH:MM (${i + 1})'),
                  controller: timeCtrls[i],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final q = int.tryParse(qtyCtrl.text) ?? 0;
              final d = int.tryParse(dailyCtrl.text) ?? 0;
              if (name.isEmpty || q < 1 || q > 500 || d < 1 || d > 500) return;
              final times = timeCtrls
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
            },
            child: const Text('Add Product'),
          ),
        ],
      ),
    );
    for (final c in [nameCtrl, qtyCtrl, dailyCtrl, ...timeCtrls]) {
      c.dispose();
    }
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

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Product Name'),
                controller: nameCtrl,
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Quantity (1–500)',
                ),
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Daily Decrease (1–500)',
                ),
                controller: dailyCtrl,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Stock Control Times (Optional)'),
              ),
              for (int i = 0; i < 4; i++)
                TextField(
                  decoration: InputDecoration(labelText: 'HH:MM (${i + 1})'),
                  controller: timeCtrls[i],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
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
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
    for (final c in [nameCtrl, qtyCtrl, dailyCtrl, ...timeCtrls]) {
      c.dispose();
    }
  }
}
