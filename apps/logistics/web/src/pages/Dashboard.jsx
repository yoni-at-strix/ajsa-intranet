import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api } from '../api';
import { StatusPill, formatDate } from '../App.jsx';

export default function Dashboard() {
  const [exercises, setExercises] = useState([]);
  const [requests, setRequests] = useState([]);
  const [error, setError] = useState(null);

  useEffect(() => {
    Promise.all([api.exercises(), api.requests()])
      .then(([ex, rq]) => { setExercises(ex); setRequests(rq); })
      .catch((e) => setError(e.message));
  }, []);

  if (error) return <p className="banner error">{error}</p>;

  return (
    <>
      <h1>Exercises</h1>
      <div className="cards">
        {exercises.map((ex) => (
          <Link to={`/exercises/${ex.id}`} className="card" key={ex.id}>
            <div className="card-head">
              <span className="code">{ex.code}</span>
              <StatusPill status={ex.status} />
            </div>
            <h2>{ex.name}</h2>
            <p>{ex.host_area}</p>
            <p className="muted">{formatDate(ex.start_date)} to {formatDate(ex.end_date)}</p>
            <p className="muted">{ex.request_count} supply requests · requests close {formatDate(ex.requests_close)}</p>
          </Link>
        ))}
      </div>

      <h1>Recent requests</h1>
      <RequestTable rows={requests.slice(0, 12)} />
    </>
  );
}

export function RequestTable({ rows }) {
  if (!rows.length) return <p className="muted">No requests to show.</p>;
  return (
    <table className="grid">
      <thead>
        <tr><th>Ref</th><th>Category</th><th>Item</th><th>Quantity</th><th>Unit</th><th>Required by</th><th>Priority</th><th>Status</th></tr>
      </thead>
      <tbody>
        {rows.map((r) => (
          <tr key={r.id}>
            <td><Link to={`/requests/${r.id}`}>{r.ref}</Link></td>
            <td>{r.category}</td>
            <td>{r.item}</td>
            <td>{Number(r.quantity).toLocaleString('en-GB')} {r.unit_of_measure}</td>
            <td>{r.unit}</td>
            <td>{formatDate(r.required_by)}</td>
            <td>{r.priority}</td>
            <td><StatusPill status={r.status} /></td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
