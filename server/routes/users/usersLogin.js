const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../../config/connectDB');
const tokenMiddleware = require('../../middlewares/tokenMiddlewares');
const userRoutes = express.Router();

const JWT_SECRET = process.env.JWT_SECRET || "Password123";
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "30d";

// Register route
userRoutes.post('/register', async (req, res) => {
  const { name, phone, email, password, fcm_token } = req.body;
  if (!name || !phone || !email || !password) {
    return res.status(400).json({ error: 'All fields are required' });
  }

  try {
    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await pool.execute(
      'INSERT INTO users (name, phone, email, password, fcm_token) VALUES (?, ?, ?, ?, ?)',
      [name, phone, email, hashedPassword, fcm_token || null]
    );

    const userId = result.insertId;
    const [rows] = await pool.query('SELECT * FROM users WHERE id = ?', [userId]);
    const user = rows[0];

    const token = jwt.sign(
      {
        id: user.id,
        email: user.email,
        phone: user.phone,
        isVerified: user.isVerified,
        name: user.name,
        fcm_token: user.fcm_token
      },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.status(200).json({
      message: 'User registered successfully',
      token
    });

  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ error: 'Email or phone already exists' });
    }
    res.status(500).json({ error: 'Database error', details: err.message });
  }
});


// Login route
userRoutes.post('/login', async (req, res) => {
  const { identifier, password, fcm_token } = req.body; 

  if (!identifier || !password) {
    return res.status(400).json({ error: 'Email/Phone and password required' });
  }

  try {
    const [rows] = await pool.query(
      'SELECT * FROM users WHERE email = ? OR phone = ?', 
      [identifier, identifier]
    );
    if (rows.length === 0) return res.status(400).json({ error: 'User not found' });

    const user = rows[0];
    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(400).json({ error: 'Incorrect password' });

    if (fcm_token) {
      await pool.execute('UPDATE users SET fcm_token = ? WHERE id = ?', [fcm_token, user.id]);
      user.fcm_token = fcm_token;
    }

    const token = jwt.sign(
      { 
        id: user.id, 
        email: user.email, 
        phone: user.phone, 
        isVerified: user.isVerified, 
        name: user.name, 
        fcm_token: user.fcm_token 
      }, 
      JWT_SECRET, 
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.status(200).json({ 
      message: 'Login successful', 
      token 
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Token validation
userRoutes.get('/validate', tokenMiddleware, (req, res) => {
  res.status(200).json({ 
    message: "Access granted", 
    user: req.user,
    token : req.token,
  });
});

module.exports = userRoutes;
