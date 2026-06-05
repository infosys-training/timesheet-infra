/**
 * Token Bridge Route – SAML assertion → Cloud OAuth2 token exchange.
 *
 * Endpoints:
 *   POST /auth/token-bridge/exchange  – Exchange SAML assertion for cloud token
 *   GET  /auth/token-bridge/status    – Check token bridge health
 */

const express = require('express');
const axios = require('axios');

function tokenBridgeRouter(logger) {
  const router = express.Router();

  const STS_ENDPOINTS = {
    aws: process.env.AWS_STS_ENDPOINT || 'https://sts.amazonaws.com',
    azure: process.env.AZURE_TOKEN_ENDPOINT
      || `https://login.microsoftonline.com/${process.env.AZURE_TENANT_ID}/oauth2/v2.0/token`,
    gcp: process.env.GCP_STS_ENDPOINT || 'https://sts.googleapis.com/v1/token',
  };

  // In-memory token cache
  const tokenCache = new Map();
  const CACHE_TTL = parseInt(process.env.TOKEN_CACHE_TTL || '3600', 10) * 1000;

  /**
   * POST /exchange
   * Body: { samlAssertion: string, provider: 'aws' | 'azure' | 'gcp' }
   */
  router.post('/exchange', async (req, res) => {
    const { samlAssertion, provider } = req.body;

    if (!samlAssertion || !provider) {
      return res.status(400).json({
        error: 'invalid_request',
        message: 'samlAssertion and provider are required',
      });
    }

    if (!STS_ENDPOINTS[provider]) {
      return res.status(400).json({
        error: 'unsupported_provider',
        message: `Supported providers: ${Object.keys(STS_ENDPOINTS).join(', ')}`,
      });
    }

    // Check cache
    const cacheKey = `${provider}:${hashString(samlAssertion)}`;
    const cached = tokenCache.get(cacheKey);
    if (cached && Date.now() < cached.expiresAt) {
      logger.debug('Returning cached token', { provider });
      return res.json(cached.data);
    }

    try {
      let tokenResponse;

      switch (provider) {
        case 'aws':
          tokenResponse = await exchangeWithAws(samlAssertion);
          break;
        case 'azure':
          tokenResponse = await exchangeWithAzure(samlAssertion);
          break;
        case 'gcp':
          tokenResponse = await exchangeWithGcp(samlAssertion);
          break;
      }

      // Cache the response
      tokenCache.set(cacheKey, {
        data: tokenResponse,
        expiresAt: Date.now() + CACHE_TTL,
      });

      // Clean up expired entries periodically
      if (tokenCache.size > 1000) {
        pruneCache();
      }

      logger.info('Token exchange successful', { provider });
      res.json(tokenResponse);

    } catch (err) {
      logger.error('Token exchange failed', {
        provider,
        error: err.message,
        status: err.response?.status,
      });

      res.status(err.response?.status || 500).json({
        error: 'token_exchange_failed',
        message: err.message,
      });
    }
  });

  /**
   * GET /status
   */
  router.get('/status', async (req, res) => {
    const status = {};

    for (const [provider, endpoint] of Object.entries(STS_ENDPOINTS)) {
      try {
        await axios.head(endpoint, { timeout: 5000 });
        status[provider] = 'reachable';
      } catch {
        status[provider] = 'unreachable';
      }
    }

    res.json({ status, cacheSize: tokenCache.size });
  });

  // ─── Provider-specific exchange functions ──────────────────────────

  async function exchangeWithAws(samlAssertion) {
    const params = new URLSearchParams({
      Action: 'AssumeRoleWithSAML',
      Version: '2011-06-15',
      RoleArn: process.env.AWS_ROLE_ARN,
      PrincipalArn: process.env.AWS_SAML_PROVIDER_ARN,
      SAMLAssertion: samlAssertion,
      DurationSeconds: process.env.AWS_SESSION_DURATION || '3600',
    });

    const response = await axios.post(STS_ENDPOINTS.aws, params.toString(), {
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    });

    return {
      provider: 'aws',
      token_type: 'aws_sts',
      credentials: response.data,
    };
  }

  async function exchangeWithAzure(samlAssertion) {
    const params = new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:saml2-bearer',
      client_id: process.env.AZURE_CLIENT_ID,
      client_secret: process.env.AZURE_CLIENT_SECRET,
      assertion: samlAssertion,
      scope: process.env.AZURE_SCOPE || 'https://management.azure.com/.default',
    });

    const response = await axios.post(STS_ENDPOINTS.azure, params.toString(), {
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    });

    return {
      provider: 'azure',
      token_type: 'bearer',
      access_token: response.data.access_token,
      expires_in: response.data.expires_in,
    };
  }

  async function exchangeWithGcp(samlAssertion) {
    const body = {
      grant_type: 'urn:ietf:params:oauth:grant-type:token-exchange',
      subject_token_type: 'urn:ietf:params:oauth:token-type:saml2',
      subject_token: samlAssertion,
      requested_token_type: 'urn:ietf:params:oauth:token-type:access_token',
      audience: process.env.GCP_WORKFORCE_POOL_PROVIDER,
      scope: 'https://www.googleapis.com/auth/cloud-platform',
    };

    const response = await axios.post(STS_ENDPOINTS.gcp, body, {
      headers: { 'Content-Type': 'application/json' },
    });

    return {
      provider: 'gcp',
      token_type: response.data.token_type,
      access_token: response.data.access_token,
      expires_in: response.data.expires_in_seconds,
    };
  }

  // ─── Helpers ────────────────────────────────────────────────────────

  function hashString(str) {
    const crypto = require('crypto');
    return crypto.createHash('sha256').update(str).digest('hex').slice(0, 16);
  }

  function pruneCache() {
    const now = Date.now();
    for (const [key, value] of tokenCache.entries()) {
      if (now >= value.expiresAt) {
        tokenCache.delete(key);
      }
    }
  }

  return router;
}

module.exports = { tokenBridgeRouter };
