/**
 * Passport.js JWT Strategy – Validate cloud-issued OAuth2 tokens.
 *
 * Supports tokens from Azure AD, AWS Cognito, GCP, or any OIDC-compliant issuer.
 * Used for API authentication after initial SAML/LDAP login and token exchange.
 */

const { Strategy: JwtStrategy, ExtractJwt } = require('passport-jwt');
const axios = require('axios');

// JWKS cache
let jwksCache = null;
let jwksCacheExpiry = 0;

async function getSigningKey(header, callback) {
  const jwksUri = process.env.JWKS_URI
    || `${process.env.JWT_ISSUER}/.well-known/jwks.json`;

  try {
    const now = Date.now();
    if (!jwksCache || now > jwksCacheExpiry) {
      const response = await axios.get(jwksUri);
      jwksCache = response.data;
      jwksCacheExpiry = now + 3600000; // Cache for 1 hour
    }

    const key = jwksCache.keys.find(k => k.kid === header.kid);
    if (!key) {
      return callback(new Error(`Signing key not found for kid: ${header.kid}`));
    }

    // Convert JWK to PEM
    const pem = jwkToPem(key);
    callback(null, pem);
  } catch (err) {
    callback(err);
  }
}

function jwkToPem(jwk) {
  // Simplified – in production use 'jwk-to-pem' or 'jose' library
  const crypto = require('crypto');
  const keyObject = crypto.createPublicKey({ key: jwk, format: 'jwk' });
  return keyObject.export({ type: 'spki', format: 'pem' });
}

function configureJwtStrategy(passport, logger) {
  const options = {
    jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
    secretOrKeyProvider: getSigningKey,
    issuer: process.env.JWT_ISSUER || '',
    audience: process.env.JWT_AUDIENCE || '',
    algorithms: ['RS256', 'RS384', 'RS512'],
  };

  passport.use(new JwtStrategy(options, (payload, done) => {
    try {
      const user = {
        id: payload.sub,
        email: payload.email || payload.upn || payload.preferred_username,
        displayName: payload.name || payload.preferred_username,
        groups: extractGroupsFromJwt(payload),
        scopes: (payload.scp || payload.scope || '').split(' ').filter(Boolean),
        provider: 'jwt',
        issuer: payload.iss,
        authenticatedAt: new Date().toISOString(),
      };

      logger.info('JWT authentication successful', {
        user: user.id,
        issuer: user.issuer,
      });

      return done(null, user);
    } catch (err) {
      logger.error('JWT validation error', { error: err.message });
      return done(err, false);
    }
  }));
}

function extractGroupsFromJwt(payload) {
  // Check multiple claim formats
  const groupClaims = ['groups', 'cognito:groups', 'roles', 'group'];

  for (const claim of groupClaims) {
    const value = payload[claim];
    if (value) {
      return Array.isArray(value) ? value : [value];
    }
  }

  // Keycloak-style nested claims
  if (payload.realm_access?.roles) {
    return payload.realm_access.roles;
  }

  return [];
}

module.exports = { configureJwtStrategy };
