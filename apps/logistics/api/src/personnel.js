// Client for the Clearance & Duty Travel Register personnel web service (SOAP 1.1).
const axios = require('axios');
const xml2js = require('xml2js');
const config = require('./config');

const cache = new Map();

function envelope(staffId) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:per="http://cdtr.ajsa.int/personnel">
  <soapenv:Body>
    <per:GetPersonnelRecord>
      <staffId>${staffId}</staffId>
    </per:GetPersonnelRecord>
  </soapenv:Body>
</soapenv:Envelope>`;
}

async function getPersonnelRecord(staffId) {
  const hit = cache.get(staffId);
  if (hit && hit.expires > Date.now()) {
    return hit.record;
  }

  const response = await axios.post(config.personnel.url, envelope(staffId), {
    headers: { 'Content-Type': 'text/xml; charset=utf-8', SOAPAction: '""' },
    auth: { username: config.personnel.user, password: config.personnel.password },
    timeout: 8000,
  });

  const parsed = await xml2js.parseStringPromise(response.data, {
    explicitArray: false,
    tagNameProcessors: [xml2js.processors.stripPrefix],
  });
  const ret = parsed.Envelope.Body.GetPersonnelRecordResponse.return;

  const record = {
    found: ret.found === 'true',
    staffId: ret.staffId,
    serviceNumber: ret.serviceNumber,
    fullName: ret.fullName,
    rank: ret.rank,
    unit: ret.unit,
    nationality: ret.nationality,
    email: ret.email,
    clearanceLevel: ret.clearanceLevel,
    clearanceStatus: ret.clearanceStatus,
    clearanceExpires: ret.clearanceExpires,
    clearanceValid: ret.clearanceValid === 'true',
  };

  cache.set(staffId, { record, expires: Date.now() + config.personnel.cacheSeconds * 1000 });
  return record;
}

module.exports = { getPersonnelRecord };
