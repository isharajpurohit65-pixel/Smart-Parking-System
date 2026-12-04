import serial
import firebase_admin
from firebase_admin import credentials, db
import re
import time

cred = credentials.Certificate("serviceAccountKey.json")
firebase_admin.initialize_app(cred, {
    'databaseURL': 'https://smart-parking-bdc1a-default-rtdb.firebaseio.com/'
})
print("Firebase connected!")

ser = serial.Serial('COM3', 9600, timeout=1)
time.sleep(2)
print("Connected to COM3")

while True:
    try:
        line = ser.readline().decode('utf-8', errors='ignore').strip()
        if not line:
            continue
        print(f"Arduino: {line}")

        # Parse S1:0,S2:0,GATE:0,FREE:2
        m = re.search(r'S1:(\d+).*?S2:(\d+).*?GATE:(\d+).*?FREE:(\d+)', line)
        if m:
            s1, s2, gate, free = map(int, m.groups())
            data = {
                "slot1": s1,
                "slot2": s2,
                "gate": gate,
                "free": free,
                "slots": {
                    "slot1": s1,
                    "slot2": s2
                }
            }
            db.reference('/').set(data)
            print(f" -> Sent to Firebase: {data}")
    except Exception as e:
        print("Error:", e)
        time.sleep(1)