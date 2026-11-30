import Keycloak from 'keycloak-js';

// Single sign-on is served from the same intranet host under /auth.
export const keycloak = new Keycloak({
  url: `${window.location.origin}/auth`,
  realm: 'ajsa',
  clientId: 'logistics-portal',
});

export async function signIn() {
  const authenticated = await keycloak.init({
    onLoad: 'login-required',
    pkceMethod: 'S256',
    checkLoginIframe: false,
  });
  if (!authenticated) {
    await keycloak.login();
  }
}

export async function accessToken() {
  await keycloak.updateToken(30);
  return keycloak.token;
}

export function signOut() {
  keycloak.logout({ redirectUri: `${window.location.origin}/logistics/` });
}
