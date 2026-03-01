import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class CablePage extends StatefulWidget {
  const CablePage({super.key});
  @override
  State<CablePage> createState() => _CablePageState();
}

class _CablePageState extends State<CablePage> {
  String? provider;
  String? bouquetId;
  final smartcardCtrl = TextEditingController();
  bool loadingPlans = false;
  bool submitting = false;
  List<dynamic> bouquets = [];
  final providers = ['dstv', 'gotv', 'startimes'];

  Future<void> loadBouquets(String svc) async {
    setState(() => loadingPlans = true);
    final res = await Api().getVariations(svc);
    setState(() => loadingPlans = false);
    if (!mounted) return;
    if (res.success) {
      final d = res.data;
      if (d is List)
        bouquets = d;
      else if (d is Map && d['variations'] is List)
        bouquets = d['variations'];
      else
        bouquets = [];
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  Future<void> subscribe() async {
    if (provider == null ||
        bouquetId == null ||
        smartcardCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    setState(() => submitting = true);
    // attempt to derive amount from bouquet if present
    double amount = 0;
    final plan = bouquets.firstWhere((b) {
      final id = (b['variation_id'] ?? b['id']).toString();
      return id == bouquetId;
    }, orElse: () => null);
    if (plan != null)
      amount = double.tryParse(
              (plan['variation_amount'] ?? plan['price'] ?? 0).toString()) ??
          0;
    final res = await Api().purchaseCable(
        provider: provider!,
        planId: bouquetId!,
        smartcard: smartcardCtrl.text.trim(),
        amount: amount);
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
    smartcardCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cable Subscription')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          DropdownButtonFormField<String>(
            value: provider,
            decoration: const InputDecoration(labelText: 'Provider'),
            items: providers
                .map((p) =>
                    DropdownMenuItem(value: p, child: Text(p.toUpperCase())))
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() => provider = v);
              loadBouquets(v);
            },
          ),
          const SizedBox(height: 12),
          loadingPlans
              ? const LinearProgressIndicator()
              : DropdownButtonFormField<String>(
                  value: bouquetId,
                  decoration: const InputDecoration(labelText: 'Bouquet'),
                  items: bouquets.map((b) {
                    final id = (b['variation_id'] ?? b['id'] ?? '').toString();
                    final name = b['name'] ?? b['variation_name'] ?? '';
                    final price = b['variation_amount'] ?? b['price'] ?? '';
                    return DropdownMenuItem(
                        value: id, child: Text('$name - ₦$price'));
                  }).toList(),
                  onChanged: (v) => setState(() => bouquetId = v),
                ),
          const SizedBox(height: 12),
          TextField(
              controller: smartcardCtrl,
              decoration: const InputDecoration(
                  labelText: 'Smartcard/Smartcard Number')),
          const SizedBox(height: 20),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: submitting ? null : subscribe,
                  child: submitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Pay'))),
        ]),
      ),
    );
  }
}
