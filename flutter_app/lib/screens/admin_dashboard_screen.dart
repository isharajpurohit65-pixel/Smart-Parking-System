import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // --- ADD 1: Sirf ye 1 line add ki hai - realtime ke liye ---
  StreamSubscription? _sub;

  // --- ADD 2: Sirf ye initState + dispose add kiya hai, baaki kuch change nahi ---
  @override
  void initState() {
    super.initState();
    // Pehli baar data load karo
    ApiService.loadAllBookings().then((_) { if (mounted) setState(() {}); });
    ApiService.loadAllUsers().then((_) { if (mounted) setState(() {}); });

    // Realtime: Firebase me kuch bhi badle -> admin apne aap update
    _sub = ApiService.listenToSlots().listen((_) async {
      await ApiService.loadAllBookings();
      await ApiService.loadAllUsers();
      // Sensor wale slots bhi wapas add karo
      for (var b in ApiService.myBookings) {
        if (b['slot'] != null) ApiService.bookedSlots.add(b['slot'].toString());
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void logout() {
    ApiService.currentUser = null;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    // Admin ko SABKI bookings dikhengi
    final allBookings = ApiService.myBookings;
    final allUsers = ApiService.users;

    int totalSlots = 2;
    int bookedCount = ApiService.bookedSlots.length;
    int availableCount = totalSlots - bookedCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- TOP CARDS ---
            Row(
              children: [
                Expanded(child: _buildCard('Total Slots', '$totalSlots', Colors.blue)),
                const SizedBox(width: 10),
                Expanded(child: _buildCard('Booked', '$bookedCount', Colors.red)),
                const SizedBox(width: 10),
                Expanded(child: _buildCard('Available', '$availableCount', Colors.green)),
              ],
            ),
            const SizedBox(height: 20),

            // --- SLOTS STATUS ---
            const Text('Slots Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: Icon(
                  ApiService.isSlotBusy('Slot 1') ? Icons.directions_car : Icons.local_parking,
                  color: ApiService.isSlotBusy('Slot 1') ? Colors.red : Colors.green,
                ),
                title: const Text('Slot 1'),
                trailing: Text(
                  ApiService.isSlotBusy('Slot 1') ? 'BUSY' : 'OPEN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ApiService.isSlotBusy('Slot 1') ? Colors.red : Colors.green,
                  ),
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(
                  ApiService.isSlotBusy('Slot 2') ? Icons.directions_car : Icons.local_parking,
                  color: ApiService.isSlotBusy('Slot 2') ? Colors.red : Colors.green,
                ),
                title: const Text('Slot 2'),
                trailing: Text(
                  ApiService.isSlotBusy('Slot 2') ? 'BUSY' : 'OPEN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ApiService.isSlotBusy('Slot 2') ? Colors.red : Colors.green,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // --- ALL USERS ---
            Text('Registered Users (${allUsers.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (allUsers.isEmpty)
              const Text('No users yet')
            else
              ...allUsers.entries.map((e) {
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(e.value['name'] ?? e.key),
                    subtitle: Text('${e.key} | Vehicle: ${e.value['vehicle'] ?? '-'}'),
                  ),
                );
              }),
            const SizedBox(height: 20),

            // --- ALL BOOKINGS ---
            Text('All Bookings (${allBookings.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (allBookings.isEmpty)
              const Text('No bookings yet')
            else
              ...allBookings.map((booking) {
                return Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.receipt, color: Colors.orange),
                    title: Text('${booking['slot']} - ${booking['hours']} Hour(s)'),
                    subtitle: Text(
                      'User: ${booking['userEmail'] ?? 'Unknown'}\n${booking['method']} | ${booking['time']} | Rs. ${booking['total']}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          ApiService.myBookings.remove(booking);
                          ApiService.cancelSlot(booking['slot']);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Booking cancelled by Admin')),
                        );
                      },
                    ),
                  ),
                );
              }),

            const SizedBox(height: 30),
            // --- BOTTOM LOGOUT BUTTON BHI ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}