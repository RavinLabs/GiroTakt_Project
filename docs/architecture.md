# Task 2 — Architecture, C4 Diagrams, CAF & Well-Architected Design

> **Project:** GiroTakt GmbH — Secure Financial Transaction Platform  
> **Region:** `eu-north-1` (Stockholm, Sweden — EU GDPR data residency + 100% renewable energy)

---

## 0. Payment Flow, Shared Responsibility & Delivery Plan

![Transaction Flow](figures/fig1_transaction_flow.png)

```mermaid
flowchart LR
    C["Merchant / User\n(TLS 1.3 HTTPS)"] --> E["Edge Layer\nRoute 53 + Shield + WAF\n[Target]"]
    E --> A["Compute Layer\nLambda / Auto-Scaled API\n(Validation & IBAN Masking)"]
    A --> D["Encrypted Audit & Data\nS3 (SSE-KMS, Versioned)\n+ DynamoDB / RDS [Target]"]
    A --> M["Monitoring & Audit Plane\nCloudTrail + Flow Logs +\nCloudWatch + Alarm + SNS"]
    M --> ML["ML Threat / Fraud Layer\nGuardDuty / Macie [SCP-Flagged]\nFraud Detector [Phase 2]"]
```

![Shared Responsibility Model](figures/fig2_shared_responsibility.png)

```mermaid
flowchart TB
    subgraph Cust["GiroTakt GmbH - Security IN the Cloud"]
        C1["Synthetic/Customer Data, IBAN Masking & Retention"]
        C2["IAM Users, MFA, Least-Privilege Roles & SCP Design"]
        C3["KMS CMK Policies, Rotation & TLS Enforcement"]
        C4["VPC Subnets, Security Groups, Flow Logs & CloudTrail"]
        C5["Lambda Python Code, Dependency Hygiene & IaC CI/CD"]
    end
    subgraph AWS["AWS - Security OF the Cloud"]
        A1["Global Regions, AZ Power/Cooling & Physical Access"]
        A2["Compute/Storage/Database Hardware & Hypervisors"]
        A3["Managed Control Planes (Lambda Firecracker, S3, KMS HSM)"]
    end
    Cust -->|"Built on top of"| AWS
```

![12-Week Delivery Gantt Chart](figures/fig3_gantt_12weeks.png)

---

## 1. C4 Level 1 — System Context Diagram

```mermaid
flowchart TB
    User["End Users & Merchants\n(Web / Mobile Apps)"]
    Bank["Partner Banks\n(Settlement APIs / ISO 20022)"]
    Admin["DevOps & Security Engineers\n(SSO / MFA + VPN)"]

    Nexa["GiroTakt Transaction Platform\n(AWS eu-north-1)\nTokenized A2A Payments & Audit"]

    SIEM["External Audit / Compliance\n(PCI DSS Evidence Export)"]

    User -->|"HTTPS TLS 1.3\nPayment Requests"| Nexa
    Nexa -->|"mTLS / Encrypted API\nSettlement Instructions"| Bank
    Admin -->|"IAM Identity Center + MFA\nIaC / Ops Access"| Nexa
    Nexa -->|"Read-Only Encrypted Reports"| SIEM
```

---

![C4 Level 1 System Context](figures/fig4_c4_context.png)

## 2. C4 Level 2 — Container & Secure AWS VPC Architecture Diagram

This diagram illustrates the **target defense-in-depth VPC architecture** inside `eu-north-1` (`10.0.0.0/16`) across **two Availability Zones (AZ-a and AZ-b)**. Components marked `[Target Only / Optional]` are toggled `false` by default in Terraform to stay within the **\$1 Free Tier budget**.

