import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_state.dart';
import 'core/api_client.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(HazarApp(prefs: prefs));
}

class HazarApp extends StatelessWidget {
  const HazarApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.cairoTextTheme();
    return ChangeNotifierProvider(
      create: (_) => AppState(ApiClient(), prefs),
      child: MaterialApp(
        title: 'نظام إدارة الدوام',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          textTheme: baseTextTheme,
          fontFamily: GoogleFonts.cairo().fontFamily,
        ),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _showSplash
          ? SplashScreen(onContinue: _handleContinue)
          : appState.isAuthenticated
              ? const HomeScreen()
              : const LoginScreen(),
    );
  }

  void _handleContinue() {
    setState(() => _showSplash = false);
  }
}
