const express = require('express');
const morgan = require('morgan');
const config = require('./config');
const db = require('./db');
const { requireUser, requireOfficer } = require('./auth');
const { getPersonnelRecord } = require('./personnel');

const app = express();
app.disable('x-powered-by');
app.use(morgan('combined'));
app.use(express.json({ limit: '200kb' }));

const CATEGORIES = ['FUEL', 'RATIONS', 'TRANSPORT'];
const PRIORITIES = ['ROUTINE', 'PRIORITY', 'URGENT'];
const OFFICER_STATUSES = ['APPROVED', 'REJECTED', 'DISPATCHED', 'DELIVERED'];

const wrap = (fn) => (req, res, next) => fn(req, res, next).catch(next);

app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

app.use('/api', requireUser);

// Loads the caller's personnel record once per request for routes that need the unit.
async function withPersonnel(req) {
  if (!req.personnel) {
    req.personnel = await getPersonnelRecord(req.user.username);
  }
  return req.personnel;
}

async function canSee(req, row) {
  if (req.user.isOfficer || req.user.isAdmin) return true;
  if (row.requester_username === req.user.username) return true;
  if (req.user.isManager) {
    const me = await withPersonnel(req);
    return me.found && me.unit === row.unit;
  }
  return false;
}

app.get('/api/me', wrap(async (req, res) => {
  const personnel = await withPersonnel(req);
  res.json({ ...req.user, personnel });
}));

app.get('/api/exercises', wrap(async (req, res) => {
  const { rows } = await db.query(
    `SELECT e.*, (SELECT COUNT(*) FROM requests r WHERE r.exercise_id = e.id)::int AS request_count
       FROM exercises e ORDER BY e.start_date DESC`);
  res.json(rows);
}));

app.get('/api/exercises/:id', wrap(async (req, res) => {
  const { rows } = await db.query('SELECT * FROM exercises WHERE id = $1', [req.params.id]);
  if (!rows.length) return res.status(404).json({ error: 'Exercise not found' });
  const totals = await db.query(
    'SELECT category, status, COUNT(*)::int AS n FROM requests WHERE exercise_id = $1 GROUP BY category, status',
    [req.params.id]);
  res.json({ ...rows[0], totals: totals.rows });
}));

app.get('/api/requests', wrap(async (req, res) => {
  const where = [];
  const params = [];
  const add = (clause, value) => { params.push(value); where.push(clause.replace('?', `$${params.length}`)); };

  if (req.query.exercise) add('r.exercise_id = ?', req.query.exercise);
  if (req.query.status) add('r.status = ?', req.query.status);
  if (req.query.category) add('r.category = ?', req.query.category);

  if (!(req.user.isOfficer || req.user.isAdmin)) {
    if (req.user.isManager) {
      const me = await withPersonnel(req);
      params.push(req.user.username, me.unit || '');
      where.push(`(r.requester_username = $${params.length - 1} OR r.unit = $${params.length})`);
    } else {
      add('r.requester_username = ?', req.user.username);
    }
  }

  const sql = `SELECT r.*, e.code AS exercise_code FROM requests r JOIN exercises e ON e.id = r.exercise_id
               ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
               ORDER BY r.created_at DESC`;
  const { rows } = await db.query(sql, params);
  res.json(rows);
}));

app.post('/api/requests', wrap(async (req, res) => {
  const b = req.body || {};
  const missing = ['exerciseId', 'category', 'item', 'quantity', 'unitOfMeasure', 'deliveryLocation', 'requiredBy']
    .filter((f) => b[f] === undefined || b[f] === null || String(b[f]).trim() === '');
  if (missing.length) return res.status(400).json({ error: 'Missing fields', fields: missing });
  if (!CATEGORIES.includes(b.category)) return res.status(400).json({ error: 'Unknown category' });
  if (!(Number(b.quantity) > 0)) return res.status(400).json({ error: 'Quantity must be greater than zero' });
  const priority = PRIORITIES.includes(b.priority) ? b.priority : 'ROUTINE';

  const ex = await db.query('SELECT * FROM exercises WHERE id = $1', [b.exerciseId]);
  if (!ex.rows.length) return res.status(404).json({ error: 'Exercise not found' });
  if (ex.rows[0].status === 'CLOSED') return res.status(409).json({ error: 'This exercise is closed for requests' });

  // Requests may only be raised by staff with a current clearance (register is authoritative).
  const person = await withPersonnel(req);
  if (!person.found) {
    return res.status(403).json({ error: 'No personnel record found for your account. Contact the Vetting Section.' });
  }
  if (!person.clearanceValid) {
    return res.status(403).json({
      error: `Your personnel security clearance is ${person.clearanceStatus || 'not current'}. Requests cannot be raised until it is renewed.`,
    });
  }

  const seq = await db.query('SELECT COUNT(*)::int AS n FROM requests WHERE exercise_id = $1', [b.exerciseId]);
  const ref = `LR-${ex.rows[0].code}-${String(seq.rows[0].n + 1).padStart(4, '0')}`;

  const inserted = await db.query(
    `INSERT INTO requests (ref, exercise_id, requester_username, requester_name, unit, category, item, quantity,
                           unit_of_measure, delivery_location, required_by, priority, justification, clearance_level)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14) RETURNING *`,
    [ref, b.exerciseId, req.user.username, person.fullName, person.unit, b.category, b.item, b.quantity,
      b.unitOfMeasure, b.deliveryLocation, b.requiredBy, priority, b.justification || null, person.clearanceLevel]);
  await db.query('INSERT INTO request_events (request_id, actor, event) VALUES ($1, $2, $3)',
    [inserted.rows[0].id, req.user.username, 'SUBMITTED']);
  res.status(201).json(inserted.rows[0]);
}));

