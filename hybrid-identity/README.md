# Hybrid Identity Infrastructure-as-Code

Multi-cloud IaC (Terraform + CloudFormation) for federating on-premises Active Directory with Azure AD, AWS IAM, and Google Cloud Identity. Includes application-level auth integration and network plumbing.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           ON-PREMISES                                       │
│                                                                             │
│  ┌──────────────┐    ┌─────────────┐    ┌──────────────────┐               │
│  │   Active      │    │   AD FS     │    │   GCDS Agent     │               │
│  │   Directory   │◄──►│   (SAML IdP)│    │   (Directory     │               │
│  │   Domain      │    │             │    │    Sync)          │               │
│  │   Services    │    └──────┬──────┘    └────────┬─────────┘               │
│  └───────┬───────┘           │                    │                         │
│          │            SAML Assertions        LDAP/SCIM Sync                 │
│          │                   │                    │                         │
└──────────┼───────────────────┼────────────────────┼─────────────────────────┘
           │                   │                    │
    ═══════╪═══════════════════╪════════════════════╪══════════════════════════
    VPN / Direct Connect / ExpressRoute / Cloud VPN / Interconnect
    ═══════╪═══════════════════╪════════════════════╪══════════════════════════
           │                   │                    │
┌──────────▼──────────┐ ┌──────▼──────────┐ ┌──────▼──────────────┐
│      AZURE          │ │      AWS        │ │      GCP            │
│                     │ │                 │ │                     │
│ ┌─────────────────┐ │ │ ┌─────────────┐ │ │ ┌─────────────────┐ │
│ │ Azure AD Connect│ │ │ │ AD Connector│ │ │ │ Workforce       │ │
│ │ (Hybrid Sync)   │ │ │ │ (Directory  │ │ │ │ Identity Pool   │ │
│ │                 │ │ │ │  Service)   │ │ │ │ (SAML/OIDC)     │ │
│ └────────┬────────┘ │ │ └──────┬──────┘ │ │ └────────┬────────┘ │
│          │          │ │        │        │ │          │          │
│ ┌────────▼────────┐ │ │ ┌──────▼──────┐ │ │ ┌────────▼────────┐ │
│ │ Azure AD        │ │ │ │ IAM SAML    │ │ │ │ Workload        │ │
│ │ (SAML/OIDC SP)  │ │ │ │ Provider +  │ │ │ │ Identity        │ │
│ │ + Conditional   │ │ │ │ Federated   │ │ │ │ Federation      │ │
│ │   Access        │ │ │ │ IAM Roles   │ │ │ │ + SA Binding    │ │
│ └─────────────────┘ │ │ └─────────────┘ │ │ └─────────────────┘ │
│                     │ │                 │ │                     │
│ ┌─────────────────┐ │ │ ┌─────────────┐ │ │ ┌─────────────────┐ │
│ │ ExpressRoute    │ │ │ │ Direct      │ │ │ │ HA VPN /        │ │
│ │ + VPN Gateway   │ │ │ │ Connect +   │ │ │ │ Cloud           │ │
│ │                 │ │ │ │ VPN Failover│ │ │ │ Interconnect    │ │
│ └─────────────────┘ │ │ └─────────────┘ │ │ └─────────────────┘ │
└─────────────────────┘ └─────────────────┘ └─────────────────────┘

                    ┌─────────────────────────┐
                    │    APPLICATION LAYER     │
                    │                         │
                    │ ┌─────────────────────┐ │
                    │ │ API Gateway / Nginx  │ │
                    │ │ (Token Validation)   │ │
                    │ └──────────┬──────────┘ │
                    │            │            │
                    │ ┌──────────▼──────────┐ │
                    │ │ Token Bridge        │ │
                    │ │ (SAML → OAuth2)     │ │
                    │ └──────────┬──────────┘ │
                    │            │            │
                    │ ┌──────────▼──────────┐ │
                    │ │ Spring Security SAML│ │
                    │ │ Passport.js LDAP    │ │
                    │ │ (SSO Middleware)     │ │
                    │ └─────────────────────┘ │
                    └─────────────────────────┘
