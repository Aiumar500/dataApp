import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class DataPage extends StatefulWidget {
  const DataPage({super.key});
  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  String? network;
  String? variationId;
  final phoneCtrl = TextEditingController();
  bool loadingPlans = false;
  bool submitting = false;
  List<dynamic> plans = [];
  final networks = ['mtn', 'glo', 'airtel', '9mobile'];

  Future<void> loadPlans(String svc) async {
    setState(() {
      loadingPlans = true;
      plans = [];
      variationId = null;
    });
    final res = await Api().getVariations(svc);
    setState(() => loadingPlans = false);
    if (!mounted) return;
    if (res.success) {
      // res.data could be List or Map depending on backend
      final d = res.data;
      if (d is List)
        plans = d;
      else if (d is Map && d['variations'] is List)
        plans = d['variations'];
      else if (d is Map && d['data'] is List)
        plans = d['data'];
      else
        plans = [];
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  Future<void> purchase() async {
    if (network == null ||
        variationId == null ||
        phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select network, plan and enter phone')));
      return;
    }
    setState(() => submitting = true);
    // Some backends require amount — we try to get it from selected plan
    double amount = 0;
    final plan = plans.firstWhere((p) {
      final id = p['variation_id']?.toString() ??
          p['id']?.toString() ??
          p['id'].toString();
      return id == variationId;
    }, orElse: () => null);
    if (plan != null) {
      amount = double.tryParse(
              (plan['variation_amount'] ?? plan['price'] ?? plan['amount'] ?? 0)
                  .toString()) ??
          0;
    }

    final res = await Api().purchaseData(
      network: network!,
      variationId: variationId!,
      phone: phoneCtrl.text.trim(),
      amount: amount,
    );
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Buy Data')),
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
            onChanged: (v) {
              if (v == null) return;
              setState(() => network = v);
              loadPlans(v);
            },
          ),
          const SizedBox(height: 12),
          loadingPlans
              ? const LinearProgressIndicator()
              : DropdownButtonFormField<String>(
                  value: variationId,
                  decoration: const InputDecoration(labelText: 'Plan'),
                  items: plans.map((p) {
                    final id =
                        (p['variation_id'] ?? p['id'] ?? p['variationId'])
                            .toString();
                    final name = p['name'] ??
                        p['variation_name'] ??
                        p['product_name'] ??
                        id;
                    final price = p['variation_amount'] ?? p['price'] ?? '';
                    return DropdownMenuItem(
                        value: id, child: Text('$name - ₦$price'));
                  }).toList(),
                  onChanged: (v) => setState(() => variationId = v),
                ),
          const SizedBox(height: 12),
          TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone')),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: submitting ? null : purchase,
              child: submitting
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Text('Purchase Data'),
            ),
          )
        ]),
      ),
    );
  }
}
