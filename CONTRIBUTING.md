# Contributing

Thanks for checking out **GiroTakt AWS Platform**. Follow these guidelines when proposing changes to infrastructure, Lambda code, or documentation.

## Workflow

1. Create a feature branch from `main` (for example, `feat/add-dynamodb-idempotency` or `fix/s3-lifecycle-filter`).
2. Keep changes focused and well-scoped. Never commit `*.tfvars`, `*.tfstate`, `*.tfplan`, credentials, or `.zip` build artifacts.
3. Run the local checks before opening a pull request:

```powershell
cd terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

4. Open a pull request using the provided PR template and make sure the **GitHub Actions CI** workflow (`terraform fmt`, `validate`, and `Checkov`) passes.

## Standards

- **Terraform:** Pin provider versions in `versions.tf` and commit `.terraform.lock.hcl`. Keep paid or trial resources behind boolean feature flags defaulting to `false`.
- **Python (`terraform/lambda/`):** Prefer standard library + built-in `boto3` to keep package size small and minimize cold-start latency.
- **Security:** Never expose SSH port `22`, disable S3 Block Public Access, or weaken KMS/TLS policies.
