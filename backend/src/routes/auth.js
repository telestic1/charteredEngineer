const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'chartered_engineer_super_secret_key_2026';

// Mock users database
const users = [
  {
    id: 'u-1',
    name: 'Er. Rajesh Sharma (Founder)',
    email: 'founder@ce.com',
    password: 'password123',
    role: 'Founder',
    phone: '+91 9876543210',
    firmName: 'Sharma & Associates Chartered Engineers'
  },
  {
    id: 'u-2',
    name: 'Er. Amit Verma (Senior Engineer)',
    email: 'engineer@ce.com',
    password: 'password123',
    role: 'Engineer',
    phone: '+91 9812345678',
    specialization: 'Bank Valuation & Machinery Appraisal'
  },
  {
    id: 'u-3',
    name: 'Er. Priya Patel (Site Inspector)',
    email: 'priya@ce.com',
    password: 'password123',
    role: 'Engineer',
    phone: '+91 9898989898',
    specialization: 'Property Valuation & Structural Audit'
  }
];

// POST /api/auth/login
router.post('/login', (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ success: false, message: 'Email and password are required' });
  }

  const user = users.find(u => u.email.toLowerCase() === email.toLowerCase().trim());

  if (!user || user.password !== password) {
    return res.status(401).json({ success: false, message: 'Invalid credentials. Try founder@ce.com or engineer@ce.com with password123' });
  }

  const token = jwt.sign(
    { id: user.id, email: user.email, role: user.role, name: user.name },
    JWT_SECRET,
    { expiresIn: '7d' }
  );

  const { password: _, ...userWithoutPassword } = user;

  res.json({
    success: true,
    message: 'Login successful',
    token,
    user: userWithoutPassword
  });
});

// GET /api/auth/me
router.get('/me', (req, res) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ success: false, message: 'No token provided' });
  }

  const token = authHeader.split(' ')[1];
  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    const user = users.find(u => u.id === decoded.id);
    if (!user) return res.status(404).json({ success: false, message: 'User not found' });
    const { password: _, ...userWithoutPassword } = user;
    res.json({ success: true, user: userWithoutPassword });
  } catch (err) {
    res.status(401).json({ success: false, message: 'Invalid or expired token' });
  }
});

module.exports = router;
