# Task 2 — Step-by-Step PoC Deployment Guide & Screenshot Checklist

Follow these steps in order to deploy **GiroTakt GmbH's** Free-Tier PoC cleanly, collect every screenshot needed for your IU report, and stay strictly under the **\$1 budget**.

---

## Step 1: Account Hardening (Do Before Running Terraform!)
1. Sign in to the AWS Console as **root** *once* to enable **MFA** on the root account. Confirm **no root access keys** exist.
2. Create a dedicated IAM admin user (e.g., `GiroTakt-devops`) with **MFA enabled**.
3. Create an access key for CLI/Terraform use **only on that IAM user** (never root).
4. Set an **AWS Budgets** alert in Billing Console (or let Terraform create it) for **\$1.00/month** at 50% actual and 80% forecasted.
5. Select region **`eu-north-1` (Stockholm)** *(AWS Free Plan SCP `p-11x2g02v` restricts EC2/VPC APIs to the account's home region)*.

> 📸 **Screenshot 1:** Root MFA enabled + zero root access keys + IAM user with MFA.  
> 📸 **Screenshot 2:** AWS Budgets \$1.00 monthly alert configured.

---

## Step 2: Deploy Core Infrastructure via Terraform
Open PowerShell in `Task2_Project/terraform`:

```powershell
aws configure
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set your real alert_email
terraform init
terraform validate
terraform plan
terraform apply
```

> 📸 **Screenshot 3:** Terminal showing `terraform validate` passing and `terraform apply` succeeding with outputs (`vpc_id`, `kms_key_arn`, `audit_s3_bucket_name`, `cloudtrail_arn`).

---

## Step 3: Verify Every Security & Networking Layer in the AWS Console

1. **VPC & Subnets:**
   - Open **VPC → Resource Map** for `GiroTakt-poc-vpc`.
   - Confirm 2 public subnets, 2 private app subnets, and 2 isolated private data subnets across `eu-north-1a` and `eu-north-1b`.
   - Confirm Security Group chaining (`sg-alb` → `sg-app` → `sg-db`) with **no SSH port 22**.
   > 📸 **Screenshot 4:** VPC Resource Map showing 3-tier multi-AZ segmentation.  
   > 📸 **Screenshot 5:** Security Group inbound rules for `sg-app` and `sg-db`.

2. **KMS Encryption:**
   - Open **AWS KMS → Customer managed keys → `alias/GiroTakt-poc-cmk`**.
   - Confirm **Automatic key rotation** is enabled.
   > 📸 **Screenshot 6:** KMS CMK details with key rotation enabled.

3. **S3 Audit Bucket:**
   - Open **Amazon S3 → `GiroTakt-poc-audit-logs-<account-id>`**.
   - Show **Versioning Enabled**, **SSE-KMS Encryption**, **Block Public Access = ON**, and **Lifecycle Rule (Glacier IR)**.
   > 📸 **Screenshot 7:** S3 bucket Properties & Permissions (public access blocked + SSE-KMS).

4. **CloudTrail & VPC Flow Logs:**
   - Open **CloudTrail → Trails → `GiroTakt-poc-trail`** (multi-region, log file validation enabled, KMS encrypted).
   - Open **VPC → Flow Logs** tab showing `ACTIVE` status writing to CloudWatch Logs.
   > 📸 **Screenshot 8:** CloudTrail trail details + sample CloudTrail JSON log in S3.  
   > 📸 **Screenshot 9:** VPC Flow Logs tab + encrypted CloudWatch Log Group.

---

## Step 4: Optional AI/ML Security Trial Proof (Weeks 9–10)
To earn top marks for **Creativity (15%)** and **Security (25%)**:

1. Set `enable_guardduty = true` and `enable_macie = true` in `terraform.tfvars` and run `terraform apply` *(both have 30-day free trials)*.
2. Generate sample GuardDuty findings via the Console (`Settings → Generate sample findings`).
3. Upload a **synthetic dummy test file** (fake text like `TEST-CARD-NOT-REAL`) to your S3 bucket and run a quick one-time Macie discovery job.
   > 📸 **Screenshot 10:** GuardDuty sample findings dashboard.  
   > 📸 **Screenshot 11:** Macie sensitive data discovery summary.
4. **Immediately set both back to `false`** and run `terraform apply` so you never get billed after the trial!

---

## Step 5: Bonus Free-Tier Compute Demo (Optional, High Impact)
- Create a tiny **AWS Lambda** function (`python3.12`, Always Free) that receives a JSON mock payment payload (`{"tx_id": "TX-1001", "amount_eur": 49.90, "currency": "EUR"}`), validates it, masks sensitive fields, and writes an audit record to `s3://<audit-bucket>/transactions/TX-1001.json`.
- Test it via the Lambda Console test event and confirm the encrypted JSON object appears in S3.
  > 📸 **Screenshot 12:** Lambda test execution success + resulting S3 encrypted object.

---

## Step 6: Cost Audit & Clean Teardown
1. Open **AWS Billing → Cost Explorer / Bills** and verify spending is well under **\$1.00**.
   > 📸 **Screenshot 13:** AWS Cost Explorer / Bills showing ~\$0.00–\$0.10.
2. When all screenshots are saved safely, run:
   ```powershell
   terraform destroy
   ```
   > 📸 **Screenshot 14:** Terminal showing `terraform destroy` completed cleanly (proves cost-discipline & reproducibility!).

> **Important cost note:** A customer-managed KMS key is billed at ~\$1/month **prorated per hour** while active, and enters a 7-day deletion window on `terraform destroy` (no billing during deletion wait). Keep your live run short (hours/days, not all 3 months) so the real invoice stays only a few cents!

---

## Verified Live Evidence & Screenshots (eu-north-1)

### Empirical Lambda Smoke-Test Performance
![Empirical Lambda Performance](figures/fig6_lambda_performance.png)

```mermaid
xychart-beta
    title "Measured AWS Lambda Execution Duration (ms) - GiroTakt PoC"
    x-axis ["Test 1: Cold Start (TX-1001)", "Test 2: Warm S3 Write (TX-1002)", "Test 3: Reject 400 (TX-1003)"]
    y-axis "Duration (ms)" 0 --> 620
    bar [567.99, 54.44, 1.43]
```

### Networking & Firewall
| Live VPC Resource Map (3 Tiers, 2 AZs) | Security Groups Inventory |
|---|---|
| ![VPC Resource Map](../evidence/screenshots/Screenshot%202026-12-19%20115840.png) | ![Security Groups](../evidence/screenshots/Screenshot%202026-12-19%20120412.png) |

![sg-app Inbound Rules (TCP 8080 only, no SSH 22)](../evidence/screenshots/Screenshot%202026-12-19%20120644.png)

### Encryption, Storage & Auditability
| AWS KMS CMK & Key Policy | Multi-Region CloudTrail |
|---|---|
| ![KMS CMK](../evidence/screenshots/Screenshot%202026-12-19%20121223.png) | ![CloudTrail](../evidence/screenshots/Screenshot%202026-12-19%20122143.png) |

| S3 TX-1001.json (SSE-KMS, Versioned) | S3 TX-1002.json (REVIEW, SSE-KMS) |
|---|---|
| ![TX-1001](../evidence/screenshots/Screenshot%202026-12-19%20121728.png) | ![TX-1002](../evidence/screenshots/Screenshot%202026-12-19%20121922.png) |

### Compute, Logging & Alerting
| Lambda Code & Runtime (Python 3.12) | CloudWatch Alarm (OK State) |
|---|---|
| ![Lambda](../evidence/screenshots/Screenshot%202026-12-19%20134659.png) | ![CW Alarm](../evidence/screenshots/Screenshot%202026-12-19%20134952.png) |

| KMS-Encrypted CloudWatch Log Group | Live Smoke-Test Log Events |
|---|---|
| ![CW Log Group](../evidence/screenshots/Screenshot%202026-12-19%20122631.png) | ![CW Log Events](../evidence/screenshots/Screenshot%202026-12-19%20122513.png) |
