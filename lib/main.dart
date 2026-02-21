import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- User pages ---
import 'package:apha/pages/home_page.dart';
import 'package:apha/pages/login_page.dart';
import 'package:apha/pages/profile_screen.dart';
import 'package:apha/pages/card_screen.dart';
import 'package:apha/pages/certificate_screen.dart';
// ignore: unused_import
import 'package:apha/pages/members_screen.dart';
import 'package:apha/pages/offers_screen.dart';
import 'package:apha/pages/notifications_screen.dart';

// --- Admin pages ---
import 'package:apha/pages/admin.dart' as admin_page;
import 'package:apha/pages/add_user.dart';
import 'package:apha/pages/request.dart';

// --- New / Missing Pages ---
import 'package:apha/pages/renew_individual.dart';
import 'package:apha/pages/update_member.dart'; // ← Updated page (no parameters)

void main() {
  runApp(const APHAApp());
}

class APHAApp extends StatelessWidget {
  const APHAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'APHA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(
          0xFF006837,
        ), // Green theme to match your app
      ),
      home: const SplashScreen(),
      builder: (context, child) {
        return SafeArea(child: child!);
      },
      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomePage(),
        '/profile': (_) => const ProfileScreen(),
        '/card': (_) => const CardScreen(),
        '/certificate': (_) => const CertificateScreen(),
        '/offers': (_) => const OffersScreen(),
        '/notifications': (_) => const NotificationsScreen(),
        '/admin': (_) => const admin_page.AdminPage(),
        '/add_user': (_) => const AddUserPage(),
        '/request': (_) => const RequestsPage(),
        '/renew_individual': (_) => const RenewIndividualScreen(),

        // ✅ FIXED: UpdateMemberPage now takes NO parameters
        // It reads data from ModalRoute.settings.arguments internally
        '/update_member': (_) => const UpdateMemberPage(),
      },
    );
  }
}

// ✅ Splash Screen with Auto-Login Check
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final isAdmin = prefs.getBool('is_admin') ?? false;

    if (!mounted) return;

    if (isLoggedIn) {
      if (isAdmin) {
        Navigator.pushReplacementNamed(context, '/admin');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              height: 150,
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: const Color(0xFF006837), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(10),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.business,
                      size: 80,
                      color: Color(0xFF006837),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),

            // App Name
            const Text(
              'APHA',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Color(0xFF006837),
                letterSpacing: 4,
                shadows: [
                  Shadow(
                    color: Colors.black26,
                    offset: Offset(0, 4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Subtitle
            const Text(
              'Andhra Pradesh Hotels Association',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 60),

            // Loading Indicator
            const CircularProgressIndicator(
              color: Color(0xFF006837),
              strokeWidth: 4,
            ),
            const SizedBox(height: 20),
            const Text(
              'Loading...',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
