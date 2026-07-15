#!/usr/bin/env bash
set -e

# --- Git config ---
git config --global user.email "${GIT_USER_EMAIL}"
git config --global user.name "${GIT_USER_NAME}"

# --- AWS config (non-secret bits) ---
mkdir -p ~/.aws

cat > ~/.aws/config <<EOF
[default]
region = us-east-1
output = json
EOF

# --- AWS credentials (from env, injected via .env) ---
cat > ~/.aws/credentials <<EOF
[default]
aws_access_key_id = ${AWS_ACCESS_KEY_ID}
aws_secret_access_key = ${AWS_SECRET_ACCESS_KEY}
EOF

chmod 600 ~/.aws/credentials

echo "Dev container configured: git + AWS ready."