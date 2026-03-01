import 'package:flutter/material.dart';

class PinInput extends StatelessWidget {
  final int length;
  final int filled;

  const PinInput({super.key, this.length = 4, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < filled ? Colors.blue : Colors.grey.shade300,
          ),
        );
      }),
    );
  }
}
