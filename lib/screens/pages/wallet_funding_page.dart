import 'package:flutter/material.dart';
import '../../services/api.dart';

class WalletFundingPage extends StatefulWidget {
  const WalletFundingPage({super.key});

  @override
  State<WalletFundingPage> createState() => _WalletFundingPageState();
}

class _WalletFundingPageState extends State<WalletFundingPage> {
  final _amountController = TextEditingController();
  bool _loading = false;

  Future<void> _fundWallet() async {
    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      _showMessage('Enter a valid amount');
      return;
    }

    setState(() => _loading = true);

    final response = await Api().fundWallet(amount: amount);

    setState(() => _loading = false);

    if (!mounted) return;

    if (response.success) {
      _showMessage(
        response.message.isNotEmpty
            ? response.message
            : 'Wallet funding initiated successfully',
      );
      _amountController.clear();
    } else {
      _showMessage(response.message.isNotEmpty
          ? response.message
          : 'Wallet funding failed');
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fund Wallet'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (₦)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _loading ? null : _fundWallet,
                child: _loading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : const Text('Proceed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
