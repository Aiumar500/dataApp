import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class AirtimePage extends StatefulWidget {
  const AirtimePage({super.key});
  @override
  State<AirtimePage> createState() => _AirtimePageState();
}

class _AirtimePageState extends State<AirtimePage> {
  String? network;
  final phoneCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  bool submitting = false;
  final networks = ['mtn', 'glo', 'airtel', '9mobile'];

  Future<void> buy() async {
    if (network == null ||
        phoneCtrl.text.trim().isEmpty ||
        amountCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }
    setState(() => submitting = true);
    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
    final res = await Api().purchaseAirtime(
        network: network!, phone: phoneCtrl.text.trim(), amount: amount);
    setState(() => submitting = false);
    if (!mounted) return;
    if (res.success) {
      showDialog(
          context: context,
          builder: (_) => AlertDialog(
                  title: const Text('Success'),
                  content: Text(res.message),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'))
                  ]));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  @override
  void dispose() {
    phoneCtrl.dispose();
    amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Airtime')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          DropdownButtonFormField<String>(
            value: network,
            decoration: const InputDecoration(labelText: 'Network'),
            items: networks
                .map((n) =>
                    DropdownMenuItem(value: n, child: Text(n.toUpperCase())))
                .toList(),
            onChanged: (v) => setState(() => network = v),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Recipient Phone'),
              keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          TextField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount (NGN)'),
              keyboardType: TextInputType.number),
          const SizedBox(height: 20),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: submitting ? null : buy,
                  child: submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Send Airtime'))),
        ]),
      ),
    );
  }
}
