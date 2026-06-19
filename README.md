# oyd-exercise-9-1 — Observability (FinAPI)

Terraform observability module for FinAPI: CloudWatch log group, SNS email
notifications, HTTP 5xx + latency alarms, a near-real-time EstimatedCharges
billing alarm (us-east-1), and a monthly budget guard.

## Structure

```
oyd-exercise-9-1/
├── versions.tf            # providers (default + us_east_1 alias)
├── main.tf                # calls the observability module
├── variables.tf
├── outputs.tf
├── envs/dev/dev.tfvars
└── modules/observability/
    ├── main.tf
    ├── variables.tf
    └── outputs.tf
```

## Usage

1. Fill in `envs/dev/dev.tfvars` with your real values:
   - `alb_arn_suffix` — EC2 > Load Balancers > your ALB > "ARN suffix"
   - `notification_email` — an inbox you can check during the exercise
2. Run:
   ```bash
   terraform init
   terraform apply -var-file="envs/dev/dev.tfvars"
   ```
3. Confirm the SNS subscription email AWS sends (status must show
   **Confirmed** in the console).
4. Save screenshots in `evidence/`:
   - `log-group.png`, `alarm.png`, `sns-confirmed.png`

## Why each piece exists

- **Log group `/finapi/dev`** — central place to ship/retain app logs.
- **SNS topic + email subscription** — single fan-out channel for alerts.
- **HTTP 5xx alarm** — catches server-side failures behind the ALB.
- **Latency alarm** — catches slow responses (TargetResponseTime ≥ 1s).
- **EstimatedCharges alarm** — near-real-time cost alert; billing metrics
  only exist in `us-east-1`, hence the provider alias.
- **Monthly budget** — hard ceiling; billing data lags 24–48h, so it is a
  guardrail, not a real-time alert.
```
