const express = require('express');
const { Pool } = require('pg');
const logger = require('../../libs/common-logger');

const app = express();
const port = process.env.PORT || 3000;

// DB connection using secrets injected by External Secrets Operator
const pool = new Pool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  password: process.env.DB_PASSWORD,
  port: process.env.DB_PORT || 5432,
});

app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'UP', timestamp: new Date().toISOString() });
});

// Sample login endpoint
app.post('/login', async (req, res) => {
  const { username } = req.body;
  logger.info(`Login attempt for user: ${username}`);
  
  try {
    // In a real app, verify password and issue JWT
    res.status(200).json({ message: 'Login successful', token: 'mock-jwt-token' });
  } catch (err) {
    logger.error('Login failed', { error: err.message });
    res.status(500).json({ error: 'Internal Server Error' });
  }
});

app.listen(port, () => {
  logger.info(`Auth Service listening on port ${port}`);
});
