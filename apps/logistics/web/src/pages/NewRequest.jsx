import React, { useContext, useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { api } from '../api';
import { MeContext } from '../App.jsx';

const UNITS = {
  FUEL: ['litres'],
  RATIONS: ['packs', 'bottles', 'pallets'],
  TRANSPORT: ['vehicles', 'containers', 'coaches', 'pallets'],
};

export default function NewRequest() {
  const me = useContext(MeContext);
  const navigate = useNavigate();
  const [search] = useSearchParams();
  const [exercises, setExercises] = useState([]);
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);
  const [form, setForm] = useState({
    exerciseId: search.get('exercise') || '',
    category: 'FUEL',
    item: '',
    quantity: '',
    unitOfMeasure: 'litres',
    deliveryLocation: '',
    requiredBy: '',
    priority: 'ROUTINE',
    justification: '',
  });

  useEffect(() => {
    api.exercises().then((rows) => {
      const open = rows.filter((e) => e.status !== 'CLOSED');
      setExercises(open);
      setForm((f) => (f.exerciseId ? f : { ...f, exerciseId: open[0] ? String(open[0].id) : '' }));
    });
  }, []);

  const set = (field) => (e) => {
    const value = e.target.value;
    setForm((f) => {
      const next = { ...f, [field]: value };
      if (field === 'category') next.unitOfMeasure = UNITS[value][0];
      return next;
    });
  };

  const submit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError(null);
    try {
      const created = await api.createRequest({ ...form, exerciseId: Number(form.exerciseId), quantity: Number(form.quantity) });
      navigate(`/requests/${created.id}`);
    } catch (err) {
      setError(err.fields ? `${err.message}: ${err.fields.join(', ')}` : err.message);
      setSaving(false);
    }
  };

  const person = me.personnel && me.personnel.found ? me.personnel : null;

  return (
    <>
      <h1>Raise a supply request</h1>
      {person && (
        <p className="muted">
          Raised as {person.rank} {person.fullName}, {person.unit}. Clearance on record: {person.clearanceLevel} ({person.clearanceStatus}).
        </p>
      )}
      {error && <p className="banner error">{error}</p>}
      <form className="form" onSubmit={submit}>
        <label>Exercise
          <select value={form.exerciseId} onChange={set('exerciseId')} required>
            {exercises.map((ex) => <option key={ex.id} value={ex.id}>{ex.code} · {ex.name}</option>)}
          </select>
        </label>
        <label>Category
          <select value={form.category} onChange={set('category')}>
            <option value="FUEL">Fuel</option>
            <option value="RATIONS">Rations and water</option>
            <option value="TRANSPORT">Transport</option>
          </select>
        </label>
        <label>Item
          <input value={form.item} onChange={set('item')} placeholder="e.g. Diesel F-54" required />
        </label>
        <div className="row">
          <label>Quantity
            <input type="number" min="1" step="any" value={form.quantity} onChange={set('quantity')} required />
          </label>
          <label>Unit of measure
            <select value={form.unitOfMeasure} onChange={set('unitOfMeasure')}>
              {UNITS[form.category].map((u) => <option key={u}>{u}</option>)}
            </select>
          </label>
        </div>
        <label>Delivery location
          <input value={form.deliveryLocation} onChange={set('deliveryLocation')} placeholder="Site name and map reference" required />
        </label>
        <div className="row">
          <label>Required by
            <input type="date" value={form.requiredBy} onChange={set('requiredBy')} required />
          </label>
          <label>Priority
            <select value={form.priority} onChange={set('priority')}>
              <option>ROUTINE</option>
              <option>PRIORITY</option>
              <option>URGENT</option>
            </select>
          </label>
        </div>
        <label>Justification
          <textarea value={form.justification} onChange={set('justification')} rows={4} />
        </label>
        <button className="button" type="submit" disabled={saving}>{saving ? 'Submitting…' : 'Submit request'}</button>
      </form>
    </>
  );
}
