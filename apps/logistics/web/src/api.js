import { accessToken } from './auth';

const BASE = '/logistics/api';

async function call(method, path, body) {
  const token = await accessToken();
  const response = await fetch(BASE + path, {
    method,
    headers: {
      Authorization: `Bearer ${token}`,
      ...(body ? { 'Content-Type': 'application/json' } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const error = new Error(data.error || `Request failed (${response.status})`);
    error.status = response.status;
    error.fields = data.fields;
    throw error;
  }
  return data;
}

export const api = {
  me: () => call('GET', '/me'),
  exercises: () => call('GET', '/exercises'),
  exercise: (id) => call('GET', `/exercises/${id}`),
  requests: (query = {}) => call('GET', `/requests?${new URLSearchParams(query)}`),
  request: (id) => call('GET', `/requests/${id}`),
  createRequest: (body) => call('POST', '/requests', body),
  setStatus: (id, status, note) => call('POST', `/requests/${id}/status`, { status, note }),
  saveShipment: (id, body) => call('PUT', `/requests/${id}/shipment`, body),
  shipments: () => call('GET', '/shipments'),
  personnel: (username) => call('GET', `/personnel/${encodeURIComponent(username)}`),
};
