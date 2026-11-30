import React, { useCallback, useContext, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api } from '../api';
import { MeContext, StatusPill, formatDate, formatDateTime } from '../App.jsx';

export default function RequestDetail() {
  const { id } = useParams();
  const me = useContext(MeContext);
  const [request, setRequest] = useState(null);
  const [requester, setRequester] = useState(null);
  const [note, setNote] = useState('');
  const [error, setError] = useState(null);
  const [convoy, setConvoy] = useState(null);

  const officer = me.isOfficer || me.isAdmin;

  const load = useCallback(() => {
    api.request(id).then((r) => {
      setRequest(r);
      if (officer) api.personnel(r.requester_username).then(setRequester).catch(() => setRequester(null));
    }).catch((e) => setError(e.message));
  }, [id, officer]);

  useEffect(load, [load]);

  const decide = async (status) => {
    setError(null);
    try {
      await api.setStatus(id, status, note);
      setNote('');
      load();
    } catch (e) {
      setError(e.message);
    }
  };

  const saveConvoy = async (e) => {
    e.preventDefault();
    setError(null);
    try {
      await api.saveShipment(id, convoy);
      setConvoy(null);
      load();
    } catch (err) {
      setError(err.message);
    }
  };

  if (error && !request) return <p className="banner error">{error}</p>;
  if (!request) return <p className="loading">Loading…</p>;

  const mine = request.requester_username === me.username;
  const open = !['DISPATCHED', 'DELIVERED', 'CANCELLED', 'REJECTED'].includes(request.status);
  const s = request.shipment;

  return (
    <>
      <p><Link to={`/exercises/${request.exercise_id}`}>← {request.exercise_name}</Link></p>
      <h1>{request.ref} <StatusPill status={request.status} /></h1>
      {error && <p className="banner error">{error}</p>}

      <dl className="facts">
        <dt>Item</dt><dd>{request.item}</dd>
        <dt>Category</dt><dd>{request.category}</dd>
        <dt>Quantity</dt><dd>{Number(request.quantity).toLocaleString('en-GB')} {request.unit_of_measure}</dd>
        <dt>Delivery location</dt><dd>{request.delivery_location}</dd>
        <dt>Required by</dt><dd>{formatDate(request.required_by)}</dd>
        <dt>Priority</dt><dd>{request.priority}</dd>
        <dt>Requested by</dt><dd>{request.requester_name}, {request.unit}</dd>
        <dt>Justification</dt><dd>{request.justification || 'None given'}</dd>
      </dl>

      {officer && requester && (
        <section className="panel">
          <h2>Requester check</h2>
          <p>
            {requester.rank} {requester.fullName} ({requester.serviceNumber}), {requester.unit}.
            Clearance {requester.clearanceLevel}, {requester.clearanceStatus}, expires {requester.clearanceExpires}.
          </p>
        </section>
      )}

      <section className="panel">
        <h2>Convoy</h2>
        {s ? (
          <dl className="facts">
            <dt>Convoy</dt><dd>{s.convoy_ref} · {s.vehicle_count} vehicle(s) · {s.carrier}</dd>
            <dt>Route</dt><dd>{s.origin} to {s.destination}</dd>
            <dt>Route note</dt><dd>{s.route_note}</dd>
            <dt>Departs</dt><dd>{formatDateTime(s.departs_at)}</dd>
            <dt>ETA</dt><dd>{formatDateTime(s.eta)}</dd>
            <dt>Status</dt><dd>{s.status}</dd>
          </dl>
        ) : <p className="muted">No convoy planned yet.</p>}
        {officer && !convoy && (
          <button className="button secondary" onClick={() => setConvoy({
            convoyRef: s ? s.convoy_ref : '', carrier: s ? s.carrier : '', origin: s ? s.origin : '',
            destination: s ? s.destination : request.delivery_location, routeNote: s ? s.route_note || '' : '',
            vehicleCount: s ? s.vehicle_count : 1, departsAt: '', eta: '',
          })}>{s ? 'Edit convoy' : 'Plan convoy'}</button>
        )}
        {convoy && (
          <form className="form" onSubmit={saveConvoy}>
            {[['convoyRef', 'Convoy reference'], ['carrier', 'Carrier'], ['origin', 'Origin'], ['destination', 'Destination'], ['routeNote', 'Route note']].map(([f, label]) => (
              <label key={f}>{label}
                <input value={convoy[f]} onChange={(e) => setConvoy({ ...convoy, [f]: e.target.value })} />
              </label>
            ))}
            <div className="row">
              <label>Vehicles<input type="number" min="1" value={convoy.vehicleCount} onChange={(e) => setConvoy({ ...convoy, vehicleCount: Number(e.target.value) })} /></label>
              <label>Departs<input type="datetime-local" value={convoy.departsAt} onChange={(e) => setConvoy({ ...convoy, departsAt: e.target.value })} /></label>
              <label>ETA<input type="datetime-local" value={convoy.eta} onChange={(e) => setConvoy({ ...convoy, eta: e.target.value })} /></label>
            </div>
            <button className="button" type="submit">Save convoy</button>
            <button className="button secondary" type="button" onClick={() => setConvoy(null)}>Cancel</button>
          </form>
        )}
      </section>

      <section className="panel">
        <h2>History</h2>
        <ul className="timeline">
          {request.events.map((ev) => (
            <li key={ev.id}>
              <span className="when">{formatDateTime(ev.at)}</span>
              <strong>{ev.event.replace('_', ' ')}</strong> by {ev.actor}
              {ev.note && <div className="note">{ev.note}</div>}
            </li>
          ))}
        </ul>
      </section>

      {(officer || (mine && open)) && (
        <section className="panel">
          <h2>Action</h2>
          <label>Note
            <textarea rows={3} value={note} onChange={(e) => setNote(e.target.value)} />
          </label>
          <div className="actions">
            {officer && request.status === 'SUBMITTED' && <button className="button" onClick={() => decide('APPROVED')}>Approve</button>}
            {officer && request.status === 'SUBMITTED' && <button className="button danger" onClick={() => decide('REJECTED')}>Reject</button>}
            {officer && request.status === 'APPROVED' && <button className="button" onClick={() => decide('DISPATCHED')}>Mark dispatched</button>}
            {officer && request.status === 'DISPATCHED' && <button className="button" onClick={() => decide('DELIVERED')}>Mark delivered</button>}
            {mine && open && <button className="button secondary" onClick={() => decide('CANCELLED')}>Cancel request</button>}
          </div>
        </section>
      )}
    </>
  );
}