```mermaid
flowchart TB
    subgraph External["External Traffic & Edge Security"]
        Client["Merchants / Users"]
        R53["Amazon Route 53\n(DNS + Health Checks)"]
        Shield["AWS Shield Standard\n(L3/L4 DDoS)"]
        WAF["AWS WAF [Target/Optional]\n(OWASP Top 10, Rate Limit)"]
    end

    subgraph Corp["Corporate / Partner Connectivity"]
        OnPrem["Partner Bank / Office"]
        VPN["Site-to-Site VPN [Target/Optional]\n(IPsec Tunnel)"]
    end

    subgraph AWS["AWS Account: GiroTakt Workload (eu-north-1) | VPC: 10.0.0.0/16"]
        IGW["Internet Gateway (IGW)"]

        subgraph AZa["Availability Zone A (eu-north-1a)"]
            PubA["Public Subnet A\n10.0.1.0/24\nALB / NAT GW [Optional]"]
            AppA["Private App Subnet A\n10.0.11.0/24\nTransaction API (EC2/Lambda)"]
            DataA["Private Data Subnet A\n10.0.21.0/24\nDB Primary / Endpoints"]
        end

        subgraph AZb["Availability Zone B (eu-north-1b)"]
            PubB["Public Subnet B\n10.0.2.0/24\nALB / NAT GW [Optional]"]
            AppB["Private App Subnet B\n10.0.12.0/24\nTransaction API (Auto Scaling)"]
            DataB["Private Data Subnet B\n10.0.22.0/24\nDB Standby (Multi-AZ)"]
        end

        subgraph SecGov["Security, Audit, Storage & AI/ML Plane"]
            KMS["AWS KMS\n(CMK, Auto Rotation)"]
            S3["Amazon S3 Audit Bucket\n(SSE-KMS, Versioning, No Public)"]
            CT["AWS CloudTrail\n(API Audit Logs)"]
            FL["VPC Flow Logs\n(Network Traffic Audit)"]
            CW["Amazon CloudWatch\n(Logs, Metrics, Alarms,\nAnomaly Detection)"]
            GD["Amazon GuardDuty\n(ML Threat Detection - 30d Trial)"]
            Macie["Amazon Macie\n(ML PII/PCI Scan - 30d Trial)"]
            SNS["Amazon SNS\n(Security & Billing Alerts)"]
            IAM["AWS IAM\n(Least Privilege + MFA)"]
        end
    end

    Client --> R53 --> Shield --> WAF --> IGW
    OnPrem --> VPN --> AppA
    IGW --> PubA
    IGW --> PubB
    PubA -->|"SG: App Port Only"| AppA
    PubB -->|"SG: App Port Only"| AppB
    AppA -->|"SG: DB Port Only"| DataA
    AppB -->|"SG: DB Port Only"| DataB
    DataA -.->|"Sync Replication"| DataB

    AppA --> S3
    AppB --> S3
    KMS -.->|"Encrypts"| S3
    KMS -.->|"Encrypts"| CW
    KMS -.->|"Encrypts"| DataA

    CT --> S3
    FL --> CW
    CT --> GD
    FL --> GD
    S3 --> Macie
    CW --> SNS
    GD --> SNS
    Macie --> SNS
    IAM -.->|"Governs Access"| AppA
```

---

![C4 Level 2 AWS VPC Architecture](figures/fig5_c4_vpc_architecture.png)

![Mermaid C4 Level 2 VPC Flowchart (Transparent PNG)](figures/fig5b_mermaid_vpc_transparent.png)

## 3. AWS Organizations Multi-Account Blueprint (Target Production)

To satisfy strict **PCI DSS segmentation** and blast-radius isolation:
- **Management Account:** Billing, AWS Organizations SCPs (Service Control Policies), IAM Identity Center (no workload resources).
- **Security & Log Archive Account:** Immutable central S3 buckets for CloudTrail, VPC Flow Logs, GuardDuty delegated admin, and Macie.
- **Non-Prod / Sandbox Account:** Used by developers and for the \$1 Free-Tier PoC.
- **Production CDE (Cardholder Data Environment) Account:** Strictly restricted via SCPs (deny disabling CloudTrail, deny unencrypted S3, deny root usage, restrict regions to `eu-north-1` / `eu-west-1`).

---

## 4. Architecture Decisions (Aligned to Task 2 Sub-Requirements)

### a. Compute
- **Primary PoC Choice:** **AWS Lambda** (Always Free: 1M requests/month) behind API Gateway **and/or** **EC2 `t2.micro`/`t3.micro`** (12-month Free Tier: 750 hrs/month) inside an Auto Scaling Group blueprint.
- **Justification:**
  - **Lambda** enforces zero-server patching, fast cold-start scaling for variable transaction bursts, and per-invocation IAM roles—ideal for stateless transaction validation and PCI DSS minimization of OS attack surface.
  - **Auto Scaling EC2/ECS Fargate (Target Production)** suits long-running ISO 20022 socket connections and predictable high-throughput bank settlements, paired with immutable golden AMIs and Systems Manager Session Manager (zero SSH port 22 exposed!).

### b. Networking
- **3-tier segmented VPC (`10.0.0.0/16`) across 2 AZs:**
  - **Public Subnets (`10.0.1.0/24`, `10.0.2.0/24`):** Load balancer and optional NAT Gateways only.
  - **Private App Subnets (`10.0.11.0/24`, `10.0.12.0/24`):** Compute layer; no public IP addresses assigned.
  - **Private Data Subnets (`10.0.21.0/24`, `10.0.22.0/24`):** Databases with strict ingress from App Security Groups only.
- **Defense-in-Depth Network Controls:**
  - Stateless **Network ACLs (NACLs)** at subnet boundaries + stateful **Security Groups** (least-privilege port chaining: `ALB SG -> App SG -> DB SG`).
  - **Target Production Add-ons (flagged optional in Terraform):** AWS Network Firewall (egress FQDN filtering), NAT Gateways per AZ, Site-to-Site VPN / PrivateLink to partner banks, and AWS WAF + Shield Standard (Shield Advanced as future phase for high-volume DDoS).

