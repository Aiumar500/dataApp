import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../services/api.dart';
import 'register_page.dart';
import 'forgot_pin_page.dart';
import 'home_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final LocalAuthentication _auth = LocalAuthentication();

  bool _loading = false;

  // ---------------- LOGIN WITH PIN ----------------
  Future<void> _login() async {
    if (_phoneCtrl.text.isEmpty || _pinCtrl.text.isEmpty) {
      _toast("Please enter phone number and PIN");
      return;
    }

    setState(() => _loading = true);

    final res = await Api().login(
      phone: _phoneCtrl.text.trim(),
      pin: _pinCtrl.text.trim(),
    );

    setState(() => _loading = false);

    if (!mounted) return;

    if (res.success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      _toast(res.message);
    }
  }

  // ---------------- LOGIN WITH BIOMETRICS ----------------
  Future<void> _loginWithBiometrics() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) {
        _toast("Biometrics not available");
        return;
      }

      final authenticated = await _auth.authenticate(
        localizedReason: 'Authenticate to login',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated && mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      _toast("Biometric authentication failed");
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo / Icon
              const Icon(Icons.account_balance_wallet,
                  size: 80, color: Colors.blue),

              const SizedBox(height: 16),

              const Text(
                "Welcome Back",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                "Login to your account",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 32),

              // Phone
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  prefixIcon: Icon(Icons.phone),
                ),
              ),

              const SizedBox(height: 16),

              // PIN
              TextField(
                controller: _pinCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Transaction PIN",
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              // Forgot PIN
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForgotPinPage(),
                      ),
                    );
                  },
                  child: const Text("Forgot PIN?"),
                ),
              ),

              const SizedBox(height: 16),

              // Login Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text("LOGIN"),
                ),
              ),

              const SizedBox(height: 20),

              // Biometric Login
              OutlinedButton.icon(
                icon: const Icon(Icons.fingerprint),
                label: const Text("Login with Biometrics"),
                onPressed: _loginWithBiometrics,
              ),

              const SizedBox(height: 30),

              // Register Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don’t have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Create Account",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
