import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class EpinsPage extends StatefulWidget {
  const EpinsPage({super.key});
  @override
  State<EpinsPage> createState() => _EpinsPageState();
}

class _EpinsPageState extends State<EpinsPage> {
  String? service;
  final qtyCtrl = TextEditingController(text: '1');
  bool submitting = false;
  final services = ['waec', 'neco', 'nabteb', 'jamb'];

  Future<void> buy() async {
    if (service == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select exam service')));
      return;
    }
    final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
    setState(() => submitting = true);
    final res = await Api().purchaseEpins(
        serviceId: service!,
        quantity: qty,
        amount: 0); // amount optional if backend infers from service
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
    qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Exam PINs')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          DropdownButtonFormField<String>(
            value: service,
            decoration: const InputDecoration(labelText: 'Service'),
            items: services
                .map((s) =>
                    DropdownMenuItem(value: s, child: Text(s.toUpperCase())))
                .toList(),
            onChanged: (v) => setState(() => service = v),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity')),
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
                      : const Text('Buy PINs'))),
        ]),
      ),
    );
  }
}
