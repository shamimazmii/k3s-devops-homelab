#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y curl wget gpg unzip git python3 python3-pip python3-venv openssh-client jq lsb-release

if ! command -v terraform >/dev/null 2>&1; then
  wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
  sudo apt-get update
  sudo apt-get install -y terraform
fi

if ! command -v ansible >/dev/null 2>&1; then
  python3 -m pip install --user ansible
fi

if ! command -v kubectl >/dev/null 2>&1; then
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
  rm -f kubectl
fi

printf '\nInstalled versions:\n'
terraform version || true
ansible --version | head -n 1 || true
kubectl version --client || true
