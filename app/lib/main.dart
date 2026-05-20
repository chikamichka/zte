import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_strings.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const ZTEApp());
}

class ZTEApp extends StatelessWidget {
  const ZTEApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the entire app when language changes (handles RTL/LTR switch too)
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (_, lang, __) {
        return MaterialApp(
          title: 'ZTE Vendeur',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.system,
          locale: Locale(lang),
          // RTL for Arabic
          builder: (context, child) => Directionality(
            textDirection: languageNotifier.textDirection,
            child: child!,
          ),
          theme: ThemeData(
            brightness: Brightness.light,
            colorSchemeSeed: const Color(0xFF00AEEF),
            useMaterial3: true,
            textTheme: GoogleFonts.dmSansTextTheme(ThemeData.light().textTheme),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorSchemeSeed: const Color(0xFF00AEEF),
            useMaterial3: true,
            textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
