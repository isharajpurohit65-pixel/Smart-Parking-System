import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'receipt_screen.dart';

class PaymentScreen extends StatelessWidget {
  final String slotName;
  final int hours;
  final int total;
  final String date;
  final String startTime;
  final String endTime;
  const PaymentScreen({super.key, required this.slotName, required this.hours, required this.total, required this.date,
    required this.startTime,
    required this.endTime,});

  Future<void> pay(BuildContext context, String method) async {
    Map<String, dynamic> booking = {
      'slot': slotName,
      'hours': hours,
      'total': total,
      'method': method,
      'time': DateTime.now().toString().substring(0, 16),
      'startTime': startTime,
      'date': date,
      'endTime': endTime,
      // --- YE NAYA HAI: Konse user ne book ki ---
      'userEmail': ApiService.currentUser?['email'] ?? '',
      'userName': ApiService.currentUser?['name'] ?? '',
      'vehicle': ApiService.currentUser?['vehicle'] ?? '',
      'phone': ApiService.currentUser?['phone'] ?? '',
    };

    await ApiService.addBooking(booking);
    ApiService.bookSlot(slotName);

    if (context.mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ReceiptScreen(booking: booking)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text('Pay Rs. $total', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text('For $slotName - $hours mins'),
          const SizedBox(height: 8),
          Text(
            'Time Slot: $startTime',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          const SizedBox(height: 30),
          ListTile(title: const Text('UPI - GPay / PhonePe / Paytm'), leading: const Icon(Icons.phone_android), onTap: () => pay(context, 'UPI')),
          const Divider(),
          ListTile(title: const Text('Card - Credit / Debit'), leading: const Icon(Icons.credit_card), onTap: () => pay(context, 'Card')),
          const Divider(),
          ListTile(title: const Text('Cash at Gate'), leading: const Icon(Icons.money), onTap: () => pay(context, 'Cash')),
        ]),
      ),
    );
  }
}