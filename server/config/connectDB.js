const mysql = require('mysql2/promise'); 

const pool = mysql.createPool({
  host: 'localhost',
  user: 'root',
  password: 'Pavants09@',
  database: 'fixhome',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

console.log('Pool created:', pool.execute ? '✅ execute exists' : '❌ execute missing');

module.exports = pool;
