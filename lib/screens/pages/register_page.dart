import 'package:flutter/material.dart';
import '../../services/auth_storage.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pin = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(key: _form, child: Column(children: [
          TextFormField(controller: _username, decoration: const InputDecoration(labelText: 'Username'), validator: (v) => v==null||v.isEmpty? 'required':null),
          TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => v==null||v.isEmpty? 'required':null),
          TextFormField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone'), validator: (v) => v==null||v.isEmpty? 'required':null),
          TextFormField(controller: _pin, decoration: const InputDecoration(labelText: 'PIN (4 digits)'), keyboardType: TextInputType.number, obscureText: true, maxLength:4, validator: (v)=> v==null||v.length<4? 'enter 4 digits':null),
          const SizedBox(height:12),
          ElevatedButton(onPressed: () async {
            if (!_form.currentState!.validate()) return;
            await AuthStorage.savePin(_pin.text);
            await AuthStorage.setBiometricEnabled(true);
            Navigator.pop(context);
          }, child: const Text('Register & Enable Biometrics'))
        ])),
      ),
    );
  }
}
