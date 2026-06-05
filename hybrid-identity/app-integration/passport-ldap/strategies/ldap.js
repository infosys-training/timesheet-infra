/**
 * Passport.js LDAP Strategy – Direct bind to on-prem Active Directory.
 *
 * Connects over LDAPS (port 636) through VPN/Direct Connect.
 * Maps AD group memberships to application roles.
 */

const LdapStrategy = require('passport-ldapauth');

function configureLdapStrategy(passport, logger) {
  const config = {
    server: {
      // On-prem AD domain controllers (via VPN/Direct Connect)
      url: process.env.LDAP_URL || 'ldaps://dc1.corp.example.com:636',
      // Bind DN for the service account
      bindDN: process.env.LDAP_BIND_DN || 'CN=svc-app,OU=ServiceAccounts,DC=corp,DC=example,DC=com',
      bindCredentials: process.env.LDAP_BIND_PASSWORD,
      // User search
      searchBase: process.env.LDAP_SEARCH_BASE || 'OU=Users,DC=corp,DC=example,DC=com',
      searchFilter: process.env.LDAP_SEARCH_FILTER || '(sAMAccountName={{username}})',
      searchAttributes: [
        'dn', 'cn', 'sAMAccountName', 'mail', 'displayName',
        'memberOf', 'department', 'title',
      ],
      // Group search
      groupSearchBase: process.env.LDAP_GROUP_BASE || 'OU=Groups,DC=corp,DC=example,DC=com',
      groupSearchFilter: '(member={{dn}})',
      groupSearchAttributes: ['dn', 'cn'],
      // TLS options for LDAPS
      tlsOptions: {
        rejectUnauthorized: process.env.LDAP_TLS_REJECT_UNAUTH !== 'false',
      },
      // Timeouts
      connectTimeout: parseInt(process.env.LDAP_CONNECT_TIMEOUT || '5000', 10),
      timeout: parseInt(process.env.LDAP_TIMEOUT || '10000', 10),
    },
    // Don't fail immediately if LDAP is unavailable (graceful degradation)
    handleErrorsAsFailures: true,
    failureErrorCallback: (err) => {
      logger.error('LDAP authentication error', {
        message: err.message,
        code: err.code,
      });
    },
  };

  passport.use(new LdapStrategy(config, (user, done) => {
    try {
      // Map AD attributes to normalized user object
      const normalizedUser = {
        id: user.sAMAccountName,
        dn: user.dn,
        cn: user.cn,
        displayName: user.displayName,
        mail: user.mail,
        department: user.department,
        title: user.title,
        // Extract group CNs from memberOf DNs
        groups: (user.memberOf || []).map(dn => {
          const match = dn.match(/^CN=([^,]+)/i);
          return match ? match[1] : dn;
        }),
        memberOf: user.memberOf || [],
        provider: 'ldap',
        authenticatedAt: new Date().toISOString(),
      };

      logger.info('LDAP authentication successful', {
        user: normalizedUser.id,
        groups: normalizedUser.groups,
      });

      return done(null, normalizedUser);
    } catch (err) {
      logger.error('LDAP user mapping error', { error: err.message });
      return done(err);
    }
  }));
}

module.exports = { configureLdapStrategy };
