import 'package:flutter/material.dart';
import '../../widget/pin_input.dart';
import '../../widget/number_pad.dart';
import '../../services/api.dart';

class ChangePinPage extends StatefulWidget {
  const ChangePinPage({super.key});

  @override
  State<ChangePinPage> createState() => _ChangePinPageState();
}

class _ChangePinPageState extends State<ChangePinPage> {
  String oldPin = '';
  String newPin = '';
  String confirmPin = '';
  int step = 1;
  bool loading = false;

  void addPin(String v) {
    if (step == 1 && oldPin.length < 4) {
      setState(() => oldPin += v);
      if (oldPin.length == 4) setState(() => step = 2);
    } else if (step == 2 && newPin.length < 4) {
      setState(() => newPin += v);
      if (newPin.length == 4) setState(() => step = 3);
    } else if (step == 3 && confirmPin.length < 4) {
      setState(() => confirmPin += v);
      if (confirmPin.length == 4) submit();
    }
  }

  void removePin() {
    setState(() {
      if (step == 1 && oldPin.isNotEmpty) {
        oldPin = oldPin.substring(0, oldPin.length - 1);
      } else if (step == 2 && newPin.isNotEmpty) {
        newPin = newPin.substring(0, newPin.length - 1);
      } else if (step == 3 && confirmPin.isNotEmpty) {
        confirmPin = confirmPin.substring(0, confirmPin.length - 1);
      }
    });
  }

  Future<void> submit() async {
    if (newPin != confirmPin) {
      _error('PINs do not match');
      setState(() {
        step = 2;
        newPin = '';
        confirmPin = '';
      });
      return;
    }

    setState(() => loading = true);

    final res = await Api().changePin(
      oldPin: oldPin,
      newPin: newPin,
    );

    setState(() => loading = false);

    if (!mounted) return;

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN updated successfully')));
      Navigator.pop(context);
    } else {
      _error(res.message);
      setState(() {
        step = 1;
        oldPin = '';
        newPin = '';
        confirmPin = '';
      });
    }
  }

  void _error(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    String title = step == 1
        ? 'Enter Old PIN'
        : step == 2
            ? 'Enter New PIN'
            : 'Confirm New PIN';

    int filled = step == 1
        ? oldPin.length
        : step == 2
            ? newPin.length
            : confirmPin.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Change Transaction PIN')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          PinInput(filled: filled),
          const SizedBox(height: 30),
          if (loading) const CircularProgressIndicator(),
          Expanded(
            child: NumberPad(
              onTap: addPin,
              onDelete: removePin,
            ),
          ),
        ],
      ),
    );
  }
}
