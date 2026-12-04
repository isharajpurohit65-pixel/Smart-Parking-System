import 'package:flutter/material.dart';

class SlotCard extends StatelessWidget {
  final String slotName;
  final String status;
  final VoidCallback onBook;
  const SlotCard({super.key, required this.slotName, required this.status, required this.onBook});

  @override
  Widget build(BuildContext context) {
    bool isFree = status == "FREE";
    return Card(
      child: ListTile(
        leading: Icon(Icons.local_parking, color: isFree ? Colors.green : Colors.red),
        title: Text(slotName),
        subtitle: Text(status),
        trailing: ElevatedButton(onPressed: isFree ? onBook : null, child: const Text('Book')),
      ),
    );
  }
}