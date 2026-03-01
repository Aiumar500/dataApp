import 'package:flutter/material.dart';
import '../services/auth_storage.dart';
import 'login_page.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _proceed();
  }

  Future<void> _proceed() async {
    await Future.delayed(const Duration(seconds: 2));

    final token = await AuthStorage.readToken();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => (token != null && token.isNotEmpty)
            ? const HomeScreen()
            : const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Icon / Logo
              Icon(Icons.flash_on, size: 90, color: Colors.blue.shade700),

              const SizedBox(height: 16),

              // App Name
              const Text(
                'Bash Data Sub',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Tagline / Welcome text
              const Text(
                'Fast, Secure & Reliable VTU Services',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              // Loader
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
