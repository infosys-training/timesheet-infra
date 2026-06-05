package com.example.auth;

import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.core.convert.converter.Converter;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;

/**
 * Converts JWT claims from cloud IdPs (Azure AD, AWS Cognito, GCP)
 * into Spring Security authorities using the same group-role mappings
 * as the SAML/LDAP paths.
 *
 * Supports multiple claim formats:
 * <ul>
 *   <li>Azure AD: "groups" claim with object IDs</li>
 *   <li>AWS Cognito: "cognito:groups"</li>
 *   <li>GCP: custom claims via attribute mappings</li>
 * </ul>
 */
public class HybridJwtConverter implements Converter<Jwt, AbstractAuthenticationToken> {

    private static final List<String> GROUP_CLAIM_NAMES = List.of(
        "groups", "cognito:groups", "group", "roles", "realm_access"
    );

    private final Map<String, String> groupRoleMappings;

    public HybridJwtConverter(Map<String, String> groupRoleMappings) {
        this.groupRoleMappings = groupRoleMappings;
    }

    @Override
    public AbstractAuthenticationToken convert(Jwt jwt) {
        Set<GrantedAuthority> authorities = new HashSet<>();
        authorities.add(new SimpleGrantedAuthority("ROLE_USER"));

        for (String claimName : GROUP_CLAIM_NAMES) {
            Object claimValue = jwt.getClaim(claimName);
            if (claimValue == null) {
                continue;
            }

            Collection<String> groups = extractGroups(claimValue);
            for (String group : groups) {
                String mappedRole = groupRoleMappings.get(group);
                if (mappedRole != null) {
                    authorities.add(new SimpleGrantedAuthority(mappedRole));
                }
                // Also add the group directly as an authority
                if (!group.startsWith("ROLE_")) {
                    authorities.add(new SimpleGrantedAuthority("GROUP_" + group));
                }
            }
        }

        // Extract scope-based authorities
        Object scopeClaim = jwt.getClaim("scp");
        if (scopeClaim == null) {
            scopeClaim = jwt.getClaim("scope");
        }
        if (scopeClaim instanceof String scopeStr) {
            for (String scope : scopeStr.split(" ")) {
                authorities.add(new SimpleGrantedAuthority("SCOPE_" + scope));
            }
        }

        return new JwtAuthenticationToken(jwt, authorities, extractPrincipalName(jwt));
    }

    @SuppressWarnings("unchecked")
    private Collection<String> extractGroups(Object claimValue) {
        if (claimValue instanceof Collection) {
            return ((Collection<Object>) claimValue).stream()
                .map(Object::toString)
                .toList();
        }
        if (claimValue instanceof String str) {
            return List.of(str.split(","));
        }
        if (claimValue instanceof Map) {
            // Keycloak-style: realm_access.roles
            Map<String, Object> map = (Map<String, Object>) claimValue;
            Object roles = map.get("roles");
            if (roles instanceof Collection) {
                return ((Collection<Object>) roles).stream()
                    .map(Object::toString)
                    .toList();
            }
        }
        return List.of();
    }

    private String extractPrincipalName(Jwt jwt) {
        // Try common principal claims in order
        for (String claim : List.of("preferred_username", "upn", "email", "sub")) {
            String value = jwt.getClaimAsString(claim);
            if (value != null && !value.isEmpty()) {
                return value;
            }
        }
        return jwt.getSubject();
    }
}
