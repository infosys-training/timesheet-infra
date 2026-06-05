package com.example.auth;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

/**
 * Token Bridge Service – Exchanges on-prem SAML assertions for cloud
 * OAuth2 access tokens via STS.
 *
 * Supports:
 * <ul>
 *   <li>AWS STS AssumeRoleWithSAML</li>
 *   <li>Azure AD SAML Bearer assertion flow</li>
 *   <li>GCP STS token exchange</li>
 * </ul>
 *
 * Tokens are cached in-memory with TTL to reduce STS calls.
 */
@Service
@ConditionalOnProperty(prefix = "hybrid.identity.token-bridge", name = "enabled", havingValue = "true")
public class TokenBridgeService {

    private static final Logger log = LoggerFactory.getLogger(TokenBridgeService.class);

    private final String stsEndpoint;
    private final String roleArn;
    private final Duration cacheTtl;
    private final RestTemplate restTemplate;
    private final Map<String, CachedToken> tokenCache = new ConcurrentHashMap<>();

    public TokenBridgeService(
            @Value("${hybrid.identity.token-bridge.sts-endpoint}") String stsEndpoint,
            @Value("${hybrid.identity.token-bridge.role-arn:}") String roleArn,
            @Value("${hybrid.identity.token-bridge.cache-ttl-seconds:3600}") int cacheTtlSeconds) {
        this.stsEndpoint = stsEndpoint;
        this.roleArn = roleArn;
        this.cacheTtl = Duration.ofSeconds(cacheTtlSeconds);
        this.restTemplate = new RestTemplate();
    }

    /**
     * Exchange a SAML assertion for a cloud-native OAuth2 token.
     *
     * @param samlAssertion Base64-encoded SAML assertion
     * @param provider      Target cloud provider (aws, azure, gcp)
     * @return OAuth2-compatible token response
     */
    public Map<String, Object> exchangeToken(String samlAssertion, String provider) {
        String cacheKey = provider + ":" + samlAssertion.hashCode();

        CachedToken cached = tokenCache.get(cacheKey);
        if (cached != null && !cached.isExpired()) {
            log.debug("Returning cached token for provider={}", provider);
            return cached.tokenData();
        }

        Map<String, Object> result = switch (provider.toLowerCase()) {
            case "aws" -> exchangeWithAws(samlAssertion);
            case "azure" -> exchangeWithAzure(samlAssertion);
            case "gcp" -> exchangeWithGcp(samlAssertion);
            default -> throw new IllegalArgumentException("Unsupported provider: " + provider);
        };

        tokenCache.put(cacheKey, new CachedToken(result, Instant.now().plus(cacheTtl)));
        return result;
    }

    private Map<String, Object> exchangeWithAws(String samlAssertion) {
        log.info("Exchanging SAML assertion with AWS STS");

        MultiValueMap<String, String> params = new LinkedMultiValueMap<>();
        params.add("Action", "AssumeRoleWithSAML");
        params.add("Version", "2011-06-15");
        params.add("RoleArn", roleArn);
        params.add("PrincipalArn", roleArn.replace(":role/", ":saml-provider/"));
        params.add("SAMLAssertion", samlAssertion);
        params.add("DurationSeconds", String.valueOf(cacheTtl.toSeconds()));

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);

        HttpEntity<MultiValueMap<String, String>> request = new HttpEntity<>(params, headers);

        @SuppressWarnings("unchecked")
        Map<String, Object> response = restTemplate.postForObject(stsEndpoint, request, Map.class);
        return response;
    }

    private Map<String, Object> exchangeWithAzure(String samlAssertion) {
        log.info("Exchanging SAML assertion with Azure AD");

        MultiValueMap<String, String> params = new LinkedMultiValueMap<>();
        params.add("grant_type", "urn:ietf:params:oauth:grant-type:saml2-bearer");
        params.add("assertion", samlAssertion);
        params.add("scope", "https://management.azure.com/.default");

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);

        HttpEntity<MultiValueMap<String, String>> request = new HttpEntity<>(params, headers);

        @SuppressWarnings("unchecked")
        Map<String, Object> response = restTemplate.postForObject(stsEndpoint, request, Map.class);
        return response;
    }

    private Map<String, Object> exchangeWithGcp(String samlAssertion) {
        log.info("Exchanging SAML assertion with GCP STS");

        Map<String, String> body = Map.of(
            "grant_type", "urn:ietf:params:oauth:grant-type:token-exchange",
            "subject_token_type", "urn:ietf:params:oauth:token-type:saml2",
            "subject_token", samlAssertion,
            "requested_token_type", "urn:ietf:params:oauth:token-type:access_token",
            "scope", "https://www.googleapis.com/auth/cloud-platform"
        );

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);

        HttpEntity<Map<String, String>> request = new HttpEntity<>(body, headers);

        @SuppressWarnings("unchecked")
        Map<String, Object> response = restTemplate.postForObject(stsEndpoint, request, Map.class);
        return response;
    }

    private record CachedToken(Map<String, Object> tokenData, Instant expiresAt) {
        boolean isExpired() {
            return Instant.now().isAfter(expiresAt);
        }
    }
}
