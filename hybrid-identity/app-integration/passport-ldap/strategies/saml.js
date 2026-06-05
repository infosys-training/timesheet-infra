/**
 * Passport.js SAML Strategy – Federation with on-prem AD FS.
 *
 * On-prem IdP issues SAML assertions trusted by the cloud application.
 * No user migration needed – auth always hits on-prem AD FS.
 */

const SamlStrategy = require('passport-saml').Strategy;
const fs = require('fs');
const path = require('path');

function configureSamlStrategy(passport, logger) {
  const certPath = process.env.SAML_IDP_CERT_PATH
    || path.join(__dirname, '..', 'certs', 'idp-certificate.pem');

  let idpCert = process.env.SAML_IDP_CERT || '';
  if (!idpCert && fs.existsSync(certPath)) {
    idpCert = fs.readFileSync(certPath, 'utf-8');
  }

  const config = {
    // Service Provider settings
    issuer: process.env.SAML_SP_ENTITY_ID || 'urn:hybrid:cloud:app',
    callbackUrl: process.env.SAML_CALLBACK_URL || 'https://app.example.com/auth/saml/callback',

    // Identity Provider settings (on-prem AD FS)
    entryPoint: process.env.SAML_IDP_SSO_URL
      || 'https://adfs.corp.example.com/adfs/ls/',
    logoutUrl: process.env.SAML_IDP_SLO_URL
      || 'https://adfs.corp.example.com/adfs/ls/?wa=wsignout1.0',
    cert: idpCert,

    // Signing
    signatureAlgorithm: 'sha256',
    digestAlgorithm: 'sha256',

    // Request options
    authnContext: [
      'urn:oasis:names:tc:SAML:2.0:ac:classes:PasswordProtectedTransport',
    ],
    forceAuthn: false,
    disableRequestedAuthnContext: false,

    // Clock skew tolerance (seconds)
    acceptedClockSkewMs: 5000,

    // Attribute mapping
    identifierFormat: 'urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress',
  };

  passport.use(new SamlStrategy(config, (profile, done) => {
    try {
      const user = {
        id: profile.nameID,
        nameID: profile.nameID,
        nameIDFormat: profile.nameIDFormat,
        displayName: profile['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name']
          || profile.displayName
          || profile.nameID,
        email: profile['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress']
          || profile.email
          || profile.nameID,
        groups: extractGroups(profile),
        department: profile['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/department'],
        sessionIndex: profile.sessionIndex,
        provider: 'saml',
        authenticatedAt: new Date().toISOString(),
        // Preserve raw assertion for token bridge
        samlAssertion: profile.getAssertionXml?.() || null,
      };

      logger.info('SAML authentication successful', {
        user: user.id,
        groups: user.groups,
      });

      return done(null, user);
    } catch (err) {
      logger.error('SAML profile mapping error', { error: err.message });
      return done(err);
    }
  }));
}

function extractGroups(profile) {
  // AD FS can send groups in various claim types
  const groupClaims = [
    'http://schemas.xmlsoap.org/claims/Group',
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/groups',
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/role',
    'groups',
    'memberOf',
  ];

  for (const claim of groupClaims) {
    const value = profile[claim];
    if (value) {
      return Array.isArray(value) ? value : [value];
    }
  }

  return [];
}

module.exports = { configureSamlStrategy };
