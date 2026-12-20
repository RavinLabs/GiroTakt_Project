<p align="center">
  <img src="docs/figures/hero_banner.png" alt="GiroTakt AWS Platform — 3D Isometric Hero Banner" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Terraform-%3E%3D1.5.0-844FBA?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform" />
  <img src="https://img.shields.io/badge/AWS-eu--north--1-232F3E?style=for-the-badge&logo=amazonaws&logoColor=FF9900" alt="AWS eu-north-1" />
  <img src="https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python 3.12" />
  <img src="https://img.shields.io/badge/Security-Checkov%20CI-059669?style=for-the-badge&logo=githubactions&logoColor=white" alt="Checkov CI" />
  <img src="https://img.shields.io/badge/Cost-Free--Tier%20Safe-0EA5E9?style=for-the-badge" alt="Free-Tier Safe" />
  <img src="https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge" alt="MIT License" />
</p>

<p align="center">
  <strong>Automated, defense-in-depth AWS cloud infrastructure for real-time account-to-account (A2A) payment validation.</strong><br/>
  Built with Terraform IaC, AWS Lambda (Python 3.12), KMS encryption, CloudTrail auditing, VPC Flow Logs, and GitHub Actions DevSecOps checks.
</p>

<p align="center">
  <a href="#architecture">Architecture</a> ·
  <a href="#quick-start">Quick Start</a> ·
  <a href="#verified-live-poc-results">Live Results</a> ·
  <a href="#evidence-preview">Screenshots</a> ·
  <a href="#cicd--pre-commit">CI/CD</a> ·
  <a href="docs/README.md">Docs</a> ·
  <a href="SECURITY.md">Security</a>
</p>

---

## Overview

**GiroTakt AWS Platform** is a reproducible, Free-Tier-safe Proof of Concept (PoC) designed to show how a regulated fintech backend can be built cleanly on AWS without leaving expensive always-on services running.

Key engineering goals:
- **Zero-trust network segmentation:** 3-tier VPC across 2 Availability Zones (`eu-north-1a`, `eu-north-1b`) with **0 private subnets routing to the Internet** and **zero SSH port 22 exposure**.
- **Encryption & tamper-evident auditing:** Customer-managed AWS KMS key (`365-day` auto-rotation), SSE-KMS versioned S3 audit bucket with 4/4 Block Public Access, TLS-only bucket policy, multi-region CloudTrail digest validation, and VPC Flow Logs.
- **Serverless validation & data minimization:** Lightweight Python 3.12 AWS Lambda (`1.3 kB` ZIP, zero third-party deps) validates payment JSON, masks IBANs down to the last 4 characters, flags amounts `> EUR 10,000` for manual review, and stores encrypted audit receipts in S3.
- **Honest cost control:** Paid or trial enterprise services (`enable_nat_gateway`, `enable_guardduty`, `enable_macie`, `enable_compute_ec2`) are codified behind boolean Terraform feature flags defaulting to `false`, paired with a `$1.00/mo` AWS Budgets alert.

---

## Architecture

<p align="center">
  <img src="docs/figures/fig5_c4_vpc_architecture.png" alt="C4 Level 2 AWS VPC Defense-in-Depth Architecture" width="100%" />
</p>

> Explore all diagrams in [docs/architecture.md](docs/architecture.md) (including C4 Level 1, Transaction Flow, Shared Responsibility, 12-Week Delivery Gantt Chart, and the transparent Mermaid VPC [PNG](docs/figures/fig5b_mermaid_vpc_transparent.png) / [SVG](docs/figures/fig5b_mermaid_vpc_transparent.svg)).

<details>
<summary><strong>View Payment Lifecycle Diagram (Mermaid)</strong></summary>

