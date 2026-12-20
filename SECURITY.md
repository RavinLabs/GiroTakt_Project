# Security Policy

## Scope & Data Notice

This repository contains a Proof of Concept (PoC) AWS infrastructure baseline for **GiroTakt**.

- **Synthetic Data Only:** All test payloads (`TX-1001.json`, `TX-1002.json`) are fictional. No real bank accounts, PANs, or customer PII are processed or stored here.
- **No Secrets Committed:** `*.tfvars`, `*.tfstate`, `*.tfplan`, `.terraform/`, and Lambda ZIP build artifacts are excluded via `.gitignore`.
- **Default Cost & Security Posture:** Public S3 access is blocked on all 4 settings, TLS is enforced via bucket policy, KMS CMK rotation is enabled (`365` days), Security Groups follow strict tier chaining with no SSH port `22`, and paid/optional add-ons default to `false`.

## Reporting a Vulnerability

If you discover a security issue or misconfiguration in the Terraform modules, Lambda handler, or CI workflow:

1. **Do not** open a public issue containing exploit details or credentials.
2. Report privately via GitHub Security Advisories (once hosted on GitHub) or contact the repository maintainer directly.
3. Include the affected file path, reproduction steps, and suggested remediation.

## Before Production Use

This baseline intentionally uses local Terraform state and `soft_fail: true` for Checkov during PoC validation. Before deploying real workloads:

- Enable MFA on the AWS root account and migrate human access to IAM Identity Center (SSO).
- Replace static CLI keys in CI with short-lived **AWS OIDC** federation.
- Move Terraform state to an encrypted remote S3 backend with state locking.
- Set `soft_fail: false` in `.github/workflows/terraform-ci.yml`.
- Enable `enable_nat_gateway`, `enable_guardduty`, `enable_macie`, AWS WAF, and S3 Object Lock (WORM) in a multi-account AWS Organizations landing zone.
