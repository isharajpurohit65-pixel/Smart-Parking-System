import React, { useState, useEffect } from 'react';
import './app.css';

function App() {
  const [page, setPage] = useState('login');
  const [slots, setSlots] = useState({ 1: { status: 'FREE' }, 2: { status: 'FREE' } });
  const [selectedSlot, setSelectedSlot] = useState(null);
  const [form, setForm] = useState({ name: '', vehicle: '', date: '', time: '', duration: '1 Hour' });
  const [bookingId, setBookingId] = useState('');
  const [fee, setFee] = useState(50);
  const [loginForm, setLoginForm] = useState({ name: '', email: '', phone: '', vehicle: '', password: '', confirm: '' });
  const [users, setUsers] = useState(() => {
    try { return JSON.parse(localStorage.getItem('users') || '[]'); } catch (e) { return []; }
  });
  const [activeTab, setActiveTab] = useState('home');

  const loadSlots = async () => {
    try {
      const res = await fetch('http://localhost:5000/api/slots');
      const data = await res.json();
      setSlots(data);
    } catch (e) { }
  };

  useEffect(() => {
    loadSlots();
    const timer = setInterval(loadSlots, 3000);
    return () => clearInterval(timer);
  }, []);

  const freeCount = [1, 2].filter(n => slots[n]?.status !== 'Booked').length;

  const calcFee = (d) => {
    if (d === '1 Hour') return 50;
    if (d === '2 Hours') return 90;
    if (d === '4 Hours') return 160;
    return 300;
  };

  const handleLogin = () => {
    if (!loginForm.email || !loginForm.password) { alert('Please Enter Email and Password'); return; }
    const found = users.find(u => u.email === loginForm.email && u.password === loginForm.password);
    if (found) { setPage('home'); } else { alert('User Not Found. Please Register First'); }
  };

  const handleRegister = () => {
    if (!loginForm.name || !loginForm.email || !loginForm.phone || !loginForm.vehicle || !loginForm.password || !loginForm.confirm) {
      alert('Please Fill All Fields'); return;
    }
    if (loginForm.password !== loginForm.confirm) { alert('Password and Confirm Password Not Match'); return; }
    const newUsers = [...users, loginForm];
    setUsers(newUsers);
    localStorage.setItem('users', JSON.stringify(newUsers));
    alert('Registered Successfully! Now Login');
    setPage('login');
  };

  const handleBook = async () => {
    if (!form.name || !form.vehicle || !form.date || !form.time) { alert('Please Fill All Fields'); return; }
    const finalFee = calcFee(form.duration);
    setFee(finalFee);
    try {
      const res = await fetch('http://localhost:5000/api/book', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ slot: selectedSlot, ...form, fee: finalFee })
      });
      const data = await res.json();
      if (data.success) { setBookingId(data.bookingid); setPage('receipt'); loadSlots(); }
      else alert(data.message);
    } catch (e) {
      // Demo mode - agar backend na ho to bhi receipt dikhao
      setBookingId('GLS' + Math.floor(Math.random() * 9000 + 1000));
      setSlots({ ...slots, [selectedSlot]: { status: 'Booked' } });
      setPage('receipt');
    }
  };

  // ===== LOGIN =====
  if (page === 'login') {
    return (
      <div className="center">
        <div className="card">
          <div className="top-logo">P</div>
          <h1 className="logo">Welcome Back</h1>
          <p className="subtitle">Sign in to book your parking slot</p>
          <p className="label">Email</p>
          <input className="input" placeholder="you@example.com" value={loginForm.email} onChange={e => setLoginForm({ ...loginForm, email: e.target.value })} />
          <p className="label">Password</p>
          <input className="input" placeholder="Enter password" type="password" value={loginForm.password} onChange={e => setLoginForm({ ...loginForm, password: e.target.value })} />
          <button className="btn" onClick={handleLogin}>Login →</button>
          <p className="small">Don't have an account? <b style={{ color: '#2563eb', cursor: 'pointer' }} onClick={() => setPage('register')}>Register</b></p>
        </div>
      </div>
    );
  }

  // ===== REGISTER =====
  if (page === 'register') {
    return (
      <div className="center">
        <div className="card">
          <div className="top-logo">P</div>
          <h1 className="logo">Create Account</h1>
          <p className="subtitle">Register to start booking parking slots</p>
          <p className="label">Full Name</p>
          <input className="input" placeholder="John Doe" onChange={e => setLoginForm({ ...loginForm, name: e.target.value })} />
          <p className="label">Email</p>
          <input className="input" placeholder="you@example.com" onChange={e => setLoginForm({ ...loginForm, email: e.target.value })} />
          <p className="label">Phone</p>
          <input className="input" placeholder="+91 98765 43210" onChange={e => setLoginForm({ ...loginForm, phone: e.target.value })} />
          <p className="label">Vehicle Number</p>
          <input className="input" placeholder="GJ01 AB 1234" onChange={e => setLoginForm({ ...loginForm, vehicle: e.target.value })} />
          <p className="label">Password</p>
          <input className="input" placeholder="Create password" type="password" onChange={e => setLoginForm({ ...loginForm, password: e.target.value })} />
          <p className="label">Confirm Password</p>
          <input className="input" placeholder="Confirm password" type="password" onChange={e => setLoginForm({ ...loginForm, confirm: e.target.value })} />
          <button className="btn" onClick={handleRegister}>Register →</button>
          <p className="small">Already have an account? <b style={{ color: '#2563eb', cursor: 'pointer' }} onClick={() => setPage('login')}>Login</b></p>
        </div>
      </div>
    );
  }

  // ===== HOME / DASHBOARD - 2 SLOTS =====
  if (page === 'home') {
    return (
      <div className="dashboard">
        <div className="dash-header">
          <div><h2>Welcome back, {loginForm.name || 'Isha'} 👋</h2><p>Find and book your parking slot</p></div>
          <div className="avatar">I</div>
        </div>

        <div className="search-box">🔍 Search parking locations...</div>

        <div className="avail-card">
          <div><h3>Available Parking Slots</h3><p>Ahmedabad, Gujarat</p></div>
          <div className="avail-num"><b>{freeCount}/2</b><span>Available</span></div>
        </div>

        <h3 className="sec-title">Indoor Layout Map (Bay A) - 2 Slots</h3>
        <p className="sec-sub">Tap on a slot to book or view details</p>
        <div className="slot-box-2">
          {[1, 2].map(n => (
            <div key={n} className={slots[n]?.status === 'Booked' ? 'slot-card red' : 'slot-card green'} onClick={() => { if (slots[n]?.status !== 'Booked') { setSelectedSlot(n); setPage('book'); } }}>
              <div className="car-icon">🚗</div>
              <h2>#{n}</h2>
              <span>{slots[n]?.status === 'Booked' ? 'Occupied' : 'Available'}</span>
              <p>₹50/hr</p>
            </div>
          ))}
        </div>

        <div className="legend">
          <span><i className="dot green-dot"></i> Available</span>
          <span><i className="dot red-dot"></i> Occupied</span>
          <span><i className="dot blue-dot"></i> Reserved</span>
        </div>

        <h3 className="sec-title">Navigation Map</h3>
        <div className="nav-map">
          <div className="nav-box">📍 GLS University<br /><small>Ahmedabad, Gujarat</small></div>
          <div className="nav-slots">
            {[1, 2].map(n => (
              <div key={n} className={slots[n]?.status === 'Booked' ? 'nav-slot red' : 'nav-slot green'}>#{n}</div>
            ))}
          </div>
          <p>Entrance → Bay A</p>
        </div>

        <div className="bottom-nav">
          <span className={activeTab === 'home' ? 'active' : ''} onClick={() => setActiveTab('home')}>🏠 Home</span>
          <span onClick={() => { setSelectedSlot(1); setPage('book'); }}>📅 Book</span>
          <span onClick={() => setPage('receipt')}>🧾 Bookings</span>
          <span onClick={() => setPage('login')}>👤 Profile</span>
        </div>
      </div>
    );
  }

  // ===== BOOK PAGE =====
  if (page === 'book') {
    return (
      <div className="container">
        <button className="back" onClick={() => setPage('home')}>← Back</button>
        <h2>Book Slot #{selectedSlot}</h2>
        <div className="card book-card">
          <p className="label">Your Name</p>
          <input className="input" placeholder="Your Name" onChange={e => setForm({ ...form, name: e.target.value })} />
          <p className="label">Vehicle Number</p>
          <input className="input" placeholder="GJ01 AB 1234" onChange={e => setForm({ ...form, vehicle: e.target.value })} />
          <p className="label">Date</p>
          <input className="input" type="date" onChange={e => setForm({ ...form, date: e.target.value })} />
          <p className="label">Time</p>
          <input className="input" type="time" onChange={e => setForm({ ...form, time: e.target.value })} />
          <p className="label">Duration</p>
          <select className="input" onChange={e => setForm({ ...form, duration: e.target.value })}>
            <option>1 Hour</option><option>2 Hours</option><option>4 Hours</option><option>Full Day</option>
          </select>
          <h3>Fee: Rs. {calcFee(form.duration)}</h3>
          <button className="btn" onClick={handleBook}>Confirm Booking →</button>
        </div>
      </div>
    );
  }

  // ===== RECEIPT / BOOKINGS =====
  if (page === 'receipt') {
    return (
      <div className="center">
        <div className="card">
          <h1 className="success">Booking Confirmed!</h1>
          <p>Booking ID: <b>{bookingId}</b></p>
          <div className="receipt-box">
            <p>Slot: <b>#{selectedSlot}</b></p>
            <p>Name: <b>{form.name}</b></p>
            <p>Vehicle: <b>{form.vehicle}</b></p>
            <p>Date: <b>{form.date}</b> | Time: <b>{form.time}</b></p>
            <p>Duration: <b>{form.duration}</b></p>
          </div>
          <h2>Total Paid: Rs. {fee}</h2>
          <button className="btn" onClick={() => setPage('home')}>Back To Home</button>
        </div>
      </div>
    );
  }
}

export default App;