import React, { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../api';
import { StatusPill, formatDate } from '../App.jsx';
import { RequestTable } from './Dashboard.jsx';

export default function Exercise() {
  const { id } = useParams();
  const [exercise, setExercise] = useState(null);
  const [requests, setRequests] = useState([]);
  const [status, setStatus] = useState('');
  const [category, setCategory] = useState('');
  const [error, setError] = useState(null);

  useEffect(() => {
    api.exercise(id).then(setExercise).catch((e) => setError(e.message));
  }, [id]);

  useEffect(() => {
    const query = { exercise: id };
    if (status) query.status = status;
    if (category) query.category = category;
    api.requests(query).then(setRequests).catch((e) => setError(e.message));
  }, [id, status, category]);

  if (error) return <p className="banner error">{error}</p>;
  if (!exercise) return <p className="loading">Loading…</p>;

  return (
    <>
      <p><Link to="/">← All exercises</Link></p>
      <h1>{exercise.name} <StatusPill status={exercise.status} /></h1>
      <p>{exercise.description}</p>
      <dl className="facts">
        <dt>Host area</dt><dd>{exercise.host_area}</dd>
        <dt>Dates</dt><dd>{formatDate(exercise.start_date)} to {formatDate(exercise.end_date)}</dd>
        <dt>Requests close</dt><dd>{formatDate(exercise.requests_close)}</dd>
      </dl>

      <div className="toolbar">
        <label>Status
          <select value={status} onChange={(e) => setStatus(e.target.value)}>
            <option value="">All</option>
            {['SUBMITTED', 'APPROVED', 'REJECTED', 'DISPATCHED', 'DELIVERED', 'CANCELLED'].map((s) => <option key={s}>{s}</option>)}
          </select>
        </label>
        <label>Category
          <select value={category} onChange={(e) => setCategory(e.target.value)}>
            <option value="">All</option>
            {['FUEL', 'RATIONS', 'TRANSPORT'].map((c) => <option key={c}>{c}</option>)}
          </select>
        </label>
        {exercise.status !== 'CLOSED' && (
          <Link className="button" to={`/requests/new?exercise=${exercise.id}`}>Raise a request</Link>
        )}
      </div>

      <RequestTable rows={requests} />
    </>
  );
}
