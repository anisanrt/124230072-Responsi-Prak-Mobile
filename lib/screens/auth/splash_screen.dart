import 'package:flutter/material.dart';
import 'package:responsi_prak_mobile/screens/auth/login_screen.dart';
import 'package:responsi_prak_mobile/screens/bottom_nav.dart';
import 'package:responsi_prak_mobile/services/session_service.dart';
import 'package:responsi_prak_mobile/utils/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SessionService _sessionService = SessionService();

  @override
  void initState() {
    super.initState();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final username = await _sessionService.getSessionUsername();

    if (username != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const BottomNav()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shopping_cart, size: 80, color: AppColors.text),
          const SizedBox(height: 20),

          const Text(
            'MyStore',
            style: TextStyle(
              color: AppColors.background,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 100),

          CircularProgressIndicator(color: AppColors.text), // Indikator Kontras
        ],
      ),
    );
  }
}
