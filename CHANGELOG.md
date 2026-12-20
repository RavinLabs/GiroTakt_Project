# Changelog

All notable changes to **GiroTakt AWS Platform** are documented in this file.

## [1.0.0] - 2026-12-20

### Added
- Standalone Terraform IaC baseline in `eu-north-1` (`46` verified resources): 3-tier multi-AZ VPC, tier-chained Security Groups, KMS CMK with 365-day rotation, SSE-KMS versioned S3 audit bucket with TLS-only policy & Glacier IR lifecycle, multi-region CloudTrail with digest validation, VPC Flow Logs, CloudWatch alarm + encrypted SNS alerts, and `$1.00/mo` AWS Budgets guardrail.
- Cost-control feature flags (`enable_nat_gateway`, `enable_guardduty`, `enable_macie`, `enable_compute_ec2`) defaulting to `false`.
- Serverless Python 3.12 AWS Lambda validator (`terraform/lambda/transaction_processor.py`) with IBAN masking, amount validation, and `> EUR 10,000` review flagging.
- GitHub Actions CI/CD workflow (`.github/workflows/terraform-ci.yml`) running `terraform fmt`, `terraform validate`, and `Checkov`.
- Architecture docs (`docs/architecture.md`, `docs/deployment-guide.md`) with embedded PNG infographics, transparent Mermaid VPC SVG/PNG, Mermaid source blocks, and 11 live AWS Console screenshots.
- Verified PoC evidence (`evidence/`): 13 AWS CLI JSON exports, `TX-1001.json`, `TX-1002.json`, CloudWatch CSV benchmark export (`567.99 ms` cold / `54.44 ms` warm / `1.43 ms` reject / `93 MB` RAM).
- Repository governance files: `LICENSE` (MIT), `SECURITY.md`, `CONTRIBUTING.md`, `CHANGELOG.md`, `.editorconfig`, and `.github/pull_request_template.md`.

### Notes
- Verified live Free Plan SCP findings: `p-11x2g02v` pinned EC2/VPC APIs to `eu-north-1`; `p-lwhebriq` denied `guardduty:TagResource` and `macie2:EnableMacie`.
- Full PoC stack destroyed cleanly in `36s` (`0` leftover AWS resources).
