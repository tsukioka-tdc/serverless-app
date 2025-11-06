#!/bin/bash
read -p "Enter AWS Profile: " AWS_PROFILE
read -p "Enter Target AWS Profile: " TMP_PROFILE
set -ue

eval "$(aws configure export-credentials --profile "${AWS_PROFILE}" --format env-no-export)"

aws configure set aws_access_key_id ${AWS_ACCESS_KEY_ID} --profile ${TMP_PROFILE}
aws configure set aws_secret_access_key ${AWS_SECRET_ACCESS_KEY} --profile ${TMP_PROFILE}
aws configure set aws_session_token ${AWS_SESSION_TOKEN} --profile ${TMP_PROFILE}
aws sts --profile ${TMP_PROFILE} get-caller-identity
echo "✅ Login successful as profile [${TMP_PROFILE}]"
