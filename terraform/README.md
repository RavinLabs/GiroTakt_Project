# GiroTakt GmbH — Free-Tier Terraform IaC (Task 2)

This folder contains the Infrastructure as Code (IaC) baseline for **DLBPAWSCLAD – Task 2 (Financial Transaction Platform)**.

## Quick Start

1. Configure your AWS CLI with a **non-root IAM user** (with MFA enabled):
   ```powershell
   aws configure
   ```
2. Copy the example variables file:
   ```powershell
   Copy-Item terraform.tfvars.example terraform.tfvars
   ```
   Edit `terraform.tfvars` and set your `alert_email`.
3. Initialize, validate, and inspect the plan:
   ```powershell
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   ```
4. Deploy:
   ```powershell
   terraform apply
   ```
5. Confirm the **AWS SNS subscription email** sent to your inbox.
6. When done capturing screenshots for your report, **destroy all PoC resources** to avoid any accidental charges:
   ```powershell
   terraform destroy
   ```

> **Note on KMS key cost:** Customer-managed KMS keys cost ~\$1/month (prorated by hour). If you want to keep your actual bill at **\$0.00**, deploy, capture your screenshots, and run `terraform destroy` within the same day/week so the prorated charge is only a few cents!
