import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';

class DashboardPage extends StatelessWidget {
  final User user;

  const DashboardPage({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// Virtual Account Card
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Funding Account",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(user.accountNumber,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(user.bankName),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(text: user.accountNumber),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text("Account number copied")),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// Wallet Balance
          Card(
            color: Colors.indigo,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text("Wallet Balance",
                      style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(
                    "₦${user.walletBalance.toStringAsFixed(2)}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          /// Services Grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              _Service(icon: Icons.phone_android, label: "Airtime"),
              _Service(icon: Icons.wifi, label: "Data"),
              _Service(icon: Icons.tv, label: "Cable"),
              _Service(icon: Icons.flash_on, label: "Electricity"),
              _Service(icon: Icons.sms, label: "Bulk SMS"),
              _Service(icon: Icons.school, label: "Exam Pins"),
            ],
          )
        ],
      ),
    );
  }
}

class _Service extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Service({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(child: Icon(icon)),
        const SizedBox(height: 6),
        Text(label)
      ],
    );
  }
}
