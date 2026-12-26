#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PARAMETER_NAME="${parameter_name}"
AWS_REGION="${aws_region}"
SERVER_IP="${server_ip}"

install_dependencies() {
  apt-get update
  apt-get install -y curl
  snap install aws-cli --classic
  export PATH="$PATH:/snap/bin"
}

install_k3s() {
  curl -sfL https://get.k3s.io |
    K3S_URL="https://$SERVER_IP:6443" \
      K3S_TOKEN="$K3S_TOKEN" \
      sh -s - agent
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

get_token() {
  K3S_TOKEN="$(
    aws ssm get-parameter \
      --name "$PARAMETER_NAME" \
      --with-decryption \
      --query "Parameter.Value" \
      --output text \
      --region "$AWS_REGION"
  )"
}

main() {
  install_dependencies
  wait_for_token
  install_k3s
}
main
