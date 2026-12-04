import 'package:flutter/material.dart';
import 'payment_screen.dart';

class BookSlotScreen extends StatefulWidget {
  final String slotName;
  const BookSlotScreen({super.key, required this.slotName});
  @override
  State<BookSlotScreen> createState() => _BookSlotScreenState();
}

class _BookSlotScreenState extends State<BookSlotScreen> {
  int hours = 1;
  int pricePerHour = 50;

  @override
  Widget build(BuildContext context) {
    int total = hours * pricePerHour;
    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.slotName}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text(widget.slotName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () { if (hours > 1) setState(() => hours--); }, icon: const Icon(Icons.remove_circle)),
            Text('$hours Hour', style: const TextStyle(fontSize: 20)),
            IconButton(onPressed: () => setState(() => hours++), icon: const Icon(Icons.add_circle)),
          ]),
          const SizedBox(height: 10),
          const Text('Price: Rs. 50 / Hour'),
          Text('Total: Rs. $total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(slotName: widget.slotName, hours: hours, total: total,date: 'Today',
  startTime: '10:00 AM',
  endTime: '11:00 AM',))),
              child: const Text('Proceed to Payment'),
            ),
          ),
        ]),
      ),
    );
  }
}