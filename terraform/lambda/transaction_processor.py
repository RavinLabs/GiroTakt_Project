import json
import os
import re
from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation

import boto3

s3 = boto3.client("s3")
AUDIT_BUCKET = os.environ["AUDIT_BUCKET"]


def mask_identifier(value: str) -> str:
    """Keep only the last 4 characters to avoid storing raw sensitive numbers (PCI DSS Req. 3)."""
    cleaned = re.sub(r"\s+", "", str(value))
    if len(cleaned) <= 4:
        return "****"
    return "*" * (len(cleaned) - 4) + cleaned[-4:]


def lambda_handler(event, context):
    """
    Simulated A2A transaction validation & audit handler for GiroTakt GmbH PoC.
    Uses ONLY synthetic test payloads (never real cardholder/PAN data).
    """
    try:
        tx_id = str(event.get("tx_id", "")).strip()
        currency = str(event.get("currency", "EUR")).upper()
        sender_ref = event.get("sender_iban", "DE00000000000000000000")
        receiver_ref = event.get("receiver_iban", "DE00000000000000000001")

        if not tx_id:
            return {"statusCode": 400, "body": json.dumps({"error": "Missing tx_id"})}

        try:
            amount = Decimal(str(event.get("amount_eur", "0")))
        except InvalidOperation:
            return {"statusCode": 400, "body": json.dumps({"error": "Invalid amount_eur"})}

        if amount <= 0:
            return {"statusCode": 400, "body": json.dumps({"error": "Amount must be greater than 0"})}

        # Simple rule-based risk pre-check (Phase 2 replaces this with Amazon Fraud Detector)
        risk_flag = "REVIEW" if amount > Decimal("10000") else "LOW"

        audit_record = {
            "tx_id": tx_id,
            "timestamp_utc": datetime.now(timezone.utc).isoformat(),
            "amount": str(amount.quantize(Decimal("0.01"))),
            "currency": currency,
            "sender_masked": mask_identifier(sender_ref),
            "receiver_masked": mask_identifier(receiver_ref),
            "risk_flag": risk_flag,
            "status": "VALIDATED" if risk_flag == "LOW" else "FLAGGED_FOR_REVIEW",
            "request_id": getattr(context, "aws_request_id", "local-test"),
        }

        s3_key = f"transactions/{tx_id}.json"
        s3.put_object(
            Bucket=AUDIT_BUCKET,
            Key=s3_key,
            Body=json.dumps(audit_record, indent=2).encode("utf-8"),
            ContentType="application/json",
            ServerSideEncryption="aws:kms",
        )

        return {
            "statusCode": 200,
            "body": json.dumps(
                {
                    "message": "Transaction processed and audited",
                    "audit_s3_key": s3_key,
                    "result": audit_record,
                }
            ),
        }

    except Exception as exc:
        print(json.dumps({"level": "ERROR", "message": str(exc)}))
        raise
