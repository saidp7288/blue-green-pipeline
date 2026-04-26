#!/usr/bin/env bash
# switch-traffic.sh — Adjusts ALB weighted routing between Blue and Green target groups
# Usage: ./scripts/switch-traffic.sh <listener_arn> <blue_tg_arn> <green_tg_arn> <blue_weight> <green_weight> <region>

set -euo pipefail

LISTENER_ARN="${1:?listener_arn required}"
BLUE_TG_ARN="${2:?blue_tg_arn required}"
GREEN_TG_ARN="${3:?green_tg_arn required}"
BLUE_WEIGHT="${4:?blue_weight required}"
GREEN_WEIGHT="${5:?green_weight required}"
AWS_REGION="${6:-ap-south-1}"

echo "============================================"
echo " ALB Traffic Switch"
echo "============================================"
echo "  Blue  (weight ${BLUE_WEIGHT}): ${BLUE_TG_ARN}"
echo "  Green (weight ${GREEN_WEIGHT}): ${GREEN_TG_ARN}"
echo ""

aws elbv2 modify-listener \
    --listener-arn "${LISTENER_ARN}" \
    --region "${AWS_REGION}" \
    --default-actions "[
        {
            \"Type\": \"forward\",
            \"ForwardConfig\": {
                \"TargetGroups\": [
                    {\"TargetGroupArn\": \"${BLUE_TG_ARN}\",  \"Weight\": ${BLUE_WEIGHT}},
                    {\"TargetGroupArn\": \"${GREEN_TG_ARN}\", \"Weight\": ${GREEN_WEIGHT}}
                ],
                \"TargetGroupStickinessConfig\": {
                    \"Enabled\": false
                }
            }
        }
    ]"

echo "✅ Traffic weights updated — Blue: ${BLUE_WEIGHT}% | Green: ${GREEN_WEIGHT}%"
