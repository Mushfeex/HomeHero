import 'package:flutter/material.dart';

class PaymentRadioGroup extends StatelessWidget {
  final String groupValue;
  final ValueChanged<String> onChanged;
  const PaymentRadioGroup({super.key, required this.groupValue, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RadioListTile<String>(
          value: 'online',
          groupValue: groupValue,
          title: const Text('Online'),
          onChanged: (v) => v != null ? onChanged(v) : null,
        ),
        RadioListTile<String>(
          value: 'offline',
          groupValue: groupValue,
          title: const Text('Cash on Delivery'),
          onChanged: (v) => v != null ? onChanged(v) : null,
        ),
        RadioListTile<String>(
          value: 'credit',
          groupValue: groupValue,
          title: const Text('Credit Points'),
          onChanged: (v) => v != null ? onChanged(v) : null,
        ),
      ],
    );
  }
}
