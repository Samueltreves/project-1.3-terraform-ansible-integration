# Project 1.3: End-to-End Terraform + Ansible Integration

Automated infrastructure provisioning and configuration management on AWS using **Terraform**, **Ansible**, **Docker**, **Nginx**, **Prometheus Node Exporter**, and **GitHub Actions (OIDC)** — orchestrated via a single `Makefile` entry point.

---

## Architecture Overview

```mermaid
flowchart TB
    subgraph Dev["Developer / Local WSL"]
        MK["Makefile\n(make deploy / test / destroy)"]
    end

    subgraph CI["GitHub & CI/CD"]
        GH["GitHub Repository\n(main & PRs)"]
        GHA["GitHub Actions\n(deploy-stack.yml)"]
        LINT["TFLint + ansible-lint\n& Syntax Checks"]
        OIDC["AWS OIDC\n(Temporary Credentials)"]
    end

    subgraph AWS["AWS Cloud (eu-central-1)"]
        subgraph IaC["Provisioned by Terraform"]
            IAM["IAM Role & Profile\n(AmazonSSMManagedInstanceCore)"]
            SG["Security Group\nPort 80 (HTTP)\nPort 9100 (Internal VPC only)"]
            EC2["EC2 t3.micro (Ubuntu 22.04)\nTag: Role=webserver"]
        end

        subgraph Config["Configured by Ansible (via SSM)"]
            COMMON["Role: common\n(Hardening, fail2ban, Docker)"]
            WEBAPP["Role: webapp\n(Nginx Proxy :80 -> App :8080)"]
            NODE["Role: node_exporter\n(Metrics :9100 / systemd)"]
        end
    end

    subgraph Mon["Observability"]
        PROM["Prometheus\n(Pull / Scrape :9100)"]
        GRAF["Grafana\n(Dashboards)"]
    end

    MK -->|1. infra-up| IaC
    MK -->|2. configure| Config
    GH --> GHA
    GHA --> LINT
    GHA --> OIDC
    OIDC -->|terraform plan| IaC

    IAM --> EC2
    SG --> EC2
    EC2 -.->|Dynamic Inventory\naws_ec2.yml| COMMON
    COMMON --> WEBAPP
    COMMON --> NODE
    NODE -->|metrics :9100| PROM
    PROM --> GRAF
```

---

## Security Model

* **Zero SSH Exposure:** Port `22` is completely closed. Ansible connects securely through **AWS Systems Manager (SSM)** using an IAM Instance Profile (`AmazonSSMManagedInstanceCore`).
* **Least Privilege Network Access:**
  * Port `80` (HTTP) is exposed only through the **Nginx Reverse Proxy** (`webapp-proxy`), keeping the application container isolated on internal port `8080`.
  * Port `9100` (Node Exporter metrics) is restricted to **internal VPC CIDR blocks** (`10.0.0.0/8`, `172.16.0.0/12`).
* **Keyless CI/CD (OIDC):** GitHub Actions authenticates to AWS via **OpenID Connect (OIDC)** using short-lived temporary credentials — no static `AWS_ACCESS_KEY_ID` or `AWS_SECRET_ACCESS_KEY` stored in GitHub Secrets.
* **Host Hardening:** The `common` Ansible role installs and enables `fail2ban` and runs `node_exporter` under a dedicated non-login system user (`node_exporter`).

---

## AWS Tagging Strategy

| Tag Key | Value | Purpose |
| :--- | :--- | :--- |
| `Name` | `project-1-3-webserver` | Human-readable instance identification |
| `Role` | `webserver` | Targeted by Ansible Dynamic Inventory (`tag_Role_webserver`) |

---

## Prerequisites

* AWS Account with CLI credentials configured locally (region: `eu-central-1`)
* **Terraform** >= `1.5.0`
* **Ansible** with `amazon.aws` collection
* **GNU Make**

---

## Quick Start (Orchestration via Makefile)

| Command | Description |
| :--- | :--- |
| `make help` | Show all available commands |
| `make test` | Validate Terraform config and Ansible playbook syntax (0 cost) |
| `make infra-up` | Initialize and apply Terraform infrastructure in AWS |
| `make configure` | Run Ansible `playbooks/site.yml` against tagged EC2 instances |
| `make deploy` | Run end-to-end provisioning and configuration (`infra-up` + `configure`) |
| `make destroy` | Tear down all Terraform-managed AWS resources |

### Example Workflow

```bash
# 1. Validate locally before touching AWS
make test

# 2. Provision infrastructure and configure services
make deploy

# 3. Clean up all AWS resources when finished
make destroy
```

---

## CI/CD Pipeline

Every push to `main` and every Pull Request triggers `.github/workflows/deploy-stack.yml`:
1. **Lint & Validate:** Runs `terraform fmt -check`, `terraform validate`, `TFLint`, `ansible-playbook --syntax-check`, and `ansible-lint`.
2. **Terraform Plan (AWS OIDC):** Runs `terraform plan` when `AWS_ROLE_ARN` repository variable is configured.
