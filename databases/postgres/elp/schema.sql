-- Exercise Logistics Portal

CREATE TABLE exercises (
  id          SERIAL PRIMARY KEY,
  code        TEXT NOT NULL UNIQUE,
  name        TEXT NOT NULL,
  description TEXT NOT NULL,
  host_area   TEXT NOT NULL,
  start_date  DATE NOT NULL,
  end_date    DATE NOT NULL,
  requests_close DATE NOT NULL,
  status      TEXT NOT NULL DEFAULT 'PLANNING'
);

CREATE TABLE requests (
  id                 SERIAL PRIMARY KEY,
  ref                TEXT NOT NULL UNIQUE,
  exercise_id        INTEGER NOT NULL REFERENCES exercises(id),
  requester_username TEXT NOT NULL,
  requester_name     TEXT NOT NULL,
  unit               TEXT NOT NULL,
  category           TEXT NOT NULL,
  item               TEXT NOT NULL,
  quantity           NUMERIC(12,2) NOT NULL,
  unit_of_measure    TEXT NOT NULL,
  delivery_location  TEXT NOT NULL,
  required_by        DATE NOT NULL,
  priority           TEXT NOT NULL DEFAULT 'ROUTINE',
  justification      TEXT,
  status             TEXT NOT NULL DEFAULT 'SUBMITTED',
  clearance_level    TEXT,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE request_events (
  id         SERIAL PRIMARY KEY,
  request_id INTEGER NOT NULL REFERENCES requests(id) ON DELETE CASCADE,
  actor      TEXT NOT NULL,
  event      TEXT NOT NULL,
  note       TEXT,
  at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE shipments (
  id            SERIAL PRIMARY KEY,
  request_id    INTEGER NOT NULL UNIQUE REFERENCES requests(id) ON DELETE CASCADE,
  convoy_ref    TEXT NOT NULL,
  carrier       TEXT NOT NULL,
  origin        TEXT NOT NULL,
  destination   TEXT NOT NULL,
  route_note    TEXT,
  vehicle_count INTEGER NOT NULL DEFAULT 1,
  departs_at    TIMESTAMPTZ NOT NULL,
  eta           TIMESTAMPTZ NOT NULL,
  status        TEXT NOT NULL DEFAULT 'PLANNED'
);

CREATE INDEX requests_exercise_idx ON requests(exercise_id);
CREATE INDEX requests_requester_idx ON requests(requester_username);
