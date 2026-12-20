# GiroTakt AWS Platform - Documentation & Figures

## Engineering Docs
- [Architecture & C4 Design](architecture.md) - VPC topology, security tiers, CAF/WAF alignment, storage/DR, and monitoring design.
- [PoC Deployment Guide](deployment-guide.md) - Step-by-step Terraform deployment, verification checklist, and clean teardown.

## Architecture & Performance Figures (`figures/`)
- [Transaction Flow](figures/fig1_transaction_flow.png) - End-to-end A2A payment & SSE-KMS audit lifecycle.
- [Shared Responsibility Model](figures/fig2_shared_responsibility.png) - Security *in* vs. *of* the cloud mapped to GiroTakt.
- [12-Week Delivery Gantt Chart](figures/fig3_gantt_12weeks.png) - 6 phases, 17 tasks, 5 milestones, critical path.
- [C4 Level 1 System Context](figures/fig4_c4_context.png) - External actors, trust boundaries, and encrypted protocols.
- [C4 Level 2 AWS VPC Architecture](figures/fig5_c4_vpc_architecture.png) - 3-tier multi-AZ VPC (`eu-north-1`), live vs. flagged controls.
- [Mermaid C4 VPC Flowchart (Transparent PNG)](figures/fig5b_mermaid_vpc_transparent.png) - Exact Mermaid topology render (`2510 x 2001`).
- [Mermaid C4 VPC Flowchart (Vector SVG)](figures/fig5b_mermaid_vpc_transparent.svg) - Lossless scalable vector source.
- [Empirical Lambda Performance](figures/fig6_lambda_performance.png) - Measured cold (`567.99 ms`), warm (`54.44 ms`), reject (`1.43 ms`), and RAM (`93 / 128 MB`).

## Live AWS Evidence (`../evidence/`)
- 11 AWS Management Console screenshots in `../evidence/screenshots/`
- 13 AWS CLI JSON verification exports in `../evidence/cli_evidence/`
- Smoke-test receipts (`TX-1001.json`, `TX-1002.json`) and CloudWatch log export (`log-events-viewer-result.csv`)