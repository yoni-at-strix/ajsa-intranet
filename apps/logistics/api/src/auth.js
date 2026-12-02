const jwt = require('jsonwebtoken');
const jwksClient = require('jwks-rsa');
const config = require('./config');

const keys = jwksClient({
  jwksUri: config.oidc.jwksUri,
  cache: true,
  cacheMaxAge: 10 * 60 * 1000,
});

function signingKey(header, callback) {
  keys.getSigningKey(header.kid, (err, key) => {
    if (err) return callback(err);
    callback(null, key.getPublicKey());
  });
}

// Validates the SSO access token and attaches the caller to the request.
function requireUser(req, res, next) {
  const header = req.headers.authorization || '';
  if (!header.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Sign-in required' });
  }
  const token = header.slice(7);
  jwt.verify(token, signingKey, { algorithms: ['RS256'], issuer: config.oidc.issuers }, (err, claims) => {
    if (err) {
      return res.status(401).json({ error: 'Invalid or expired session', detail: err.message });
    }
    if (claims.azp !== config.oidc.clientId) {
      return res.status(401).json({ error: 'Token was not issued for this application' });
    }
    const roles = (claims.realm_access && claims.realm_access.roles) || [];
    req.user = {
      username: claims.preferred_username,
      name: claims.name || claims.preferred_username,
      email: claims.email,
      roles,
      isOfficer: roles.includes('logistics-officers'),
      isManager: roles.includes('managers'),
      isAdmin: roles.includes('admins'),
    };
    next();
  });
}

function requireOfficer(req, res, next) {
  if (!req.user.isOfficer && !req.user.isAdmin) {
    return res.status(403).json({ error: 'Logistics Directorate staff only' });
  }
  next();
}

module.exports = { requireUser, requireOfficer };
