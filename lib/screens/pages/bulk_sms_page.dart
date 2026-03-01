import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../widget/transaction_pin_modal.dart';

class BulkSmsPage extends StatefulWidget {
  const BulkSmsPage({super.key});
  @override
  State<BulkSmsPage> createState() => _BulkSmsPageState();
}

class _BulkSmsPageState extends State<BulkSmsPage> {
  final numbersCtrl = TextEditingController();
  final messageCtrl = TextEditingController();
  final senderCtrl = TextEditingController();
  bool sending = false;

  Future<void> send() async {
    if (numbersCtrl.text.trim().isEmpty || messageCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter recipients and message')));
      return;
    }
    setState(() => sending = true);
    final res = await Api().sendBulkSms(
        numbersCsv: numbersCtrl.text.trim(),
        message: messageCtrl.text.trim(),
        sender: senderCtrl.text.trim());
    setState(() => sending = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(res.message)));
  }

  @override
  void dispose() {
    numbersCtrl.dispose();
    messageCtrl.dispose();
    senderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bulk SMS')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
              controller: senderCtrl,
              decoration:
                  const InputDecoration(labelText: 'Sender ID (optional)')),
          const SizedBox(height: 12),
          TextField(
              controller: numbersCtrl,
              decoration:
                  const InputDecoration(labelText: 'Numbers (comma separated)'),
              maxLines: 2),
          const SizedBox(height: 12),
          TextField(
              controller: messageCtrl,
              decoration: const InputDecoration(labelText: 'Message'),
              maxLines: 5),
          const SizedBox(height: 16),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: sending ? null : send,
                  child: sending
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Send'))),
        ]),
      ),
    );
  }
}
