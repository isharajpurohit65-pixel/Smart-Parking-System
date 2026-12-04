import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> bookings = [];

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    await ApiService.loadAllBookings();
    if (mounted) {
      setState(() {
        bookings = ApiService.getMyBookings();
        isLoading = false;
      });
    }
  }

  Future<void> openGoogleMaps() async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=Nexus+Ahmedabad+One+Vastrapur+Ahmedabad&travelmode=driving',
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not open Maps';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookings.isEmpty) {
      return const Center(
        child: Text('No bookings yet', style: TextStyle(fontSize: 18)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        var booking = bookings[index];

        // Purani booking me naam nahi hoga toh current user ka naam dikhao
        String userName = (booking['userName'] ?? '').toString().isNotEmpty
            ? booking['userName'].toString()
            : (ApiService.currentUser?['name'] ?? 'You');
        String userEmail = (booking['userEmail'] ?? '').toString().isNotEmpty
            ? booking['userEmail'].toString()
            : (ApiService.currentUser?['email'] ?? '');
        String vehicle = (booking['vehicle'] ?? '').toString().isNotEmpty
            ? booking['vehicle'].toString()
            : (ApiService.currentUser?['vehicle'] ?? '');
        String phone = (booking['phone'] ?? '').toString();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              // --- KONSA USER - YE NAYA HAI ---
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booked by: $userName',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(userEmail, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          if (vehicle.isNotEmpty)
                            Text('Vehicle: $vehicle', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          if (phone.isNotEmpty)
                            Text('Phone: $phone', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.local_parking, color: Colors.blue),
                title: Text('${booking['slot']} - ${booking['hours']} Hour(s)'),
                subtitle: Text('${booking['method']} | ${booking['time']}'),
                trailing: Text(
                  'Rs. ${booking['total']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Nexus Ahmedabad One, Vastrapur - Basement Parking',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 14, color: Colors.grey),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Maps will navigate to Mall gate, your slot is inside',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: openGoogleMaps,
                    icon: const Icon(Icons.navigation),
                    label: const Text('Navigate to Parking'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}