import 'package:firebase_database/firebase_database.dart';

class ApiService {
  static final _db = FirebaseDatabase.instance.ref();

  static Map<String, Map<String, String>> users = {};
  static List<Map<String, dynamic>> myBookings = [];
  static Set<String> bookedSlots = {};
  static Map<String, String>? currentUser;

  static String _key(String email) {
    return email.replaceAll('.', '_').replaceAll('@', '_').replaceAll('#', '_').replaceAll('\$', '_').replaceAll('[', '_').replaceAll(']', '_');
  }

  static Future<void> fetchSlotsFromSensor() async {
    try {
      final snap = await _db.get();
      if (snap.exists) {
        Map data = snap.value as Map;
        bookedSlots.clear();
        if (data['slot1'] == 1 || data['slot1'] == '1') bookedSlots.add('Slot 1');
        if (data['slot2'] == 1 || data['slot2'] == '1') bookedSlots.add('Slot 2');
        if (data['slots'] is Map) {
          Map slots = data['slots'] as Map;
          slots.forEach((k, v) {
            if (v == 1 || v == '1' || v == true) bookedSlots.add(k.toString());
          });
        }
      }
    } catch (e) {
      print('fetchSlotsFromSensor error: $e');
    }
  }

  static Stream<DatabaseEvent> listenToSlots() => _db.onValue;

  static Future<bool> registerUser(Map<String, String> user) async {
    try {
      String key = _key(user['email']!);
      await _db.child('users/$key').set(user);
      users[user['email']!] = user;
      return true;
    } catch (e) {
      print('Register error: $e');
      return false;
    }
  }

  static Future<Map<String, String>?> loginUser(String email, String password) async {
    try {
      String key = _key(email);
      final snap = await _db.child('users/$key').get();
      if (snap.exists) {
        Map data = snap.value as Map;
        if (data['password'] == password) {
          Map<String, String> user = {
            'name': data['name'].toString(),
            'email': data['email'].toString(),
            'vehicle': data['vehicle'].toString(),
            'phone': data['phone'].toString(),
            'password': data['password'].toString(),
          };
          currentUser = user;
          return user;
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  static Future<void> loadAllUsers() async {
    final snap = await _db.child('users').get();
    users.clear();
    if (snap.exists) {
      Map data = snap.value as Map;
      data.forEach((key, value) {
        Map v = value as Map;
        users[v['email'].toString()] = {
          'name': v['name'].toString(),
          'email': v['email'].toString(),
          'vehicle': v['vehicle'].toString(),
          'phone': v['phone'].toString(),
          'password': v['password'].toString(),
        };
      });
    }
  }

  static Future<void> addBooking(Map<String, dynamic> booking) async {
    String id = DateTime.now().millisecondsSinceEpoch.toString();
    booking['userEmail'] = booking['userEmail'] ?? currentUser?['email'] ?? '';
    booking['userName'] = booking['userName'] ?? currentUser?['name'] ?? '';
    booking['vehicle'] = booking['vehicle'] ?? currentUser?['vehicle'] ?? '';
    booking['phone'] = booking['phone'] ?? currentUser?['phone'] ?? '';

    await _db.child('bookings/$id').set(booking);
    booking['id'] = id;
    myBookings.add(booking);
    bookedSlots.add(booking['slot']);
  }

  static Future<void> loadAllBookings() async {
    final snap = await _db.child('bookings').get();
    myBookings.clear();
    if (snap.exists) {
      Map data = snap.value as Map;
      data.forEach((key, value) {
        Map v = value as Map;
        myBookings.add({
          'id': key,
          'slot': v['slot']?.toString() ?? '',
          'hours': v['hours']?.toString() ?? '',
          'method': v['method']?.toString() ?? '',
          'time': v['time']?.toString() ?? '',
          'total': v['total']?.toString() ?? '',
          'userEmail': v['userEmail']?.toString() ?? '',
          'userName': v['userName']?.toString() ?? '',
          'vehicle': v['vehicle']?.toString() ?? '',
          'phone': v['phone']?.toString() ?? '',
          'startTime': v['startTime']?.toString() ?? '',
          'date': v['date']?.toString() ?? '',
          'endTime': v['endTime']?.toString() ?? '',
        });
        // --- ADD 1: Sirf ye 1 line add ki hai ---
        if (v['slot'] != null) bookedSlots.add(v['slot'].toString());
      });
    }
  }

  // --- ADD 2: Sirf ye naya function add kiya hai ---
  static Future<void> loadBookedSlots() async {
    await loadAllBookings();
    await fetchSlotsFromSensor();
    for (var b in myBookings) {
      if (b['slot'] != null) bookedSlots.add(b['slot'].toString());
    }
  }

  static List<Map<String, dynamic>> getMyBookings() {
    if (currentUser == null) return myBookings;
    return myBookings.where((b) => b['userEmail'] == currentUser!['email']).toList();
  }

  static Future<List<Map<String, dynamic>>> loadMyBookings() async {
    await loadAllBookings();
    return getMyBookings();
  }

  static Future<void> deleteBooking(String id, String slot) async {
    await _db.child('bookings/$id').remove();
    myBookings.removeWhere((b) => b['id'] == id);
    bookedSlots.remove(slot);
  }

  static bool isSlotBusy(String slot) => bookedSlots.contains(slot);
  static void bookSlot(String slot) => bookedSlots.add(slot);
  static void cancelSlot(String slot) => bookedSlots.remove(slot);

  // --- ADD 3: Sirf ye naya function add kiya hai - Time Slot wise BUSY ke liye ---
  static bool isSlotBusyForTime(String slot, String? timeSlot) {
    if (timeSlot == null || timeSlot.isEmpty) {
      return isSlotBusy(slot);
    }
    for (var b in myBookings) {
      if (b['slot'] == slot && b['startTime'] == timeSlot) return true;
      if (b['slot'] == slot && (b['startTime'] == null || b['startTime'] == '')) return true;
    }
    return false;
  }
}