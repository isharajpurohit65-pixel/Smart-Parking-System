import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'navigation_screen.dart';
import 'admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final vehicleC = TextEditingController();
  final phoneC = TextEditingController();
  final passC = TextEditingController();
  final confirmPassC = TextEditingController();
  bool isLogin = true;

  void submit() async {
    if (isLogin) {
      // LOGIN
      if (emailC.text.isEmpty || passC.text.isEmpty) {
        showMsg('Please enter Email and Password');
        return;
      }

      // --- ADMIN LOGIN ---
      if (emailC.text.trim() == 'admin@gmail.com' && passC.text.trim() == 'admin123') {
        ApiService.currentUser = {
          'name': 'Admin',
          'email': 'admin@gmail.com',
          'vehicle': '-',
          'phone': '-',
          'password': 'admin123',
        };
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
        return;
      }

      // --- FIREBASE LOGIN ---
      var user = await ApiService.loginUser(emailC.text.trim(), passC.text.trim());
      if (user != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const NavigationScreen()));
      } else {
        showMsg('Wrong Email / Password. Please Register first.');
      }
    } else {
      // REGISTER
      if (nameC.text.isEmpty || emailC.text.isEmpty || vehicleC.text.isEmpty || phoneC.text.isEmpty || passC.text.isEmpty || confirmPassC.text.isEmpty) {
        showMsg('Please fill all fields');
        return;
      }
      if (passC.text != confirmPassC.text) {
        showMsg('Password and Confirm Password do not match');
        return;
      }
      if (phoneC.text.length != 10) {
        showMsg('Please enter valid 10 digit Phone Number');
        return;
      }

      // --- FIREBASE REGISTER ---
      bool ok = await ApiService.registerUser({
        'name': nameC.text.trim(),
        'email': emailC.text.trim(),
        'vehicle': vehicleC.text.trim(),
        'phone': phoneC.text.trim(),
        'password': passC.text.trim(),
      });

      if (ok) {
        showMsg('Registration successful. Please Login.');
        clearFields();
        setState(() => isLogin = true);
      } else {
        showMsg('Registration failed, try again');
      }
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void clearFields() {
    nameC.clear();
    emailC.clear();
    vehicleC.clear();
    phoneC.clear();
    passC.clear();
    confirmPassC.clear();
  }

  Widget myField(TextEditingController controller, String label, IconData icon, {bool isPassword = false, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const SizedBox(height: 50),
          const Icon(Icons.local_parking, size: 80, color: Colors.blue),
          const Text('Smart Parking', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(isLogin ? 'Welcome Back' : 'Create Account', style: const TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 30),

          if (!isLogin) ...[
            myField(nameC, 'Full Name', Icons.person),
            myField(emailC, 'Email', Icons.email, type: TextInputType.emailAddress),
            myField(vehicleC, 'Vehicle Number', Icons.directions_car),
            myField(phoneC, 'Phone Number', Icons.phone, type: TextInputType.phone),
            myField(passC, 'Password', Icons.lock, isPassword: true),
            myField(confirmPassC, 'Confirm Password', Icons.lock_outline, isPassword: true),
          ],

          if (isLogin) ...[
            myField(emailC, 'Email', Icons.email, type: TextInputType.emailAddress),
            myField(passC, 'Password', Icons.lock, isPassword: true),
          ],

          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: submit,
              child: Text(isLogin ? 'LOGIN' : 'REGISTER', style: const TextStyle(fontSize: 16)),
            ),
          ),
          TextButton(
            onPressed: () {
              clearFields();
              setState(() => isLogin = !isLogin);
            },
            child: Text(isLogin ? "New user? Register" : "Already have an account? Login"),
          ),
        ]),
      ),
    );
  }
}