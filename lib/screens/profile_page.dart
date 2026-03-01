import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final User user;

  const ProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user.name),
            subtitle: Text(user.phone),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text("Enable Biometrics"),
            value: user.biometricsEnabled,
            onChanged: (_) {
              // Hook biometrics toggle API
            },
          ),
          ListTile(
            title: const Text("Transaction PIN"),
            subtitle: Text(user.hasTransactionPin
                ? "Change PIN"
                : "Create Transaction PIN"),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Open Create/Change PIN modal
            },
          ),
          const Divider(),
          ListTile(
            title: const Text("Logout"),
            leading: const Icon(Icons.logout, color: Colors.red),
            onTap: () async {
              await Api().logout(); // must exist in api.dart
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
