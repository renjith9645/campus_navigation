import 'package:aquarobo/ipscreen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'screens/home.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _configureWebViewPlatform();

  final notificationService = NotificationService();
  await notificationService.initialize();

  // Global sensor monitoring removed

  runApp(const MyApp());
}

void _configureWebViewPlatform() {
  if (kIsWeb) {
    return;
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    WebViewPlatform.instance = AndroidWebViewPlatform();
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    WebViewPlatform.instance = WebKitWebViewPlatform();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // 🎨 Dark theme palette (consistent with all screens)
  static const Color backgroundDark = Color(0xFF0B0C10);
  static const Color surfaceDark = Color(0xFF1F2833);
  static const Color accentCyan = Color(0xFF66FCF1);
  static const Color accentOrange = Color(0xFFFF9F1C);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFC5C6C7);

  @override
  Widget build(BuildContext context) {
    // Custom dark color scheme
    final ColorScheme darkColorScheme = const ColorScheme.dark(
      primary: accentCyan,
      secondary: accentOrange,
      surface: surfaceDark,
      // ignore: deprecated_member_use
      background: backgroundDark,
      error: Colors.redAccent,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      onSurface: textPrimary,
      // ignore: deprecated_member_use
      onBackground: textPrimary,
      onError: Colors.white,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus_navigation',
      theme: ThemeData(
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: backgroundDark,
        useMaterial3: true,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: textPrimary,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
          bodyMedium: TextStyle(
            color: textSecondary,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceDark,
          indicatorColor: accentCyan.withOpacity(0.2),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(color: accentCyan);
              }
              return const TextStyle(color: textSecondary);
            },
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentCyan,
            foregroundColor: Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundDark,
          foregroundColor: textPrimary,
          elevation: 0,
        ),
      ),
      home: IpScreen(),
    );
  }
}