app.get('/api/requests/:id', wrap(async (req, res) => {
  const { rows } = await db.query(
    `SELECT r.*, e.code AS exercise_code, e.name AS exercise_name
       FROM requests r JOIN exercises e ON e.id = r.exercise_id WHERE r.id = $1`, [req.params.id]);
  if (!rows.length) return res.status(404).json({ error: 'Request not found' });
  if (!(await canSee(req, rows[0]))) return res.status(403).json({ error: 'Not your unit\'s request' });

  const events = await db.query('SELECT * FROM request_events WHERE request_id = $1 ORDER BY at', [req.params.id]);
  const shipment = await db.query('SELECT * FROM shipments WHERE request_id = $1', [req.params.id]);
  res.json({ ...rows[0], events: events.rows, shipment: shipment.rows[0] || null });
}));

app.post('/api/requests/:id/status', wrap(async (req, res) => {
  const { status, note } = req.body || {};
  const { rows } = await db.query('SELECT * FROM requests WHERE id = $1', [req.params.id]);
  if (!rows.length) return res.status(404).json({ error: 'Request not found' });
  const request = rows[0];

  if (status === 'CANCELLED') {
    if (request.requester_username !== req.user.username && !req.user.isOfficer) {
      return res.status(403).json({ error: 'Only the requester can cancel a request' });
    }
    if (['DISPATCHED', 'DELIVERED'].includes(request.status)) {
      return res.status(409).json({ error: 'Request has already been dispatched' });
    }
  } else if (OFFICER_STATUSES.includes(status)) {
    if (!req.user.isOfficer && !req.user.isAdmin) {
      return res.status(403).json({ error: 'Logistics Directorate staff only' });
    }
  } else {
    return res.status(400).json({ error: 'Unknown status' });
  }

  const updated = await db.query('UPDATE requests SET status = $1, updated_at = now() WHERE id = $2 RETURNING *',
    [status, req.params.id]);
  await db.query('INSERT INTO request_events (request_id, actor, event, note) VALUES ($1, $2, $3, $4)',
    [req.params.id, req.user.username, status, note || null]);
  res.json(updated.rows[0]);
}));

app.put('/api/requests/:id/shipment', requireOfficer, wrap(async (req, res) => {
  const b = req.body || {};
  const missing = ['convoyRef', 'carrier', 'origin', 'destination', 'departsAt', 'eta']
    .filter((f) => !b[f] || String(b[f]).trim() === '');
  if (missing.length) return res.status(400).json({ error: 'Missing fields', fields: missing });

  const exists = await db.query('SELECT id FROM requests WHERE id = $1', [req.params.id]);
  if (!exists.rows.length) return res.status(404).json({ error: 'Request not found' });

  const { rows } = await db.query(
    `INSERT INTO shipments (request_id, convoy_ref, carrier, origin, destination, route_note, vehicle_count, departs_at, eta, status)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)
     ON CONFLICT (request_id) DO UPDATE SET convoy_ref = EXCLUDED.convoy_ref, carrier = EXCLUDED.carrier,
       origin = EXCLUDED.origin, destination = EXCLUDED.destination, route_note = EXCLUDED.route_note,
       vehicle_count = EXCLUDED.vehicle_count, departs_at = EXCLUDED.departs_at, eta = EXCLUDED.eta, status = EXCLUDED.status
     RETURNING *`,
    [req.params.id, b.convoyRef, b.carrier, b.origin, b.destination, b.routeNote || null,
      b.vehicleCount || 1, b.departsAt, b.eta, b.status || 'PLANNED']);
  await db.query('INSERT INTO request_events (request_id, actor, event, note) VALUES ($1, $2, $3, $4)',
    [req.params.id, req.user.username, 'CONVOY_PLANNED', b.convoyRef]);
  res.json(rows[0]);
}));

app.get('/api/shipments', wrap(async (req, res) => {
  const { rows } = await db.query(
    `SELECT s.*, r.ref AS request_ref, r.item, r.unit, r.requester_username, e.code AS exercise_code
       FROM shipments s JOIN requests r ON r.id = s.request_id JOIN exercises e ON e.id = r.exercise_id
      ORDER BY s.departs_at`);
  const visible = [];
  for (const row of rows) {
    if (await canSee(req, row)) visible.push(row);
  }
  res.json(visible);
}));

// Requester lookup used by the Logistics Directorate when assessing a request.
app.get('/api/personnel/:username', requireOfficer, wrap(async (req, res) => {
  const record = await getPersonnelRecord(req.params.username);
  if (!record.found) return res.status(404).json({ error: 'No personnel record' });
  res.json(record);
}));

app.use('/api', (req, res) => res.status(404).json({ error: 'Not found' }));

app.use((err, req, res, next) => { // eslint-disable-line no-unused-vars
  console.error(err);
  res.status(500).json({ error: 'Internal error', detail: err.message });
});

app.listen(config.port, () => {
  console.log(`Exercise Logistics Portal API listening on ${config.port}`);
});
