// One-time helper: creates the first Master Teacher account.
// Run with:  node create-master.js "Your Name" "you@email.com" "yourPassword"
require('dotenv').config();
const bcrypt = require('bcryptjs');
const pool = require('./db');

async function run() {
  const [name, email, password] = process.argv.slice(2);
  if (!name || !email || !password) {
    console.log('Usage: node create-master.js "Your Name" "you@email.com" "yourPassword"');
    process.exit(1);
  }
  const hash = await bcrypt.hash(password, 10);
  try {
    const result = await pool.query(
      `insert into users (name, email, password_hash, role) values ($1, $2, $3, 'master') returning id, name, email, role`,
      [name, email.toLowerCase(), hash]
    );
    console.log('Master Teacher account created:', result.rows[0]);
  } catch (err) {
    console.error('Failed to create account:', err.message);
  } finally {
    await pool.end();
  }
}
run();
