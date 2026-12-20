# GiroTakt AWS Platform

Secure, automated, Free-Tier-safe AWS cloud foundation for **GiroTakt GmbH**, built with **Terraform**, **AWS Lambda (Python 3.12)**, and **GitHub Actions CI/CD** (`terraform fmt`, `terraform validate`, and `Checkov`).

## Architecture Overview

- **Region:** `eu-north-1` (Stockholm, EU GDPR residency + renewable energy)
- **Networking:** 3-tier segmented VPC (`10.0.0.0/16`) across 2 AZs (`eu-north-1a`, `eu-north-1b`), 0 private subnets routing to the Internet, tier-chained Security Groups (`443 -> 8080 -> 5432`), zero SSH port 22.
- **Encryption & Storage:** Customer-managed AWS KMS key (`365-day` auto-rotation), S3 audit bucket with SSE-KMS, versioning, 4/4 Block Public Access, TLS-only bucket policy, and 30-day `GLACIER_IR` lifecycle transition.
- **Audit & Monitoring:** Multi-region AWS CloudTrail with digest validation, VPC Flow Logs (`ALL` traffic) to KMS-encrypted CloudWatch Logs, Lambda error alarm wired to encrypted SNS, and a `$1.00/mo` AWS Budgets guardrail.
- **Serverless Compute:** `terraform/lambda/transaction_processor.py` validates synthetic A2A payment JSON, masks IBANs to the last 4 characters, flags amounts `> EUR 10,000` as `REVIEW`, and writes KMS-encrypted audit JSON to S3.
- **Cost-Control Feature Flags:** Paid or trial services (`enable_nat_gateway`, `enable_guardduty`, `enable_macie`, `enable_compute_ec2`) default to `false`.

## Repository Layout

```text
.
├── .github/workflows/terraform-ci.yml   # fmt, validate & Checkov scan
├── terraform/                           # Core IaC (VPC, KMS, S3, CloudTrail, Lambda, Alarm, Budget)
│   └── lambda/transaction_processor.py  # Python 3.12 A2A validator & IBAN masker
├── docs/
│   ├── architecture.md                  # C4 Level 1 & Level 2 diagrams + CAF/WAF notes
│   └── deployment-guide.md              # Step-by-step deployment & teardown guide
└── evidence/                            # Verified PoC outputs, screenshots & CLI JSON proofs
```

## Quick Start

```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set alert_email and aws_region = "eu-north-1"
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Clean teardown:

```powershell
terraform destroy
```

## Verified Live PoC Results (`eu-north-1`)

- **Provisioning:** 46 resources created in `1m 16s`; cleanly destroyed in `36s` (`0` leftover resources).
- **Smoke Tests:**
  - `TX-1001` (`EUR 49.90`, cold start): `200 VALIDATED` (`LOW`), `567.99 ms` (`394.15 ms` init), IBAN masked, SSE-KMS S3 write.
  - `TX-1002` (`EUR 25,000.00`, warm): `200 FLAGGED_FOR_REVIEW` (`REVIEW`), `54.44 ms`, IBAN masked, SSE-KMS S3 write.
  - `TX-1003` (`-EUR 50.00`, invalid): `400` rejected cleanly in `1.43 ms`, no S3 write.
- **Free Plan SCP Findings:** AWS-managed SCP `p-11x2g02v` restricted EC2/VPC APIs to `eu-north-1`; SCP `p-lwhebriq` denied `guardduty:TagResource` and `macie2:EnableMacie`. Both optional services remain feature-flagged (`false`) for standard accounts.

## Security Hygiene

No real credentials, `terraform.tfvars`, state files, build ZIPs, or live bank/PAN data are stored in this repository. All test payloads are synthetic.

## Documentation & Governance

- [Architecture & C4 Design](docs/architecture.md)
- [PoC Deployment Guide & Screenshots](docs/deployment-guide.md)
- [Docs & Figures Index](docs/README.md)
- [Security Policy](SECURITY.md)
- [Contributing Guidelines](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)
- [MIT License](LICENSE)
