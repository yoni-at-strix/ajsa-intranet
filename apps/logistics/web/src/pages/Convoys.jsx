import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { formatDateTime } from '../App.jsx';

export default function Convoys() {
  const [rows, setRows] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    api.shipments().then(setRows).catch((e) => setError(e.message));
  }, []);

  if (error) return <p className="banner error">{error}</p>;
  if (!rows) return <p className="loading">Loading…</p>;

  return (
    <>
      <h1>Convoy schedule</h1>
      {!rows.length && <p className="muted">No convoys planned for your requests.</p>}
      {rows.length > 0 && (
        <table className="grid">
          <thead>
            <tr><th>Convoy</th><th>Exercise</th><th>Request</th><th>Load</th><th>Origin</th><th>Destination</th><th>Departs</th><th>ETA</th><th>Vehicles</th><th>Status</th></tr>
          </thead>
          <tbody>
            {rows.map((s) => (
              <tr key={s.id}>
                <td>{s.convoy_ref}</td>
                <td>{s.exercise_code}</td>
                <td><Link to={`/requests/${s.request_id}`}>{s.request_ref}</Link></td>
                <td>{s.item}</td>
                <td>{s.origin}</td>
                <td>{s.destination}</td>
                <td>{formatDateTime(s.departs_at)}</td>
                <td>{formatDateTime(s.eta)}</td>
                <td>{s.vehicle_count}</td>
                <td>{s.status}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}
