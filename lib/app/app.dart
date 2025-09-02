import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medication_tracker/features/inventory/application/app_state_controller.dart';
import 'package:medication_tracker/features/inventory/presentation/pages/home_page.dart';
import 'package:medication_tracker/features/inventory/presentation/pages/profile_page.dart';
import 'package:medication_tracker/core/localization/app_localizations.dart';

class MedicationApp extends ConsumerWidget {
  const MedicationApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(appStateProvider.select((s) => s.isDarkMode));
    final language = ref.watch(appStateProvider.select((s) => s.language));

    return MaterialApp(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).t('stockCounter'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: Color(0xFF030213),
          onPrimary: Colors.white,
          secondary: Color(0xFFECECF0),
          onSecondary: Color(0xFF030213),
          error: Color(0xFFD4183D),
          onError: Colors.white,
          background: Colors.white,
          onBackground: Color(0xFF202022),
          surface: Colors.white,
          onSurface: Color(0xFF202022),
          surfaceVariant: Color(0xFFF3F3F5),
          outline: Color(0x1A000000),
          shadow: Colors.black,
          primaryContainer: Color(0xFF030213),
          onPrimaryContainer: Colors.white,
          secondaryContainer: Color(0xFFE9EBEF),
          onSecondaryContainer: Color(0xFF030213),
          tertiary: Color(0xFFECECF0),
          onTertiary: Color(0xFF030213),
          tertiaryContainer: Color(0xFFE9EBEF),
          onTertiaryContainer: Color(0xFF030213),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF202022),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0x1A000000)),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: const MaterialStatePropertyAll(Color(0xFF030213)),
            foregroundColor: const MaterialStatePropertyAll(Colors.white),
            padding: const MaterialStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: const MaterialStatePropertyAll(Color(0xFF030213)),
            side: const MaterialStatePropertyAll(BorderSide(color: Color(0x1A000000))),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F3F5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF030213), width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        dividerTheme: const DividerThemeData(color: Color(0x1A000000)),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF030213),
          unselectedItemColor: Color(0x99000000),
          type: BottomNavigationBarType.fixed,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFFFFFFFF),
          onPrimary: Color(0xFF202022),
          secondary: Color(0xFF454545),
          onSecondary: Colors.white,
          error: Color(0xFF913144),
          onError: Color(0xFFA34B53),
          background: Color(0xFF242424),
          onBackground: Color(0xFFEFEFEF),
          surface: Color(0xFF242424),
          onSurface: Color(0xFFEFEFEF),
          surfaceVariant: Color(0xFF444444),
          outline: Color(0xFF444444),
          shadow: Colors.black,
          primaryContainer: Color(0xFFFFFFFF),
          onPrimaryContainer: Color(0xFF202022),
          secondaryContainer: Color(0xFF303030),
          onSecondaryContainer: Color(0xFFEFEFEF),
          tertiary: Color(0xFF444444),
          onTertiary: Color(0xFFEFEFEF),
          tertiaryContainer: Color(0xFF303030),
          onTertiaryContainer: Color(0xFFEFEFEF),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Color(0xFF242424),
          foregroundColor: Color(0xFFEFEFEF),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xFF444444)),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: const MaterialStatePropertyAll(Colors.white),
            foregroundColor: const MaterialStatePropertyAll(Color(0xFF202022)),
            padding: const MaterialStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: const MaterialStatePropertyAll(Colors.white),
            side: const MaterialStatePropertyAll(BorderSide(color: Color(0xFF444444))),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF303030),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Colors.white, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFF444444)),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF242424),
          selectedItemColor: Colors.white,
          unselectedItemColor: Color(0x99FFFFFF),
          type: BottomNavigationBarType.fixed,
        ),
      ),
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
            icon: const Icon(Icons.home),
            label: AppLocalizations.of(context).t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: AppLocalizations.of(context).t('profile'),
          ),
        ],
      ),
    );
  }
}
