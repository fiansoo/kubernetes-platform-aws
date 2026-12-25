#!/bin/bash
set -euo pipefail
apt-get update -y && apt-get install -y curl
curl -sfL https://get.k3s.io | sh -