```mermaid
flowchart LR
    C["Merchant / User\n(TLS 1.3 HTTPS)"] --> E["Edge Layer\nRoute 53 + Shield + WAF\n[Target]"]
    E --> A["Compute Layer\nLambda / Auto-Scaled API\n(Validation & IBAN Masking)"]
    A --> D["Encrypted Audit & Data\nS3 (SSE-KMS, Versioned)\n+ DynamoDB / RDS [Target]"]
    A --> M["Monitoring & Audit Plane\nCloudTrail + Flow Logs +\nCloudWatch + Alarm + SNS"]
    M --> ML["ML Threat / Fraud Layer\nGuardDuty / Macie [SCP-Flagged]\nFraud Detector [Phase 2]"]
```

</details>

### What Gets Provisioned (`46` Resources in `eu-north-1`)

| Layer | AWS Service | Key Configuration |
|---|---|---|
| **Networking** | VPC, IGW, 6 Subnets, 3 Route Tables, 3 SGs | `10.0.0.0/16` across `eu-north-1a/1b`; SG chain `443 -> 8080 -> 5432`; no SSH `22` |
| **Encryption** | AWS KMS CMK | `alias/girotakt-poc-cmk`, 365-day auto-rotation, scoped key policy |
| **Audit Storage** | Amazon S3 | SSE-KMS, versioning `Enabled`, 4/4 Block Public Access, TLS-only, 30d `GLACIER_IR` lifecycle |
| **Auditing** | CloudTrail + VPC Flow Logs | Multi-region trail w/ digest validation + `ALL` traffic to encrypted CloudWatch Logs (`14d`) |
| **Compute** | AWS Lambda (`python3.12`) | `girotakt-poc-tx-processor`, `128 MB`, `10 s` timeout, least-privilege IAM role |
| **Alerting & Cost** | CloudWatch Alarm + SNS + Budgets | `Errors >= 1` alarm -> encrypted SNS topic; `$1.00/mo` cost guardrail (50% actual / 80% forecast) |

---

## Repository Layout

```text
girotakt-aws-platform/
├── .github/
│   ├── CODEOWNERS                       # Default reviewer ownership (@RavinLabs)
│   ├── dependabot.yml                   # Weekly updates for Terraform & GitHub Actions
│   ├── pull_request_template.md         # Pre-merge DevSecOps checklist
│   ├── ISSUE_TEMPLATE/                  # Bug report & feature request templates
│   └── workflows/terraform-ci.yml       # fmt, validate & Checkov scan on push/PR
├── .editorconfig                        # Consistent indentation across HCL, PY, YAML, MD
├── .pre-commit-config.yaml              # Local pre-commit hooks (tf fmt/validate, black, secret check)
├── .gitignore                           # Blocks *.tfvars, *.tfstate, *.tfplan, .terraform/, *.zip
├── terraform/
│   ├── versions.tf · variables.tf · outputs.tf
│   ├── main.tf                          # VPC, SGs, KMS, S3, CloudTrail, Flow Logs, IAM, SNS, Budget
│   ├── lambda.tf                        # Lambda packaging, least-priv role, encrypted log group, alarm
│   ├── terraform.tfvars.example         # Safe example variables template
│   ├── .terraform.lock.hcl              # Pinned provider hashes (aws v5.100.0, archive v2.8.1)
│   └── lambda/transaction_processor.py  # IBAN masking, validation & SSE-KMS S3 audit writer
├── docs/
│   ├── README.md                        # Docs & figures index
│   ├── architecture.md                  # Full C4 design + embedded PNGs & Mermaid blocks
│   ├── deployment-guide.md              # Step-by-step PoC guide + all 11 screenshots side-by-side
│   └── figures/                         # Hero banner, infographics, Gantt, C4 SVG/PNG & benchmarks
├── evidence/
│   ├── screenshots/                     # 11 verified AWS Console PNG captures
│   ├── cli_evidence/                    # 13 live AWS CLI JSON exports (01..13)
│   ├── TX-1001.json · TX-1002.json      # Real masked S3 audit receipts
│   ├── log-events-viewer-result.csv     # CloudWatch Lambda timing export
│   └── girotakt-poc-tx-processor.yaml   # Exported Lambda metadata
├── LICENSE · SECURITY.md · CONTRIBUTING.md · CHANGELOG.md
└── README.md
```

---

## Quick Start

