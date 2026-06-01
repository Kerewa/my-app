




// ignore: unused_shown_name
import 'package:flutter/material.dart' show AppBarTheme, BorderRadius, BuildContext, CardThemeData, ColorScheme, Colors, Container, EdgeInsets, FontWeight, Icon, Icons, Key, MainAxisAlignment, MaterialApp, RoundedRectangleBorder, Row, Scaffold, SizedBox, StatelessWidget, Text, TextStyle, ThemeData, Widget, WidgetsFlutterBinding, debugPrint, runApp;
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:my_app/providers/auth_provider.dart' show AuthProvider;
import 'providers/ticket_provider.dart';
import 'providers/store_provider.dart';
import 'screens/auth/login_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool isFirebaseInitialized = false;
  
  // Try initializing Firebase
  try {
    // If config files exist, Firebase.initializeApp() will succeed.
    // If not, it throws an error which we catch to switch to Mock Mode.
    await Firebase.initializeApp();
    isFirebaseInitialized = true;
    await NotificationService().initialize();
  } catch (e) {
    debugPrint("Firebase initialization failed/skipped: $e");
    debugPrint("App will start in DEMO/MOCK mode for local testing.");
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final provider = AuthProvider();
          provider.setMockMode(!isFirebaseInitialized);
          return provider;
        }),
        ChangeNotifierProvider(create: (_) {
          final provider = TicketProvider();
          provider.setMockMode(!isFirebaseInitialized);
          return provider;
        }),
        ChangeNotifierProvider(create: (_) {
          final provider = StoreProvider();
          provider.setMockMode(!isFirebaseInitialized);
          return provider;
        }),
      ],
      child: const AthiWaterHelpDeskApp(),
    ),
  );
}
class AthiWaterHelpDeskApp extends StatelessWidget {
  const AthiWaterHelpDeskApp({super.key});
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    return MaterialApp(
      title: 'Athi Water ICT Help Desk',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightBlue[800]!,
          primary: Colors.lightBlue[800]!,
          secondary: Colors.teal[700]!,
          surface: Colors.grey[100]!,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.lightBlue[800],
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      home: Scaffold(
        body: const LoginScreen(),
        bottomNavigationBar: authProvider.useMockMode
            ? Container(
                color: Colors.amber[800],
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'RUNNING IN OFFLINE MOCK MODE (NO FIREBASE CONFIG FOUND)',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}