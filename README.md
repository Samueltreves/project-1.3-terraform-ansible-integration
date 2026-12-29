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
