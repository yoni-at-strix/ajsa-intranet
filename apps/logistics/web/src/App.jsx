import React, { useEffect, useState } from 'react';
import { Link, NavLink, Route, Routes } from 'react-router-dom';
import { api } from './api';
import { signOut } from './auth';
import Dashboard from './pages/Dashboard.jsx';
import Exercise from './pages/Exercise.jsx';
import NewRequest from './pages/NewRequest.jsx';
import RequestDetail from './pages/RequestDetail.jsx';
import Convoys from './pages/Convoys.jsx';

export const MeContext = React.createContext(null);

export default function App() {
  const [me, setMe] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    api.me().then(setMe).catch((e) => setError(e.message));
  }, []);

  if (error) return <p className="fatal">Could not load your profile: {error}</p>;
  if (!me) return <p className="loading">Loading…</p>;

  const clearance = me.personnel && me.personnel.found ? me.personnel : null;

  return (
    <MeContext.Provider value={me}>
      <div className="marking">AJSA RESTRICTED</div>
      <header className="top">
        <Link to="/" className="brand">
          <span className="org">Allied Joint Support Agency · Logistics Directorate</span>
          Exercise Logistics Portal
        </Link>
        <div className="who">
          <strong>{me.name}</strong>
          <span>{clearance ? `${clearance.rank}, ${clearance.unit}` : me.username}</span>
          <button className="link" onClick={signOut}>Sign out</button>
        </div>
      </header>
      <nav className="tabs">
        <NavLink to="/" end>Exercises</NavLink>
        <NavLink to="/requests/new">New request</NavLink>
        <NavLink to="/convoys">Convoys</NavLink>
      </nav>
      {clearance && !clearance.clearanceValid && (
        <div className="banner warn">
          Your personnel security clearance is recorded as {clearance.clearanceStatus}. You can view requests but
          cannot raise new ones. Contact the Vetting Section.
        </div>
      )}
      <main>
        <Routes>
          <Route path="/" element={<Dashboard />} />
          <Route path="/exercises/:id" element={<Exercise />} />
          <Route path="/requests/new" element={<NewRequest />} />
          <Route path="/requests/:id" element={<RequestDetail />} />
          <Route path="/convoys" element={<Convoys />} />
          <Route path="*" element={<p>Page not found.</p>} />
        </Routes>
      </main>
      <footer>Logistics Directorate · ext. 4310 · logistics@ajsa.int · ELP 0.9.2</footer>
    </MeContext.Provider>
  );
}

export function StatusPill({ status }) {
  return <span className={`pill pill-${String(status).toLowerCase()}`}>{String(status).replace('_', ' ')}</span>;
}

export function formatDate(value) {
  if (!value) return '';
  const plain = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value);
  const date = plain ? new Date(Number(plain[1]), Number(plain[2]) - 1, Number(plain[3])) : new Date(value);
  return date.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' });
}

export function formatDateTime(value) {
  if (!value) return '';
  return new Date(value).toLocaleString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' });
}
