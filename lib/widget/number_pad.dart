import 'package:flutter/material.dart';

class NumberPad extends StatelessWidget {
  final Function(String) onTap;
  final VoidCallback onDelete;

  const NumberPad({super.key, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final numbers = ['1','2','3','4','5','6','7','8','9','','0','⌫'];

    return GridView.builder(
      shrinkWrap: true,
      itemCount: numbers.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
      ),
      itemBuilder: (_, i) {
        final text = numbers[i];
        if (text == '') return const SizedBox();

        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
          ),
          onPressed: () {
            if (text == '⌫') {
              onDelete();
            } else {
              onTap(text);
            }
          },
          child: Text(text, style: const TextStyle(fontSize: 22)),
        );
      },
    );
  }
}
