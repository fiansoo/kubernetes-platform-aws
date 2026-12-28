#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

PARAMETER_NAME="${parameter_name}"
AWS_REGION="${aws_region}"
NODE_NAME="${node_name}"

install_dependencies() {
  apt-get update -y
  apt-get install -y curl awscli
}

install_k3s() {
  curl -sfL https://get.k3s.io |
    INSTALL_K3S_EXEC="server --cluster-cidr=10.44.0.0/16 --service-cidr=10.43.0.0/16" \
      K3S_NODE_NAME="$NODE_NAME" \
      sh -s -
}

wait_for_k3s() {
  timeout 180 bash -c '
    until k3s kubectl get --raw=/readyz >/dev/null 2>&1; do
      echo "Waiting for Kubernetes API..."
      sleep 5
    done
  '
}

publish_token() {
  local token
  token="$(tr -d '[:space:]' </var/lib/rancher/k3s/server/node-token)"
  aws ssm put-parameter \
    --name "$PARAMETER_NAME" \
    --type SecureString \
    --value "$token" \
    --overwrite \
    --region "$AWS_REGION"
}

main() {
  install_dependencies
  install_k3s
  wait_for_k3s
  publish_token
}

main