```

## Migration Patterns

| Pattern | Description | When to Use | IaC Location |
|---------|-------------|-------------|--------------|
| **Federation** | On-prem IdP issues SAML/OIDC tokens trusted by cloud apps. No user migration needed. | Lift-and-shift; on-prem AD is source of truth | `terraform/{azure,aws,gcp}/federation/` |
| **Hybrid Sync** | AD Connect syncs identities to cloud IdP; auth still hits on-prem. | Gradual migration; need cloud-side user objects | `terraform/azure/ad-connect/`, `terraform/aws/ad-connector/`, `terraform/gcp/directory-sync/` |
| **Token Bridge** | API gateway validates on-prem tokens and issues cloud-native tokens downstream. | Microservices; API-first; zero-trust | `terraform/modules/token-bridge/`, `terraform/aws/api-gateway/` |

## Directory Structure

```
hybrid-identity/
├── README.md
├── terraform/
│   ├── azure/
│   │   ├── ad-connect/          # Azure AD Connect VM + hybrid join
│   │   ├── expressroute/        # ExpressRoute + VPN gateway
│   │   └── federation/          # SAML SP + claims mapping + B2B
│   ├── aws/
│   │   ├── ad-connector/        # AWS Directory Service AD Connector
│   │   ├── direct-connect/      # Direct Connect + VPN failover
│   │   ├── federation/          # SAML/OIDC IdP + federated IAM roles
│   │   └── api-gateway/         # API GW with JWT + SAML authorizers
│   ├── gcp/
│   │   ├── directory-sync/      # Workforce Identity + GCDS SA
│   │   ├── vpn/                 # HA VPN + Cloud Router BGP
│   │   └── federation/          # Workload Identity Federation
│   └── modules/
│       ├── token-bridge/        # SAML → STS token exchange Lambda
│       └── network/             # Shared port/CIDR definitions
├── cloudformation/
│   └── aws-ad-connector.yaml    # CFN alternative for AWS components
├── app-integration/
│   ├── spring-security-saml/    # Java SSO middleware
│   │   ├── pom.xml
│   │   └── src/main/
│   │       ├── java/com/example/auth/
│   │       │   ├── HybridSecurityConfig.java
│   │       │   ├── HybridJwtConverter.java
│   │       │   ├── HybridUserDetailsMapper.java
│   │       │   └── TokenBridgeService.java
│   │       └── resources/
│   │           └── application.yml
│   └── passport-ldap/           # Node.js SSO middleware
│       ├── package.json
│       ├── index.js
│       ├── strategies/
│       │   ├── ldap.js
│       │   ├── saml.js
│       │   └── jwt.js
│       └── routes/
│           └── token-bridge.js
└── api-gateway/
    ├── nginx/
    │   └── nginx-hybrid-auth.conf   # Nginx reverse proxy + mTLS
    └── kong/
        └── kong-hybrid-auth.yml     # Kong declarative config
```

## Prerequisites

### On-Premises

- **Active Directory Domain Services (AD DS)** – Running domain controllers
- **AD FS** (or equivalent SAML/OIDC IdP) – Issues tokens for federation
- **GCDS Agent** (for GCP sync) – Java agent installed on domain-joined server
- **Network** – VPN concentrator or Direct Connect/ExpressRoute peering configured

### Cloud Accounts

- **Azure** – Subscription + Azure AD tenant with Global Admin
- **AWS** – Account with IAM admin permissions
- **GCP** – Project with Organization, Cloud Identity enabled

### Tools

- Terraform >= 1.5
- AWS CLI v2 (for CloudFormation)
- Azure CLI (for AzureAD provider auth)
- gcloud CLI (for GCP provider auth)

## Quick Start

### 1. Choose Your Pattern

```bash
cd hybrid-identity/terraform

# Federation only (fastest, no user sync):
cd aws/federation   # or azure/federation, gcp/federation

# Hybrid sync (gradual migration):
cd azure/ad-connect # or aws/ad-connector, gcp/directory-sync

# Token bridge (API-first):
cd ../modules/token-bridge
```

### 2. Create a `terraform.tfvars` File

Each stack has a `variables.tf` with documented inputs. Example for AWS federation:

```hcl
# terraform/aws/federation/terraform.tfvars
prefix                 = "myorg"
saml_metadata_document = file("path/to/adfs-metadata.xml")
enable_oidc            = true
oidc_provider_url      = "https://adfs.corp.example.com/adfs"
oidc_client_ids        = ["api://hybrid-identity"]
admin_saml_subjects    = ["*@admins.corp.example.com"]
developer_saml_subjects = ["*@dev.corp.example.com"]
```

### 3. Deploy

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### 4. Configure Application Auth

**Spring Security SAML** (Java):
```bash
cd app-integration/spring-security-saml
mvn spring-boot:run \
  -DADFS_METADATA_URL=https://adfs.corp.example.com/FederationMetadata/2007-06/FederationMetadata.xml \
  -DLDAP_BIND_PASSWORD=<password>
