import 'package:flutter/material.dart';
import 'navigation_screen.dart';

class ReceiptScreen extends StatelessWidget {
  final Map<String, dynamic> booking;
  const ReceiptScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.check_circle, size: 80, color: Colors.green),
          const SizedBox(height: 10),
          const Text('Payment Successful', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text('Slot: ${booking['slot']}', style: const TextStyle(fontSize: 18)),
          // CHANGED: Hour(s) -> mins
          Text('Duration: ${booking['hours']} mins', style: const TextStyle(fontSize: 18)),
          Text('Method: ${booking['method']}', style: const TextStyle(fontSize: 18)),
          Text('Amount: Rs. ${booking['total']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          // CHANGED: Time -> Time Slot
          Text('Time Slot: ${booking['startTime'] ?? booking['time']}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const NavigationScreen()), (route) => false),
              child: const Text('Back to Home'),
            ),
          ),
        ]),
      ),
    );
  }
}