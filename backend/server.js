const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const { SerialPort } = require('serialport');
const { ReadlineParser } = require('@serialport/parser-readline');

const app = express();
app.use(cors());
app.use(express.json());
const server = http.createServer(app);
const io = new Server(server, { cors: { origin: "*" } });

// 1. Local MongoDB Connection
mongoose.connect('mongodb://127.0.0.1:27017/smart_parking')
  .then(() => console.log('MongoDB Connected'))
  .catch(e => console.log('MongoDB not running, continuing without DB:', e.message));

// 2. Live Slot Status - 0 = Free, 1 = Occupied
let live = { slot1: 0, slot2: 0, gate: 0, free: 2 };

// 3. Arduino USB Connection - Auto Detect Port
let arduinoPort = null;
async function connectArduino() {
  try {
    const ports = await SerialPort.list();
    console.log('Available Ports:', ports.map(p => p.path));
    const found = ports.find(p => p.path.includes('COM') || p.path.includes('ttyUSB') || p.path.includes('ttyACM'));
    if (!found) {
      console.log('Arduino not found, retrying in 5 sec...');
      setTimeout(connectArduino, 5000);
      return;
    }
    arduinoPort = new SerialPort({ path: found.path, baudRate: 9600 });
    const parser = arduinoPort.pipe(new ReadlineParser({ delimiter: '\n' }));
    parser.on('data', (line) => {
      console.log('Data from Arduino:', line.trim());
      // Expected Format: S1:0,S2:1,GATE:0,FREE:1
      const m = line.match(/S1:(\d),S2:(\d),GATE:(\d),FREE:(\d)/);
      if (m) {
        live = { slot1: Number(m[1]), slot2: Number(m[2]), gate: Number(m[3]), free: Number(m[4]) };
        io.emit('live', live); // Send live update to App
      }
    });
    console.log('Arduino Connected', found.path);
  } catch (e) {
    console.log('Arduino Error:', e.message);
  }
}
connectArduino();

// 4. API - App will fetch from here
app.get('/api/live', (req, res) => res.json(live));
app.get('/api/slots', (req, res) => res.json([
  { id: 1, occupied: live.slot1 === 1 },
  { id: 2, occupied: live.slot2 === 1 }
]));

server.listen(5000, () => console.log('Backend Running - http://localhost:5000'));