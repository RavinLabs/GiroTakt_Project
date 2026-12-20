## Summary
<!-- Briefly describe what this PR changes and why. -->

## Type of Change
- [ ] Infrastructure (`terraform/`)
- [ ] Lambda / Python (`terraform/lambda/`)
- [ ] CI/CD (`.github/workflows/`)
- [ ] Documentation (`docs/`, `README.md`)

## Pre-Merge Checklist
- [ ] `terraform fmt -check -recursive` passes
- [ ] `terraform validate` passes with zero warnings/errors
- [ ] Checkov security scan reviewed
- [ ] No secrets, `*.tfvars`, `*.tfstate`, `*.tfplan`, or real PII/PAN committed
- [ ] Cost impact checked (new paid resources gated behind boolean flag defaulting to `false`)
- [ ] Documentation / evidence updated if architecture changed
