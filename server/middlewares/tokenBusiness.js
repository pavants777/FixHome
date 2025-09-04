const jwt = require('jsonwebtoken');
const pool = require('../config/connectDB'); 
const JWT_SECRET = process.env.JWT_SECRET || "Password123";

async function tokenBusiness(req, res, next) {
  try {
    const authHeader = req.headers['authorization'];

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Access denied: token missing or malformed' });
    }

    const token = authHeader.split(' ')[1];

    // Verify JWT token
    let decoded;
    try {
      decoded = jwt.verify(token, JWT_SECRET);
    } catch (err) {
      return res.status(401).json({ error: 'Invalid or expired token' });
    }

    // Fetch user from database
    const [rows] = await pool.execute('SELECT * FROM businessUser WHERE id = ?', [decoded.id]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'User no longer exists' });
    }
    req.user = rows[0];
    req.token = token;

    next(); 
  } catch (err) {
    console.error('Token middleware error:', err);
    res.status(500).json({ error: 'Server error in authentication' });
  }
}

module.exports = tokenBusiness;