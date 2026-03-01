import 'package:flutter/material.dart';
import 'pin_input.dart';
import 'number_pad.dart';

class TransactionPinModal extends StatefulWidget {
  final Function(String pin) onConfirmed;

  const TransactionPinModal({super.key, required this.onConfirmed});

  @override
  State<TransactionPinModal> createState() => _TransactionPinModalState();
}

class _TransactionPinModalState extends State<TransactionPinModal> {
  String pin = '';

  void addPin(String v) {
    if (pin.length < 4) {
      setState(() => pin += v);
      if (pin.length == 4) {
        Navigator.pop(context);
        widget.onConfirmed(pin);
      }
    }
  }

  void removePin() {
    if (pin.isNotEmpty) {
      setState(() => pin = pin.substring(0, pin.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 420,
        child: Column(
          children: [
            const Text(
              'Confirm Transaction PIN',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            PinInput(filled: pin.length),
            const SizedBox(height: 20),
            Expanded(
              child: NumberPad(
                onTap: addPin,
                onDelete: removePin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
