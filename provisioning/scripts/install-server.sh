#!/bin/bash
set -euo pipefail
PARAMETER_NAME="${parameter_name}"
AWS_REGION="${aws_region}"

install_dependencies() {
  apt-get update
  apt-get install -y curl
  snap install aws-cli --classic
  export PATH="$PATH:/snap/bin"
}

install_k3s() {
  curl -sfL https://get.k3s.io | sh -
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
  aws ssm put-parameter \
    --name "$PARAMETER_NAME" \
    --type SecureString \
    --value file:///var/lib/rancher/k3s/server/node-token \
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
