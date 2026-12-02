// SSO reaches staff under more than one address at some sites (for example a
// second hostname for the same gateway). Tokens from any listed issuer are accepted.
const issuers = [process.env.OIDC_ISSUER]
  .concat((process.env.OIDC_ADDITIONAL_ISSUERS || '').split(','))
  .map((value) => (value || '').trim())
  .filter(Boolean);

module.exports = {
  port: parseInt(process.env.PORT || '3000', 10),
  databaseUrl: process.env.DATABASE_URL,
  oidc: {
    issuers,
    jwksUri: process.env.OIDC_JWKS_URI,
    clientId: process.env.OIDC_CLIENT_ID || 'logistics-portal',
  },
  personnel: {
    url: process.env.PERSONNEL_WS_URL,
    user: process.env.PERSONNEL_WS_USER,
    password: process.env.PERSONNEL_WS_PASSWORD,
    cacheSeconds: 300,
  },
};
