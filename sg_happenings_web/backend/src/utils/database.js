const { Pool } = require('pg');

let pool;

const connectDB = async () => {
  try {
    pool = new Pool({
      host: process.env.DB_HOST || 'localhost',
      port: process.env.DB_PORT || 5432,
      database: process.env.DB_NAME || 'sg_happenings',
      user: process.env.DB_USER || 'admin',
      password: process.env.DB_PASSWORD || 'password123',
      max: 20,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 2000,
    });

    // Test connection
    const client = await pool.connect();
    console.log('✅ Connected to PostgreSQL database');
    client.release();
    
    return pool;
  } catch (error) {
    console.error('❌ Database connection error:', error);
    throw error;
  }
};

const query = async (text, params) => {
  const start = Date.now();
  try {
    const res = await pool.query(text, params);
    const duration = Date.now() - start;
    console.log('Executed query', { text, duration, rows: res.rowCount });
    return res;
  } catch (error) {
    console.error('Database query error:', error);
    throw error;
  }
};

const getClient = async () => {
  return await pool.connect();
};

const closeDB = async () => {
  if (pool) {
    await pool.end();
    console.log('🔌 Database connection closed');
  }
};

module.exports = {
  connectDB,
  query,
  getClient,
  closeDB
};
