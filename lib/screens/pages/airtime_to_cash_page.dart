import 'package:flutter/material.dart';
import '../../services/api.dart';

class AirtimeToCashPage extends StatefulWidget {
  const AirtimeToCashPage({super.key});
  @override
  State<AirtimeToCashPage> createState() => _ATCState();
}

class _ATCState extends State<AirtimeToCashPage> {
  String? network;
  final amountCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  bool submitting = false;
  final networks = ['mtn', 'glo', 'airtel', '9mobile'];

  Future<void> submit() async {
    if (network == null ||
        amountCtrl.text.trim().isEmpty ||
        phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }
    setState(() => submitting = true);
    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
    final res = await Api().airtimeToCash(
        network: network!, phone: phoneCtrl.text.trim(), amount: amount);
    setState(() => submitting = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(res.message)));
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Airtime to Cash')),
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
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: 'Amount (NGN)'),
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Sender Phone'),
              keyboardType: TextInputType.phone),
          const SizedBox(height: 20),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: submitting ? null : submit,
                  child: submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Submit Request'))),
        ]),
      ),
    );
  }
}
