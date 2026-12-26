#!/bin/bash
set -e

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$dir/../terraform-modular"
terraform init
terraform plan
terraform apply -auto-approve

ALB_DNS=$(terraform output -raw load_balancer_url)

if [ ! -f "$HOME/.ssh/id_ansible" ]; then
  echo "No SSH key found at ~/.ssh/id_ansible. Generating ephemeral keypair..."
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -f "$HOME/.ssh/id_ansible" -N "" -q
fi

cd "$dir/../ansible-project"

ready=false
for i in {1..12}; do
  if ansible web-server-1 -m ping; then
    ready=true
    break
  fi
  echo "Checking if server is up ($i/12), retrying in 15s..."
  sleep 15
done

if [ "$ready" != true ]; then
  echo "Server did not respond after 12 attempts. Exiting."
  exit 1
fi

ansible-playbook docker_deploy.yml
"$dir/verify_stack.sh" "$ALB_DNS"