```

**Passport.js LDAP** (Node.js):
```bash
cd app-integration/passport-ldap
npm install
LDAP_URL=ldaps://dc1.corp.example.com:636 \
LDAP_BIND_PASSWORD=<password> \
npm start
```

## Network Connectivity

All identity traffic (LDAP, Kerberos, SAML, OIDC) must flow over private connectivity:

| Cloud | Connectivity | Terraform Location | Failover |
|-------|-------------|-------------------|----------|
| Azure | ExpressRoute | `terraform/azure/expressroute/` | VPN Gateway (built-in) |
| AWS | Direct Connect | `terraform/aws/direct-connect/` | Site-to-Site VPN |
| GCP | HA VPN | `terraform/gcp/vpn/` | Dual tunnels w/ BGP |

### Required Firewall Ports

See `terraform/modules/network/` for the canonical list. Key ports:

| Port | Protocol | Service |
|------|----------|---------|
| 389 | TCP/UDP | LDAP |
| 636 | TCP | LDAPS |
| 88 | TCP/UDP | Kerberos |
| 53 | TCP/UDP | DNS |
| 443 | TCP | HTTPS (SAML/OIDC) |
| 445 | TCP | SMB/CIFS |
| 3268/3269 | TCP | Global Catalog |

## Token Bridge Flow

```
┌──────────┐    SAML Assertion    ┌──────────────┐    STS Call    ┌─────────┐
│  On-Prem │ ──────────────────► │  API Gateway  │ ─────────────► │  Cloud  │
│  App     │                     │  (validates)  │               │  STS    │
│          │ ◄────────────────── │              │ ◄───────────── │         │
│          │    OAuth2 Token     │              │  Temp Creds    │         │
└──────────┘                     └──────────────┘               └─────────┘
```

1. On-prem app authenticates user via AD FS → receives SAML assertion
2. App sends assertion to API Gateway token exchange endpoint
3. API Gateway Lambda validates assertion (issuer, audience, signature)
4. Lambda calls cloud STS (`AssumeRoleWithSAML` / GCP `token exchange`)
5. Returns cloud-native OAuth2 token to on-prem app
6. On-prem app uses cloud token to call cloud APIs

## Security Considerations

- **No long-lived credentials** – Token bridge uses STS temporary credentials
- **mTLS on gateway** – On-prem ↔ cloud communication uses mutual TLS
- **Audit logging** – All federation events logged (CloudTrail, Azure Diagnostic, GCP Audit)
- **Conditional access** – Azure AD policies enforce device compliance + trusted locations
- **Rate limiting** – Auth endpoints protected against brute-force
- **Least privilege** – Federated roles scoped by SAML attribute conditions

## CloudFormation

For AWS-only deployments, `cloudformation/aws-ad-connector.yaml` provides:
- VPC + subnets + security groups
- AD Connector (Directory Service)
- SAML Identity Provider
- Federated IAM roles (Admin + ReadOnly)
- CloudWatch monitoring + VPC flow logs

```bash
aws cloudformation deploy \
  --template-file cloudformation/aws-ad-connector.yaml \
  --stack-name hybrid-identity \
  --parameter-overrides \
    ADDomainName=corp.example.com \
    DNSServerIP1=10.0.1.10 \
    DNSServerIP2=10.0.1.11 \
    ADServiceAccountPassword=<password> \
    SAMLMetadataDocument="$(cat adfs-metadata.xml)" \
  --capabilities CAPABILITY_NAMED_IAM
```

## Monitoring

Each Terraform stack includes:
- **CloudWatch / Azure Monitor / GCP Monitoring** alarms for connectivity health
- **VPC Flow Logs / NSG Logs** for network audit
- **CloudTrail / Azure Diagnostic / GCP Audit** for federation event tracking
- **CloudWatch Dashboard** (token bridge) for exchange metrics
