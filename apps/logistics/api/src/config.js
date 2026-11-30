module.exports = {
  port: parseInt(process.env.PORT || '3000', 10),
  databaseUrl: process.env.DATABASE_URL,
  oidc: {
    issuer: process.env.OIDC_ISSUER,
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
