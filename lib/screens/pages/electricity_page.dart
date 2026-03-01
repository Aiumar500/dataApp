import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class ElectricityPage extends StatefulWidget {
  const ElectricityPage({super.key});
  @override
  State<ElectricityPage> createState() => _ElectricityPageState();
}

class _ElectricityPageState extends State<ElectricityPage> {
  String? disco;
  final meterCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  bool verifying = false;
  bool buying = false;
  final discos = ['ikedc', 'ekedc', 'kedco', 'abuja', 'enugu'];

  Future<void> verify() async {
    if (disco == null || meterCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select disco and enter meter')));
      return;
    }
    setState(() => verifying = true);
    final res = await Api().verifyCustomer(
        payload: {'meter_no': meterCtrl.text.trim(), 'service_id': disco});
    setState(() => verifying = false);
    if (!mounted) return;
    if (res.success) {
      showDialog(
          context: context,
          builder: (_) =>
              AlertDialog(
                  title: const Text('Verified'),
                  content:
                      Text('Customer: ${res.data['customer'] ?? res.data}'),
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

  Future<void> purchase() async {
    if (disco == null ||
        meterCtrl.text.trim().isEmpty ||
        amountCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Fill all fields')));
      return;
    }
    setState(() => buying = true);
    final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
    final res = await Api().purchaseElectricity(
        disco: disco!, meter: meterCtrl.text.trim(), amount: amount);
    setState(() => buying = false);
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
    meterCtrl.dispose();
    amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Electricity')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          DropdownButtonFormField<String>(
            value: disco,
            decoration: const InputDecoration(labelText: 'Disco'),
            items: discos
                .map((d) =>
                    DropdownMenuItem(value: d, child: Text(d.toUpperCase())))
                .toList(),
            onChanged: (v) => setState(() => disco = v),
          ),
          const SizedBox(height: 12),
          TextField(
              controller: meterCtrl,
              decoration: const InputDecoration(labelText: 'Meter Number')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: amountCtrl,
                    decoration: const InputDecoration(labelText: 'Amount'),
                    keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            ElevatedButton(
                onPressed: verifying ? null : verify,
                child: verifying
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Verify')),
          ]),
          const SizedBox(height: 16),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: buying ? null : purchase,
                  child: buying
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Purchase Token')))
        ]),
      ),
    );
  }
}
