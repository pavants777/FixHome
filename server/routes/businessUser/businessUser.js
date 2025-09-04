const express = require('express');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const pool = require('../../config/connectDB');
const tokenBusiness = require('../../middlewares/tokenBusiness');

const businessUserRoutes = express.Router();

const JWT_SECRET = process.env.JWT_SECRET || "Password123";
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || "30d";

// ====================== REGISTER ======================
businessUserRoutes.post('/register', async (req, res) => {
  const { name, email, phone, shopName, password, address, pincode, serviceType, fcm_token } = req.body;

  if (!name || !phone || !email || !password || !pincode) {
    return res.status(400).json({ error: 'Name, phone, email, pincode and password are required' });
  }

  try {
    const hashedPassword = await bcrypt.hash(password, 10);

    // Insert new business user
    const [result] = await pool.execute(
      `INSERT INTO businessUser 
        (name, email, phone, shopName, password, address, pincode, serviceType, fcm_token) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [name, email, phone, shopName || null, hashedPassword, address || null, pincode, serviceType || null, fcm_token || null]
    );

    const userId = result.insertId;

    // JWT payload from request (new user)
    const token = jwt.sign(
      {
        id: userId,
        email,
        phone,
        shopName,
        address,
        pincode,
        serviceType,
        isVerified: false,
        isOverfied: false
      },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.status(200).json({
      message: 'Business user registered successfully',
      token
    });

  } catch (err) {
    console.error('MySQL error:', err);

    if (err.code === 'ER_DUP_ENTRY') {
      return res.status(400).json({ error: 'Email or phone already exists' });
    }

    res.status(500).json({ error: 'Database error', details: err.message });
  }
});

// ====================== LOGIN ======================
businessUserRoutes.post('/login', async (req, res) => {
  const { identifier, password , fcm_token } = req.body; 

  if (!identifier || !password) {
    return res.status(400).json({ error: 'Email/Phone and password required' });
  }
  
  console.log(`${res.body}`);
  try {
    // Search by email OR phone
    const [rows] = await pool.query(
      'SELECT * FROM businessUser WHERE email = ? OR phone = ?', 
      [identifier, identifier]
    );

    if (rows.length === 0) {
      return res.status(400).json({ error: 'User not found' });
    }

    const user = rows[0];
    const match = await bcrypt.compare(password, user.password);
    if (!match) return res.status(400).json({ error: 'Incorrect password' });

    if (fcm_token) {
      await pool.execute('UPDATE businessUser SET fcm_token = ? WHERE id = ?', [fcm_token, user.id]);
      user.fcm_token = fcm_token;
    }

    // Generate JWT
    const token = jwt.sign(
      {
        id: user.id,
        email: user.email,
        phone: user.phone,
        shopName: user.shopName,
        address: user.address,
        pincode: user.pincode,
        serviceType: user.serviceType,
        isVerified: user.isVerified,
        isOverfied: user.isOverfied
      },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.status(200).json({
      message: 'Login successful',
      token
    });

  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ error: 'Database error', details: err.message });
  }
});

// ====================== TOKEN VALIDATION ======================
businessUserRoutes.get('/validate', tokenBusiness, (req, res) => {
  res.status(200).json({ 
    message: "Access granted", 
    user: req.user,
    token : req.token,
  });
});


businessUserRoutes.post('/location', async (req, res) => {
  try {
    const { id, latitude, longitude } = req.body;

    if (!id || latitude == null || longitude == null) {
      return res.status(400).json({ error: "Invalid request. Missing fields." });
    }
    const [result] = await pool.execute(
      'UPDATE businessUser SET latitude = ?, longitude = ? WHERE id = ?',
      [latitude, longitude, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ error: "User not found" });
    }

    const [rows] = await pool.query(
      'SELECT * FROM businessUser WHERE id = ? LIMIT 1',
      [id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ error: "User not found after update" });
    }

    res.status(200).json({
      message: "Location updated successfully",
      user: rows[0]
    });

  } catch (error) {
    console.error("❌ Error updating location:", error);
    res.status(500).json({ error: "Server error while updating location" });
  }
});


module.exports = businessUserRoutes;
