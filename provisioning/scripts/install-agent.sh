#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PARAMETER_NAME="${parameter_name}"
AWS_REGION="${aws_region}"
SERVER_IP="${server_ip}"
NODE_NAME="${node_name}"
K3S_TOKEN=""

install_dependencies() {
  apt-get update -y
  apt-get install -y curl awscli
}

get_token() {
  local token
  token="$(
    aws ssm get-parameter \
      --name "$PARAMETER_NAME" \
      --with-decryption \
      --query "Parameter.Value" \
      --output text \
      --region "$AWS_REGION" 2>/dev/null
  )" || return 1

  [ -n "$token" ] && [ "$token" != "None" ] || return 1
  K3S_TOKEN="$token"
}

wait_for_token() {
  local max_attempts=60
  local delay=5

  for ((i = 1; i <= max_attempts; i++)); do
    if get_token; then
      echo "Token retrieved successfully"
      return 0
    fi
    echo "Waiting for token ($i/$max_attempts)..."
    sleep "$delay"
  done

  echo "Failed to retrieve token" >&2
  return 1
}

install_k3s() {
  curl -sfL https://get.k3s.io |
    K3S_URL="https://${SERVER_IP}:6443" \
      K3S_TOKEN="$K3S_TOKEN" \
      K3S_NODE_NAME="$NODE_NAME" \
      sh -s - agent
}

main() {
  install_dependencies
  wait_for_token
  install_k3s
}

main
