package com.example.auth;

import java.util.Collection;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

import org.springframework.ldap.core.DirContextOperations;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.ldap.userdetails.LdapUserDetailsMapper;

/**
 * Maps LDAP user attributes and group memberships to Spring Security
 * UserDetails with role mappings consistent with the SAML and JWT paths.
 */
public class HybridUserDetailsMapper extends LdapUserDetailsMapper {

    private final Map<String, String> groupRoleMappings;

    public HybridUserDetailsMapper(Map<String, String> groupRoleMappings) {
        this.groupRoleMappings = groupRoleMappings;
    }

    @Override
    public UserDetails mapUserFromContext(
            DirContextOperations ctx,
            String username,
            Collection<? extends GrantedAuthority> authorities) {

        Set<GrantedAuthority> mappedAuthorities = new HashSet<>();
        mappedAuthorities.add(new SimpleGrantedAuthority("ROLE_USER"));

        for (GrantedAuthority authority : authorities) {
            String groupDn = authority.getAuthority();

            // Map the full DN to a role
            String mappedRole = groupRoleMappings.get(groupDn);
            if (mappedRole != null) {
                mappedAuthorities.add(new SimpleGrantedAuthority(mappedRole));
            }

            // Also try matching just the CN
            String cn = extractCn(groupDn);
            if (cn != null) {
                for (Map.Entry<String, String> entry : groupRoleMappings.entrySet()) {
                    if (entry.getKey().contains(cn)) {
                        mappedAuthorities.add(new SimpleGrantedAuthority(entry.getValue()));
                    }
                }
            }

            // Preserve the original group authority
            mappedAuthorities.add(authority);
        }

        return super.mapUserFromContext(ctx, username, mappedAuthorities);
    }

    private String extractCn(String dn) {
        if (dn == null) {
            return null;
        }
        for (String rdn : dn.split(",")) {
            String trimmed = rdn.trim();
            if (trimmed.toUpperCase().startsWith("CN=")) {
                return trimmed.substring(3);
            }
        }
        return null;
    }
}
