import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'firebase_options.dart';

// Screens
import 'screens/admin_login_screen.dart';
import 'screens/admin_panel_screen.dart';
import 'screens/family_tree_screen.dart';
import 'screens/super_admin_login_screen.dart';
import 'screens/super_admin_panel_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/my_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Clean URL support for Flutter Web (hash ഇല്ലാതാക്കാൻ)
  setUrlStrategy(PathUrlStrategy());

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint("⚠️ Firebase initialization error: $e");
  }

  runApp(const BalapilApp());
}

class BalapilApp extends StatelessWidget {
  const BalapilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balapil Family',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // ✅ App always starts from WelcomeScreen
      home: const WelcomeScreen(),
      routes: {
        AdminLoginScreen.routeName: (context) => const AdminLoginScreen(),
        SuperAdminLoginScreen.routeName: (context) =>
            const SuperAdminLoginScreen(),
        AdminPanelScreen.routeName: (context) => const AdminPanelScreen(),
        SuperAdminPanelScreen.routeName: (context) =>
            const SuperAdminPanelScreen(),
        // ❌ const നീക്കം ചെയ്തു
        FamilyTreeScreen.routeName: (context) => FamilyTreeScreen(),
        '/firebase_demo': (context) => MyHomePage(),
      },
    );
  }
}