### c. Storage, Backup & Disaster Recovery
- **Audit & Evidence Storage:** **Amazon S3** with:
  - Default **SSE-KMS** encryption (customer-managed key with automatic annual rotation).
  - **S3 Block Public Access** enabled on all 4 settings.
  - **Versioning** enabled + lifecycle policy (Standard → Glacier Instant Retrieval → expiration per PCI DSS retention rules).
  - **Target Production:** S3 Object Lock in *Compliance Mode* for immutable 7-year audit logs.
- **Transactional Data Store:** **Amazon DynamoDB** (on-demand / Free Tier 25 GB) for idempotency & tokenized transaction ledger, or **RDS PostgreSQL** (`db.t3.micro` Free Tier in PoC; Multi-AZ in production).
- **Backup & DR Strategy:**
  - **PoC:** Daily automated snapshots + Terraform state reproducibility (`eu-north-1`).
  - **Target Production:** **Warm Standby** across `eu-north-1` (Stockholm) and `eu-west-1` (Ireland) targeting **RPO < 5 min, RTO < 30 min** via AWS Backup cross-region copy and Route 53 failover.

### d. Monitoring, Scaling & AI/ML Anomaly Detection
- **Amazon CloudWatch Logs & Metrics:** Centralized VPC Flow Logs, Lambda/app logs, and custom transaction-latency metrics with strict log retention (e.g., 30 days in PoC to save cost; 1 year+ hot/archive in prod).
- **CloudWatch Anomaly Detection (ML):** Dynamic ML-generated baseline bands detect sudden transaction drops or latency spikes without brittle static thresholds.
- **Auto Scaling Strategy:** Target-tracking policy on CPU/request count per target (scale out fast at >60%, cooldown before scale in).
- **Alerting:** **Amazon SNS** topic notifies the DevOps/Security email on error spikes, unauthorized API calls, or billing thresholds.

### e. Security, Compliance & Defense-in-Depth
1. **Identity Layer:** Root account locked with hardware/virtual MFA and no access keys; IAM roles with least privilege; MFA enforced via IAM policy condition (`aws:MultiFactorAuthPresent`).
2. **Encryption Layer:** KMS CMK encrypts S3, CloudWatch Logs, and databases at rest; TLS 1.2/1.3 enforced for all data in transit (S3 bucket policy denies `aws:SecureTransport: false`).
3. **Auditability Layer:** Multi-region **AWS CloudTrail** logs all API calls and infrastructure changes into the encrypted S3 audit bucket with log-file validation enabled.
4. **AI/ML Security Layer (Free Trials):**
   - **Amazon GuardDuty:** ML-powered threat detection over CloudTrail, VPC Flow Logs, and DNS logs.
   - **Amazon Macie:** ML-powered scanning of S3 audit/test buckets to verify no unmasked PAN/PII data leaked.
5. **Phase 2 Future ML Enhancement:** **Amazon Fraud Detector** / **Amazon SageMaker** real-time transaction fraud scoring pipeline (scores risk 0–1000 before bank settlement).

---

## 5. AWS CAF & Well-Architected Framework (WAF) Mapping

| AWS WAF Pillar | How GiroTakt Satisfies It |
|---|---|
| **Operational Excellence** | 100% Terraform IaC, automated validation, Git version control, runbooks, CloudTrail change tracking |
| **Security** | Least-privilege IAM + MFA, KMS CMK rotation, TLS enforcement, VPC isolation, GuardDuty, Macie, PCI DSS controls |
| **Reliability** | Multi-AZ subnet layout across 2 AZs, health checks, Auto Scaling design, S3 versioning, DR plan |
| **Performance Efficiency** | Serverless Lambda / right-sized compute, DynamoDB low-latency keys, CloudWatch anomaly monitoring |
| **Cost Optimization** | Strict \$1 budget, Free-Tier sizing, AWS Budgets alerts, boolean toggles for paid resources, trial cleanup |
| **Sustainability** | Serverless pay-per-use compute, lifecycle tiering to Glacier, destroying idle PoC resources |

| AWS CAF Perspective | Action Taken in Project |
|---|---|
| **Business** | Aligns PCI DSS compliance and fast settlement with bank partner onboarding |
| **People** | Upskilling plan for 5-engineer team (Terraform, AWS Security Specialty, incident drills) |
| **Governance** | AWS Organizations SCP blueprint, tagging policy, budget guardrails |
| **Platform** | Standardized multi-AZ VPC & IaC module patterns |
| **Security** | Defense-in-depth, zero-trust IAM, continuous ML threat monitoring |
| **Operations** | CloudWatch dashboards, SNS alerting, automated `terraform plan/apply/destroy` |
