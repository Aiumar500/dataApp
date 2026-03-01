import 'package:flutter/material.dart';
import '../services/api.dart';

class ForgotPinPage extends StatefulWidget {
  const ForgotPinPage({super.key});

  @override
  State<ForgotPinPage> createState() => _ForgotPinPageState();
}

class _ForgotPinPageState extends State<ForgotPinPage> {
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();
  final pinCtrl = TextEditingController();

  bool otpSent = false;
  bool loading = false;

  Future<void> sendOtp() async {
    setState(() => loading = true);

    final res = await Api().sendForgotPinOtp(
      phone: phoneCtrl.text.trim(),
    );

    setState(() {
      loading = false;
      otpSent = res.success;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(res.message)));
  }

  Future<void> resetPin() async {
    setState(() => loading = true);

    final res = await Api().resetPin(
      phone: phoneCtrl.text.trim(),
      otp: otpCtrl.text.trim(),
      newPin: pinCtrl.text.trim(),
    );

    setState(() => loading = false);

    if (res.success && mounted) {
      Navigator.pop(context);
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(res.message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset PIN")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Phone Number"),
            ),
            const SizedBox(height: 20),
            if (otpSent) ...[
              TextField(
                controller: otpCtrl,
                decoration: const InputDecoration(labelText: "OTP"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: pinCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: "New Transaction PIN"),
              ),
            ],
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading
                    ? null
                    : otpSent
                        ? resetPin
                        : sendOtp,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(otpSent ? "RESET PIN" : "SEND OTP"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
