import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'payment_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedTimeSlot;
  int selectedDuration = 30;
  String? selectedSlot;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // --- ADD 1: Sirf ye 1 line add ki hai ---
    ApiService.loadBookedSlots().then((_) { if (mounted) setState(() {}); });
    // Fetch sensor status from bridge.py every 2 seconds
    _timer = Timer.periodic(const Duration(seconds: 2), (_) async {
      await ApiService.fetchSlotsFromSensor();
      // --- ADD 2: Sirf ye 3 line add ki hai, sensor clear kar deta hai isliye wapas add kiya ---
      for (var b in ApiService.myBookings) {
        if (b['slot'] != null) ApiService.bookedSlots.add(b['slot'].toString());
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<String> timeSlots = [
    '09:00 AM - 10:00 AM',
    '10:00 AM - 11:00 AM',
    '11:00 AM - 12:00 PM',
    '12:00 PM - 01:00 PM',
    '01:00 PM - 02:00 PM',
    '02:00 PM - 03:00 PM',
    '03:00 PM - 04:00 PM',
    '04:00 PM - 05:00 PM',
    '05:00 PM - 06:00 PM',
    '06:00 PM - 07:00 PM',
  ];

  int get fee {
    if (selectedDuration == 30) return 40;
    if (selectedDuration == 45) return 60;
    return 80;
  }

  void bookNow() {
    if (selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Time Slot')),
      );
      return;
    }
    if (selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Parking Slot')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          slotName: selectedSlot!,
          hours: selectedDuration,
          total: fee,
          date: 'Today',
          startTime: selectedTimeSlot!,
          endTime: '$selectedDuration mins',
        ),
      ),
    ).then((_) {
      setState(() {});
    });
  }

  // Logout function - signs out from Firebase and goes to Login screen
  Future<void> handleLogout() async {
    await FirebaseAuth.instance.signOut();
    ApiService.currentUser = null;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    var user = ApiService.currentUser;
    // --- CHANGE 1: Sirf ye 1 line badli hai - Time Slot wise ---
    int openCount =
        ['Slot 1', 'Slot 2'].where((s) => !ApiService.isSlotBusyForTime(s, selectedTimeSlot)).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_parking,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Smart Parking',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('Welcome, ${user?['name'] ?? 'User'}',
                        style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.calendar_month, color: Colors.blue),
              ),
              ElevatedButton.icon(
                onPressed: handleLogout,
                icon: const Icon(Icons.logout, size: 16),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Information',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Name',
                              style: TextStyle(color: Colors.grey)),
                          Text(user?['name'] ?? '-',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Vehicle Number',
                              style: TextStyle(color: Colors.grey)),
                          Text(user?['vehicle'] ?? '-',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Phone',
                              style: TextStyle(color: Colors.grey)),
                          Text('+91 ${user?['phone'] ?? '-'}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.location_on, color: Colors.blue),
                    SizedBox(width: 6),
                    Text('Book Parking Slot',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 16),
                  const Row(children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.blue),
                    SizedBox(width: 6),
                    Text('Select Time Slot (IST)',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedTimeSlot,
                    hint: const Text('Select a time slot'),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: timeSlots
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedTimeSlot = v),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Icon(Icons.access_time, size: 18, color: Colors.blue),
                    const SizedBox(width: 6),
                    const Text('Select Duration',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('Fee: Rs.$fee',
                        style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ]),
                  const SizedBox(height: 10),
                  Row(
                    children: [30, 45, 60].map((d) {
                      bool isSel = selectedDuration == d;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => selectedDuration = d),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSel
                                    ? Colors.blue
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color: isSel ? Colors.blue.shade50 : Colors.white,
                            ),
                            child: Center(
                              child: Text(
                                '$d mins',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSel ? Colors.blue : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Available Parking Slots ($openCount/2)',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 2,
                    itemBuilder: (context, index) {
                      String slotNum = '${index + 1}';
                      String slotName = 'Slot $slotNum';
                      // --- CHANGE 2: Sirf ye 1 line badli hai - Time Slot wise ---
                      bool isOpen = !ApiService.isSlotBusyForTime(slotName, selectedTimeSlot);
                      bool isSel = selectedSlot == slotName;
                      return GestureDetector(
                        onTap: isOpen
                            ? () => setState(() => selectedSlot = slotName)
                            : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSel
                                ? Colors.blue
                                : (isOpen
                                    ? Colors.green.shade50
                                    : Colors.grey.shade200),
                            border: Border.all(
                              color: isSel
                                  ? Colors.blue
                                  : (isOpen
                                      ? Colors.green
                                      : Colors.grey.shade300),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                slotNum,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isSel
                                      ? Colors.white
                                      : (isOpen
                                          ? Colors.green.shade800
                                          : Colors.grey),
                                ),
                              ),
                              Text(
                                isOpen ? 'P OPEN' : 'BUSY',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isSel
                                      ? Colors.white
                                      : (isOpen
                                          ? Colors.green.shade800
                                          : Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: bookNow,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Book Slot ${selectedSlot ?? ''} - Rs.$fee',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}