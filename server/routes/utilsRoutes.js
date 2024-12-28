const express = require('express');
const cors = require('cors');
const bcrypt = require('bcrypt');
const { runQuery, getRow } = require('../database');

const router = express.Router();
router.use(cors());

// Error handling helper
const handleDatabaseError = (err, res, message) => {
  console.error(err);
  res.status(500).json({ message });
};

// User registration
router.post('/register', async (req, res) => {
  const { name, email, password } = req.body;

  if (!name || !email || !password) {
    return res.status(400).json({ message: 'All fields are required' });
  }

  try {
    const hashedPassword = await bcrypt.hash(password, 10);

    const existingUser = await getRow('SELECT * FROM users WHERE email = ?', [email]);
    if (existingUser) {
      return res.status(400).json({ message: 'Email already registered' });
    }

    const result = await runQuery(
      'INSERT INTO users (name, email, password) VALUES (?, ?, ?)',
      [name, email, hashedPassword]
    );

    res.status(201).json({ message: 'User registered successfully', userId: result.id });
  } catch (err) {
    handleDatabaseError(err, res, 'Registration error');
  }
});

// User login
router.post('/login', async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ message: 'Email and password are required' });
  }

  try {
    const user = await getRow('SELECT * FROM users WHERE email = ?', [email]);
    if (!user) {
      return res.status(400).json({ message: 'Invalid email or password' });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: 'Invalid email or password' });
    }

    const { password: _, ...userData } = user; // Exclude password
    res.status(200).json({ message: 'Login successful', user: userData });
  } catch (err) {
    handleDatabaseError(err, res, 'Login error');
  }
});

module.exports = router;
