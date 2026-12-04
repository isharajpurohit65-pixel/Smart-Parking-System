
# 🅿️ Smart Parking System

A smart parking solution for real-time parking slot monitoring and management. Users can view available slots, book a slot, and get instant confirmation - no more wasting time searching for parking.

## ✨ Features
- Real-time Parking Slot Monitoring
- Sensor-based Parking Detection
- View Available / Occupied Slots Live
- Parking Slot Booking & Confirmation
- Centralized Database to Manage All Slots
- Vehicle Management
- User-friendly Mobile App Interface

## 🛠️ Tech Stack
- **Frontend (Mobile App):** Flutter, Dart
- **Backend:** Node.js, Express.js
- **Database:** MongoDB
- **Hardware / IoT:** IR / Ultrasonic Sensors for Slot Detection

## ⚙️ How It Works
1. Sensors installed in each parking slot detect if a vehicle is parked or not
2. Sensor data is sent to the centralized MongoDB database via Node.js API
3. Flutter App fetches live data and shows Available / Occupied slots in real-time
4. User selects an available slot, books it and gets confirmation instantly
5. On arrival, slot is marked as occupied

## 📂 Project Structure
- lib/ - Flutter App Screens (Dart)
- backend/ - Node.js API (Express + MongoDB)
- models/ - Parking Slot & Booking Models
- sensors/ - Sensor Integration Code

## 👩‍💻 Developed By
Isha Rajpurohit