### Prerequisites
- **Terraform** `>= 1.5.0` (tested on `v1.17.3`)
- **AWS CLI v2** (tested on `v2.44.4`) authenticated via a **non-root IAM identity**
- **An AWS account** with access to `eu-north-1` (Stockholm)

### 1. Configure Variables & Authenticate

```powershell
aws configure
# Default region name: eu-north-1
# Default output format: json
aws sts get-caller-identity

cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your real alert_email and aws_region = "eu-north-1"
```

### 2. Validate, Plan & Deploy

```powershell
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=girotakt.tfplan
terraform apply girotakt.tfplan
```

> Confirm the **AWS SNS subscription email** sent to your inbox to activate error and budget notifications.

### 3. Run Smoke Tests

```powershell
# Normal payment (200 VALIDATED, risk_flag: LOW)
aws lambda invoke --region eu-north-1 --function-name girotakt-poc-tx-processor `
  --cli-binary-format raw-in-base64-out `
  --payload '{"tx_id":"TX-1001","amount_eur":49.90,"currency":"EUR","sender_iban":"DE89370400440532013000","receiver_iban":"DE12500105170648489890"}' out1.json
Get-Content out1.json

# High-value payment (> EUR 10,000 -> 200 FLAGGED_FOR_REVIEW)
aws lambda invoke --region eu-north-1 --function-name girotakt-poc-tx-processor `
  --cli-binary-format raw-in-base64-out `
  --payload '{"tx_id":"TX-1002","amount_eur":25000.00,"currency":"EUR","sender_iban":"DE89370400440532013000","receiver_iban":"FR7630006000011234567890189"}' out2.json
Get-Content out2.json

# Invalid payment (400 rejected, zero S3 write)
aws lambda invoke --region eu-north-1 --function-name girotakt-poc-tx-processor `
  --cli-binary-format raw-in-base64-out `
  --payload '{"tx_id":"TX-1003","amount_eur":-50.00,"currency":"EUR"}' out3.json
Get-Content out3.json
```

### 4. Clean Teardown (Cost Discipline)

```powershell
terraform destroy -auto-approve
terraform state list   # Expect empty output (0 remaining resources)
```

---

## Cost-Control Feature Flags

All potentially billable add-ons stay **disabled by default** inside `terraform/variables.tf`:

| Variable | Default | Purpose | Typical Cost if Enabled |
|---|---|---|---|
| `enable_nat_gateway` | `false` | Private-subnet outbound NAT Gateway | ~$32+/mo per AZ |
| `enable_guardduty` | `false` | ML threat detection (30-day free trial on standard accounts) | Usage-based after trial |
| `enable_macie` | `false` | ML S3 PII/PAN discovery (30-day free trial on standard accounts) | Usage-based after trial |
| `enable_compute_ec2` | `false` | Optional EC2 demo instance toggle | Free-Tier eligible (750 hrs/mo) |

---

## Verified Live PoC Results

Executed live in **`eu-north-1`** on **2026-12-19**:
- **Provisioning:** `46 added, 0 changed, 0 destroyed` in **`1m 16s`**
- **Teardown:** `46 destroyed` in **`36s`** (`terraform state list` verified empty)

| Test Case | Payload | Result | Duration | Billed | Max RAM | S3 Output |
|---|---|---|---:|---:|---:|---|
| **TX-1001 (Cold Start)** | `EUR 49.90` | `200` · `VALIDATED` · `LOW` | `567.99 ms` *(init: `394.15 ms`)* | `963 ms` | `93 MB` | `transactions/TX-1001.json` (`aws:kms`, versioned) |
| **TX-1002 (Warm)** | `EUR 25,000.00` | `200` · `FLAGGED_FOR_REVIEW` | `54.44 ms` *(10.4x faster)* | `55 ms` | `93 MB` | `transactions/TX-1002.json` (`aws:kms`, versioned) |
| **TX-1003 (Invalid)** | `-EUR 50.00` | `400` · Rejected | `1.43 ms` | `2 ms` | `93 MB` | Not written |

