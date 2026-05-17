import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'localization/app_localizations.dart';
import 'providers/locale_provider.dart';
import 'providers/profile_provider.dart';
import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/main_layout.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: const NourApp(),
    ),
  );
}

class NourApp extends StatelessWidget {
  const NourApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'Nour — نور',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      locale: localeProvider.locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: const _AppEntry(),
    );
  }
}

/// Decides which screen to show first based on whether a profile exists
class _AppEntry extends StatelessWidget {
  const _AppEntry({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        if (provider.hasProfile) {
          return const MainLayout();
        }
        // Show welcome then profile setup
        return const WelcomeScreen();
      },
    );
  }
}

// ─── NOTE ────────────────────────────────────────────────────────────────────
// In WelcomeScreen's "start" button, navigate to ProfileSetupScreen instead
// of MainLayout directly when no profile exists. Example:
//
// onPressed: () {
//   final profile = Provider.of<ProfileProvider>(context, listen: false);
//   Navigator.of(context).pushReplacement(PageRouteBuilder(
//     pageBuilder: (_, __, ___) =>
//         profile.hasProfile ? const MainLayout() : const ProfileSetupScreen(),
//     ...
//   ));
// },
