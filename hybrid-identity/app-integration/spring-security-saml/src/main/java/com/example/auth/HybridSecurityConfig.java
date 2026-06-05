package com.example.auth;

import java.util.Collection;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.ldap.authentication.BindAuthenticator;
import org.springframework.security.ldap.authentication.LdapAuthenticationProvider;
import org.springframework.security.ldap.search.FilterBasedLdapUserSearch;
import org.springframework.security.ldap.userdetails.DefaultLdapAuthoritiesPopulator;
import org.springframework.security.saml2.provider.service.authentication.OpenSaml4AuthenticationProvider;
import org.springframework.security.saml2.provider.service.authentication.Saml2AuthenticatedPrincipal;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.ldap.core.support.LdapContextSource;

/**
 * Hybrid identity security configuration supporting three auth patterns:
 *
 * <ul>
 *   <li><b>SAML Federation</b> – Primary SSO via on-prem AD FS</li>
 *   <li><b>LDAP Bind</b> – Direct authentication against on-prem AD (fallback)</li>
 *   <li><b>JWT Validation</b> – OAuth2 resource server for API endpoints</li>
 * </ul>
 *
 * SAML attributes are mapped to Spring Security authorities via
 * configurable group-to-role mappings.
 */
@Configuration
@EnableWebSecurity
public class HybridSecurityConfig {

    @Value("${hybrid.identity.ldap.user-search-base}")
    private String userSearchBase;

    @Value("${hybrid.identity.ldap.user-search-filter}")
    private String userSearchFilter;

    @Value("${hybrid.identity.ldap.group-search-base}")
    private String groupSearchBase;

    @Value("${hybrid.identity.ldap.group-search-filter}")
    private String groupSearchFilter;

    @Value("#{${hybrid.identity.ldap.group-role-mappings}}")
    private Map<String, String> groupRoleMappings;

    /**
     * API security chain – OAuth2 JWT resource server for /api/** endpoints.
     * Validates cloud-issued JWTs (Azure AD, AWS Cognito, etc.)
     */
    @Bean
    @Order(1)
    public SecurityFilterChain apiSecurityFilterChain(HttpSecurity http) throws Exception {
        http
            .securityMatcher("/api/**")
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/health").permitAll()
                .requestMatchers("/api/admin/**").hasRole("ADMIN")
                .anyRequest().authenticated()
            )
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(jwt -> jwt
                    .jwtAuthenticationConverter(new HybridJwtConverter(groupRoleMappings))
                )
            )
            .csrf(csrf -> csrf.disable());

        return http.build();
    }

    /**
     * Web security chain – SAML2 Login + LDAP fallback for browser sessions.
     */
    @Bean
    @Order(2)
    public SecurityFilterChain webSecurityFilterChain(
            HttpSecurity http,
            LdapContextSource contextSource) throws Exception {

        OpenSaml4AuthenticationProvider samlProvider = new OpenSaml4AuthenticationProvider();
        samlProvider.setResponseAuthenticationConverter(response -> {
            Saml2AuthenticatedPrincipal principal =
                (Saml2AuthenticatedPrincipal) response.getPrincipal();

            Set<GrantedAuthority> authorities = new HashSet<>();
            authorities.add(new SimpleGrantedAuthority("ROLE_USER"));

            // Map SAML group attributes to Spring roles
            Collection<String> groups = principal.getAttribute("groups");
            if (groups != null) {
                for (String group : groups) {
                    String role = groupRoleMappings.get(group);
                    if (role != null) {
                        authorities.add(new SimpleGrantedAuthority(role));
                    }
                }
            }

            return new org.springframework.security.saml2.provider.service
                .authentication.Saml2Authentication(
                    principal,
                    response.getSaml2Response(),
                    authorities
                );
        });

        http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/login/**", "/error", "/actuator/health/**").permitAll()
                .requestMatchers("/admin/**").hasRole("ADMIN")
                .anyRequest().authenticated()
            )
            .saml2Login(saml2 -> saml2
                .authenticationManager(new ProviderManager(samlProvider))
            )
            .saml2Logout(saml2 -> {})
            .formLogin(form -> form
                .loginPage("/login")
                .permitAll()
            )
            .authenticationProvider(ldapAuthProvider(contextSource));

        return http.build();
    }

    /**
     * LDAP authentication provider – fallback when SAML IdP is unavailable.
     * Binds directly to on-prem AD over LDAPS via VPN/Direct Connect.
     */
    private LdapAuthenticationProvider ldapAuthProvider(LdapContextSource contextSource) {
        FilterBasedLdapUserSearch userSearch =
            new FilterBasedLdapUserSearch(userSearchBase, userSearchFilter, contextSource);

        BindAuthenticator authenticator = new BindAuthenticator(contextSource);
        authenticator.setUserSearch(userSearch);

        DefaultLdapAuthoritiesPopulator authoritiesPopulator =
            new DefaultLdapAuthoritiesPopulator(contextSource, groupSearchBase);
        authoritiesPopulator.setGroupSearchFilter(groupSearchFilter);
        authoritiesPopulator.setSearchSubtree(true);
        authoritiesPopulator.setConvertToUpperCase(false);
        authoritiesPopulator.setRolePrefix("");

        LdapAuthenticationProvider provider =
            new LdapAuthenticationProvider(authenticator, authoritiesPopulator);
        provider.setUserDetailsContextMapper(new HybridUserDetailsMapper(groupRoleMappings));

        return provider;
    }
}