<p align="center">
  <img src="docs/figures/fig6_lambda_performance.png" alt="Empirical AWS Lambda Performance" width="92%" />
</p>

### Real AWS Free Plan SCP Findings
Testing directly against an AWS 6-month / `$100` credit Free Plan surfaced two AWS-managed Service Control Policies (SCPs):
- **`p-11x2g02v`:** Explicitly denied `ec2:DescribeAvailabilityZones` in `eu-central-1` (pinning EC2/VPC APIs to `eu-north-1`) and `s3:ListAllMyBuckets`.
- **`p-lwhebriq`:** Explicitly denied `guardduty:TagResource` and `macie2:EnableMacie`.

Rather than bypassing governance, the PoC adapted cleanly to `eu-north-1` (preserving EU GDPR residency and renewable energy) and kept GuardDuty/Macie feature-flagged (`false`) for standard production accounts.

---

## Evidence Preview

| Live VPC Resource Map (3 Tiers, 2 AZs) | `sg-app` Inbound Rules (No SSH 22) |
|---|---|
| ![VPC Resource Map](evidence/screenshots/Screenshot%202026-12-19%20115840.png) | ![Security Group Inbound](evidence/screenshots/Screenshot%202026-12-19%20120644.png) |

| AWS KMS CMK & Scoped Policy | Multi-Region CloudTrail |
|---|---|
| ![KMS CMK](evidence/screenshots/Screenshot%202026-12-19%20121223.png) | ![CloudTrail](evidence/screenshots/Screenshot%202026-12-19%20122143.png) |

> View all **11 screenshots** and **13 CLI JSON exports** in [docs/deployment-guide.md](docs/deployment-guide.md) and [evidence/](evidence/).

---

## CI/CD & Pre-Commit

- **GitHub Actions (`.github/workflows/terraform-ci.yml`):** Automatically runs `terraform fmt -check -recursive`, `terraform init -backend=false`, `terraform validate`, and **Checkov** IaC security scanning on every push/PR touching `terraform/**`.
- **Dependabot (`.github/dependabot.yml`):** Weekly dependency updates for `terraform` and `github-actions`.
- **Pre-commit (`.pre-commit-config.yaml`):** Run `pre-commit install` locally to catch formatting errors, YAML/JSON bugs, large files, and accidentally pasted private keys before every commit.

---

## Production Hardening Roadmap

Before running real payment traffic, apply these upgrades (also tracked in [SECURITY.md](SECURITY.md)):
1. Enable **Root MFA** and move human operators to **AWS IAM Identity Center (SSO)**.
2. Replace static CLI keys in CI with short-lived **AWS OIDC** federation.
3. Refactor `terraform/main.tf` into reusable `modules/` with an encrypted remote S3 backend & state locking.
4. Change `soft_fail: true` to `soft_fail: false` on Checkov in `.github/workflows/terraform-ci.yml`.
5. Add **API Gateway + WAF + DynamoDB idempotency**, **AWS X-Ray** distributed tracing, **S3 Object Lock (WORM)**, and **Warm Standby DR** across `eu-north-1` -> `eu-west-1`.

---

## Documentation & Governance

| Resource | Description |
|---|---|
| [docs/architecture.md](docs/architecture.md) | Full C4 L1/L2 design, CAF/WAF alignment, infographics & Mermaid diagrams |
| [docs/deployment-guide.md](docs/deployment-guide.md) | Deployment walkthrough, Lambda benchmarks & all 11 screenshots |
| [docs/README.md](docs/README.md) | Master documentation & figures index |
| [SECURITY.md](SECURITY.md) | Security policy, synthetic-data notice & production checklist |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Branching, validation & PR standards |
| [CHANGELOG.md](CHANGELOG.md) | Release history (`v1.0.0`) |
| [LICENSE](LICENSE) | MIT License (`Copyright (c) 2026 RavinLabs`) |

<p align="center"><sub>Built with Terraform, AWS Lambda & DevSecOps hygiene · Licensed under the <a href="LICENSE">MIT License</a>.</sub></p>
