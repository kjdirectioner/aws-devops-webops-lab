# aws-devops-webops-lab

![AWS](https://img.shields.io/badge/AWS-EC2-orange?logo=amazonaws)
![Terraform](https://img.shields.io/badge/IaC-Terraform-5C4EE5?logo=terraform)
![Ansible](https://img.shields.io/badge/Automation-Ansible-red?logo=ansible)
![Docker](https://img.shields.io/badge/Containers-Docker-2496ED?logo=docker)
![Prometheus](https://img.shields.io/badge/Metrics-Prometheus-orange?logo=prometheus)
![Grafana](https://img.shields.io/badge/Monitoring-Grafana-blue?logo=grafana)

A practical AWS infrastructure project demonstrating a private EC2 web and monitoring stack provisioned with Terraform and deployed with Ansible and Docker Compose.

## Current Architecture

The application runs on one Ubuntu EC2 instance in a private subnet. Internet web traffic reaches Nginx through an HTTP Application Load Balancer on port 80. Administrative access uses an EC2 Instance Connect Endpoint (EICE). Nginx, Prometheus, Grafana, and Node Exporter run as a Docker Compose project.

```text
                              AWS Region
┌──────────────────────────────────────────────────────────────┐
│  VPC                                                        │
│                                                             │
│  Public subnets (2 AZs)              Private subnet          │
│  ┌──────────────────────┐           ┌────────────────────┐  │
│  │ ALB :80 (HTTP)        │──HTTP:80─▶│ EC2 · Ubuntu       │  │
│  └──────────────────────┘           │ Docker Compose     │  │
│                                     │ ├─ Nginx :80       │  │
│  ┌──────────────────────┐           │ ├─ Prometheus :9090│  │
│  │ EICE                  │──SSH─────▶│ ├─ Grafana :3000   │  │
│  └──────────────────────┘           │ └─ Node Exporter   │  │
│                                     └────────────────────┘  │
│  Internet Gateway ──▶ public subnets                         │
│  NAT Gateway ◀────── private subnet outbound traffic         │
└──────────────────────────────────────────────────────────────┘
```

The ALB is deployed across two Availability Zones, while the single EC2 instance runs in one private subnet. The ALB therefore provides a multi-AZ entry point, not compute redundancy. Monitoring ports are not exposed through the ALB.

![Current network architecture](screenshots/phase6-architecture.png)


## Technology

AWS (EC2, VPC, ALB, NAT Gateway, EICE) · Terraform modules and remote state (S3 with DynamoDB locking) · Ubuntu · Ansible · Docker Compose · Prometheus · Grafana

## Quick Start

Prerequisites include AWS credentials and permissions, a configured Terraform remote-state backend, Terraform, AWS CLI, Ansible, and the `community.docker` collection. Generate a key if needed and make its public half available through `TF_VAR_public_key` in your shell; setup details are in the [Terraform Modular guide](terraform-modular/README.md).

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ansible -N ""
grep -qxF 'export TF_VAR_public_key="$(cat ~/.ssh/id_ansible.pub)"' ~/.zshrc || echo 'export TF_VAR_public_key="$(cat ~/.ssh/id_ansible.pub)"' >> ~/.zshrc
source ~/.zshrc
ansible-galaxy collection install community.docker

cd terraform-modular
terraform init
terraform plan
terraform apply

cd ../ansible-project
ansible-playbook compose_deploy.yml
```

Terraform generates the Ansible inventory. Ansible uses EICE to connect to the private instance. For prerequisites, validation, and cleanup instructions, see the detailed guides below before deploying.

## Project Guides

The root README is an overview; implementation notes and phase history live in the guides:

- [01 — Manual Nginx setup](docs/1-nginx-setup.md)
- [02 — Ansible automation](docs/2-ansible-automation.md)
- [03 — Monitoring setup](docs/3-monitoring-setup.md)
- [04 — Terraform import](docs/4-terraform-setup.md)
- [05 — Manual network re-architecture](docs/5-manual-network-rearchitecture.md)
- [06 — Terraform modular refactor](docs/6-terraform-modular.md)
- [07 — Docker and Compose deployment](docs/7-docker-containerization.md)

Supporting references: [Ansible deployment](ansible-project/README.md) · [Terraform modules](terraform-modular/README.md)

## Deployment Evidence

![Compose deployment and health checks](screenshots/compose-deployment.png)

GitHub Actions evidence:

![GitHub Actions CI checks passing](screenshots/ci-checks-passed.png)

- [CI checks — successful run #6](https://github.com/kjdirectioner/aws-devops-webops-lab/actions/runs/45807829027)
- [Deploy Lab — successful manual CD run #1](https://github.com/kjdirectioner/aws-devops-webops-lab/actions/runs/44508397660)
