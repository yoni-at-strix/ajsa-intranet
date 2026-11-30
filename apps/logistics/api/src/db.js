const { Pool, types } = require('pg');
const config = require('./config');

// Calendar dates (DATE columns) stay as YYYY-MM-DD strings so they do not shift with time zones.
types.setTypeParser(1082, (value) => value);

const pool = new Pool({ connectionString: config.databaseUrl, max: 10 });

pool.on('error', (err) => {
  console.error('postgres pool error', err.message);
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  pool,
};
