# aws-devops-webops-lab

![AWS](https://img.shields.io/badge/AWS-EC2-orange?logo=amazonaws)
![Terraform](https://img.shields.io/badge/IaC-Terraform-5C4EE5?logo=terraform)
![Ansible](https://img.shields.io/badge/Automation-Ansible-red?logo=ansible)
![Docker](https://img.shields.io/badge/Containers-Docker-2496ED?logo=docker)
![Prometheus](https://img.shields.io/badge/Metrics-Prometheus-orange?logo=prometheus)
![Grafana](https://img.shields.io/badge/Monitoring-Grafana-blue?logo=grafana)

A practical AWS infrastructure project demonstrating private EC2 provisioning with Terraform, Nginx deployment and verification with Ansible and Bash, plus a Docker Compose monitoring stack.

## Current Architecture

The project provisions one Ubuntu EC2 instance in a private subnet. Internet web traffic reaches Nginx through an HTTP Application Load Balancer on port 80, and administrative access uses an EC2 Instance Connect Endpoint (EICE). The repo includes both a standalone Nginx container deployment and a Docker Compose web and monitoring stack.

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

AWS (EC2, VPC, ALB, NAT Gateway, EICE) · Terraform modules and remote state (S3-native locking) · Ubuntu · Ansible · Docker Compose · Prometheus · Grafana

## Quick Start

Prerequisites: configure AWS CLI credentials with permissions for the lab resources, install Terraform and Ansible, and install the `community.docker` collection on the machine running Ansible. The Terraform backend bucket must already exist; S3 stores the state and lock file. See the [Phase 6 backend requirements](docs/6-terraform-modular.md#-remote-state-s3-locking) for the required setup and permissions. Then provision the lab, deploy standalone Nginx, and verify it through the ALB with:

```bash
./scripts/deploy.sh
```

The script handles Terraform, SSH key setup, Ansible deployment, and ALB verification. On the first run, it creates `~/.ssh/id_ansible` if the key does not exist. Ansible sends the public key through EICE for temporary access. The separate Compose deployment is documented in [Phase 7](docs/7-docker-containerization.md).

For interactive development access to the private EC2 instance, use EC2 Instance Connect instead of a direct SSH command (replace the placeholder with the instance ID):

```bash
aws ec2-instance-connect ssh --instance-id <instance-id> --os-user ubuntu
```

**Interactive access through EICE:** this screenshot shows a previous lab session and a running Nginx container. The instance and container IDs are historical; that lab instance has been destroyed.

![Interactive EC2 Instance Connect session](screenshots/eice-remote-access.png)

## Project Guides

The root README is an overview; implementation notes and phase history live in the guides:

- [01 — Manual Nginx setup](docs/1-nginx-setup.md)
- [02 — Ansible automation](docs/2-ansible-automation.md)
- [03 — Monitoring setup](docs/3-monitoring-setup.md)
- [04 — Terraform import](docs/4-terraform-setup.md)
- [05 — Manual network re-architecture](docs/5-manual-network-rearchitecture.md)
- [06 — Terraform modular refactor](docs/6-terraform-modular.md)
- [07 — Docker and Compose deployment](docs/7-docker-containerization.md)

Supporting references: [Ansible deployment](ansible-project/README.md) · [Terraform modules](terraform-modular/README.md) · [Troubleshooting and lessons learned](docs/POSTMORTEM.md)

## Deployment Evidence

These screenshots document the deployment paths and CI checks. The Terraform and Ansible output is from a previous lab run; the instance has since been destroyed.

**Automated Terraform and Ansible deployment:** Terraform provisions the lab, Ansible deploys Nginx, and the script verifies the ALB response.

![Terraform apply, Ansible deployment, and ALB verification](screenshots/deployment-evidence.png)

**Docker Compose deployment:** Nginx and the monitoring services were brought up and health checked.

![Compose deployment and health checks](screenshots/compose-deployment.png)

**Continuous integration:** GitHub Actions runs Terraform, Ansible, Compose, and Bash checks. The manually triggered CD workflow runs the deployment and ALB verification scripts.

![GitHub Actions CI checks passing](screenshots/ci-checks-passed.png)

- [CI checks — successful run #12](https://github.com/kjdirectioner/aws-devops-webops-lab/actions/runs/52063724316)
- [Deploy Lab workflow](https://github.com/kjdirectioner/aws-devops-webops-lab/actions/workflows/cd.yml)
