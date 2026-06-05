/**
 * Hybrid Identity – Passport.js Middleware
 *
 * Three authentication strategies:
 *   1. LDAP – Direct bind to on-prem AD (via VPN/Direct Connect)
 *   2. SAML – SSO with on-prem AD FS
 *   3. JWT  – Validate cloud-issued OAuth2 tokens
 *
 * Plus a token bridge endpoint for SAML → OAuth2 token exchange.
 */

const express = require('express');
const session = require('express-session');
const passport = require('passport');
const helmet = require('helmet');
const cors = require('cors');
const winston = require('winston');

const { configureLdapStrategy } = require('./strategies/ldap');
const { configureSamlStrategy } = require('./strategies/saml');
const { configureJwtStrategy } = require('./strategies/jwt');
const { tokenBridgeRouter } = require('./routes/token-bridge');

const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [new winston.transports.Console()],
});

const app = express();

// Middleware
app.use(helmet());
app.use(cors({ origin: process.env.CORS_ORIGINS?.split(',') || '*' }));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(session({
  secret: process.env.SESSION_SECRET || 'hybrid-identity-secret',
  resave: false,
  saveUninitialized: false,
  cookie: {
    secure: process.env.NODE_ENV === 'production',
    maxAge: 8 * 60 * 60 * 1000, // 8 hours
    httpOnly: true,
    sameSite: 'lax',
  },
}));

app.use(passport.initialize());
app.use(passport.session());

// Configure authentication strategies
configureLdapStrategy(passport, logger);
configureSamlStrategy(passport, logger);
configureJwtStrategy(passport, logger);

// Serialize / deserialize user across sessions
passport.serializeUser((user, done) => {
  done(null, {
    id: user.id || user.nameID || user.dn,
    displayName: user.displayName || user.cn,
    email: user.mail || user.email,
    groups: user.groups || user.memberOf || [],
    provider: user.provider,
  });
});

passport.deserializeUser((user, done) => done(null, user));

// ─── Routes ────────────────────────────────────────────────────────────

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', strategies: ['ldap', 'saml', 'jwt'] });
});

// LDAP login
app.post('/auth/ldap',
  passport.authenticate('ldapauth', { failureRedirect: '/auth/failure' }),
  (req, res) => {
    logger.info(`LDAP login: ${req.user.id}`);
    res.json({ user: req.user, token_type: 'session' });
  }
);

// SAML SSO initiation
app.get('/auth/saml', passport.authenticate('saml'));

// SAML ACS (Assertion Consumer Service) callback
app.post('/auth/saml/callback',
  passport.authenticate('saml', { failureRedirect: '/auth/failure' }),
  (req, res) => {
    logger.info(`SAML login: ${req.user.id}`);
    res.redirect(process.env.POST_LOGIN_REDIRECT || '/');
  }
);

// SAML metadata (for IdP configuration)
app.get('/auth/saml/metadata', (req, res) => {
  const strategy = passport._strategy('saml');
  res.type('application/xml');
  res.send(strategy.generateServiceProviderMetadata(null, null));
});

// JWT-protected API endpoint
app.get('/api/profile',
  passport.authenticate('jwt', { session: false }),
  (req, res) => {
    res.json({ user: req.user });
  }
);

// Token bridge (SAML → OAuth2)
app.use('/auth/token-bridge', tokenBridgeRouter(logger));

// Auth failure handler
app.get('/auth/failure', (req, res) => {
  res.status(401).json({ error: 'authentication_failed' });
});

// Logout
app.post('/auth/logout', (req, res) => {
  req.logout((err) => {
    if (err) {
      logger.error('Logout error', err);
      return res.status(500).json({ error: 'logout_failed' });
    }
    req.session.destroy();
    res.json({ status: 'logged_out' });
  });
});

// Authorization middleware factory
function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.isAuthenticated()) {
      return res.status(401).json({ error: 'not_authenticated' });
    }
    const userGroups = req.user.groups || [];
    const hasRole = roles.some(role =>
      userGroups.includes(role) || userGroups.some(g => g.includes(role))
    );
    if (!hasRole) {
      return res.status(403).json({ error: 'insufficient_permissions' });
    }
    next();
  };
}

// Example protected routes
app.get('/admin', requireRole('App-Admins', 'ADMIN'), (req, res) => {
  res.json({ message: 'Admin access granted', user: req.user });
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  logger.info(`Hybrid Identity server listening on port ${PORT}`);
});

module.exports = { app, requireRole };
