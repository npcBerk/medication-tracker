import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/presentation/pages/home_page.dart';
import 'package:medication_tracker/features/inventory/presentation/pages/profile_page.dart';
import 'package:medication_tracker/core/localization/app_localizations.dart';
import 'package:medication_tracker/core/theme/app_theme.dart';

class MedicationApp extends ConsumerWidget {
  const MedicationApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appStateProvider.select((s) => s.isDarkMode));
    final language = ref.watch(appStateProvider.select((s) => s.language));

    return MaterialApp(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).t('stockCounter'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(language),
      supportedLocales: const [Locale('en'), Locale('tr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppLocalizations.delegate,
      ],
      home: const _RootScaffold(),
    );
  }
}

class _RootScaffold extends StatefulWidget {
  const _RootScaffold();

  @override
  State<_RootScaffold> createState() => _RootScaffoldState();
}

class _RootScaffoldState extends State<_RootScaffold> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [HomePage(), ProfilePage()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(
          context,
        ).colorScheme.onSurface.withOpacity(0.6),
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            label: AppLocalizations.of(context).t('home'),
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.user),
            label: AppLocalizations.of(context).t('profile'),
          ),
        ],
      ),
    );
  }
}
