# Reanimating My Personal Infrastructure...as Code

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen)](link-to-ci-status)
[![Version](https://img.shields.io/badge/version-0.1.0-blue)](link-to-releases)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MPL--2.0-green)](LICENSES)
[![Contributors](https://img.shields.io/badge/contributors-1-orange)](link-to-contributors)

> Rewriting 20+ years of ad-hoc scripts into a declarative, GitOps-like, closed-loop workflow for my personal infrastructure.

[![Demo](https://img.shields.io/badge/demo-watch-blue)](link-to-demo-or-screenshots)
[![Documentation](https://img.shields.io/badge/docs-read-green)](link-to-docs)

## Description

This repository documents the **re-animation** of personal infrastructure previously managed via 20+ years of ad-hoc scripts and manual "click-ops" (graphical/web UI interactions). The primary goals are to:

- Replace manual UI interactions with a **declarative, model-driven, GitOps-like workflow**.
- Implement a **closed-loop reconciliation system** that continuously detects and remediates drift.
- Maintain a clear separation between public configuration (committed to Git) and private access details (encrypted at rest).
- Serve as a learning vehicle to improve infrastructure-as-code (IaC) knowledge.

Following the maxim *"Make it work; Make it right; Make it fast"*, the project is structured around three major milestones:

1. **Foundations:** OpenTofu for cloud resources (VMs, DNS), Nornir for physical infrastructure and network devices, k3s for workloads, SOPS+age for secrets.
2. **Closed-Loop Automation:** Woodpecker CI for reactive reconciliation, systemd timers for proactive drift detection, and structured reporting for all layers.
3. **Self-Hosting & Hardening:** Gitea on k3s for fully self-contained GitOps, Netbox as inventory source-of-truth, 1Password for secrets rotation, and comprehensive observability.

## Architecture

```text
┌─────────────────────────────────────────────────────────────┐
│                      Git Repository (Gitea)                 │
│         public config + encrypted secrets (SOPS)            │
└──────────────────────────────┬──────────────────────────────┘
                               │ webhook / poll
                               ▼
┌──────────────────────────────────────────────────────────────────────────────┐
│                        NAS (Alpine Linux Host)                               │
│                                                                              │
│  ┌──────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │  LXC Container (Debian 12)       │  │  k3s Cluster (Alpine host)       │  │
│  │  — GitOps Controller             │  │                                  │  │
│  │  • Woodpecker CI                 │  │  Workloads:                      │  │
│  │  • Nornir (Python + scrapli)     │  │  • Gitea                         │  │
│  │  • OpenTofu, SOPS, kubectl, helm │  │  • Prometheus + Grafana          │  │
│  │  • Pixi environment              │  │  • Woodpecker agent              │  │
│  │  • systemd timers (drift detect) │  │  • Private container registry    │  │
│  └──────────────────────────────────┘  └──────────────────────────────────┘  │
│                                                                              │
│  ZFS pools, NFS/SMB shares                                                   │
└──────────────────────────────────────────────────────┬───────────────────────┘
                                                       │ SSH
                               ┌───────────────────────┼───────────────────────┐
                               ▼                       ▼                       ▼
                    ┌──────────────────┐  ┌────────────────┐  ┌───────────────────┐
                    │  Cloud VMs (API) │  │  Juniper Switch│  │ Firewall, AP, IoT │
                    │  Cloud DNS (API) │  │  (NETCONF/SSH) │  │ (SSH / vendor API)│
                    └──────────────────┘  └────────────────┘  └───────────────────┘
```

### Design Principles

- **Git is the single source of truth.** Every resource—cloud VMs, DNS records, switch configs, k3s workloads, firewall rules—is declared in this repository.
- **Public config, encrypted access.** The repo is public. All IPs, credentials, and access details are encrypted with SOPS + age. Only the age private key (stored on the controller) can decrypt.
- **Closed-loop reconciliation.** Woodpecker CI applies changes reactively on push. systemd timers run hourly drift detection proactively across all layers.
- **Minimal runtime dependencies.** The entire toolchain is declared in `pixi.toml`. Cloning and running `pixi install` reproduces the exact environment anywhere.

## Tech Stack

| Layer                   | Tool                                                                                | Notes                                       |
| ----------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------- |
| Cloud IaC               | [OpenTofu](https://opentofu.org/)                                                   | VMs, DNS (Linode + DigitalOcean)            |
| Physical IaC            | [Nornir](https://github.com/nornir-group/nornir)                                    | Python framework, full programmatic control |
| Network drivers         | [scrapli](https://github.com/scrapli/scrapli)                                       | Faster than netmiko, async-ready            |
| Container orchestration | [k3s](https://k3s.io/)                                                              | Single-node on Alpine NAS                   |
| System containers       | [Incus](https://linuxcontainers.org/incus/)                                         | LXC controller on Alpine host               |
| GitOps engine           | [Woodpecker CI](https://woodpecker-ci.org/)                                         | Lightweight, Go-based, self-hosted          |
| Secrets                 | [SOPS](https://github.com/getsops/sops) + [age](https://github.com/FiloSottile/age) | Encrypted-at-rest in Git                    |
| Environment management  | [Pixi](https://pixi.sh)                                                             | Reproducible toolchain via `pixi.toml`      |
| OS (NAS, firewall)      | [Alpine Linux](https://alpinelinux.org/)                                            | Lightweight, OpenRC, musl                   |
| OS (controller LXC)     | Debian 12                                                                           | systemd, glibc, predictable tooling         |
| OS (workstations)       | [EndeavourOS](https://endeavouros.com/) / Arch                                      | pacman, pixi for project envs               |

## Repository Structure

```text
infra/
├── pixi.toml                      # Controller environment declaration (PUBLIC)
├── pixi.lock                      # Locked dependency versions (PUBLIC)
├── cloud/
│   ├── dns-config.yaml            # DNS records (PUBLIC — they're public anyway)
│   ├── tfvars.yaml                # Non-sensitive OpenTofu defaults (PUBLIC)
│   ├── tofu/                      # OpenTofu HCL (PUBLIC)
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── modules/
│   │       ├── vm/
│   │       └── dns/
│   └── secrets/
│       └── tofu.tfvars.sops.yaml  # API tokens (ENCRYPTED)
├── nornir/
│   ├── config.yaml                # Nornir configuration
│   ├── inventory/
│   │   ├── hosts.yaml             # Host names, groups (PUBLIC — no IPs/users)
│   │   ├── groups.yaml            # Group config (PUBLIC — non-sensitive)
│   │   └── defaults.yaml          # Defaults (PUBLIC)
│   ├── tasks/                     # Python task functions
│   │   ├── base.py                # Packages, SSH, timezone (doas/sudo aware)
│   │   ├── nas.py                 # ZFS, k3s, Incus, NFS
│   │   ├── firewall.py            # nftables, dnsmasq
│   │   ├── network.py            # Juniper switch, AP (scrapli)
│   │   ├── cloud.py               # UFW, nginx (Debian, sudo)
│   │   └── workstation.py         # pacman packages, pixi projects, dotfiles
│   ├── runners/                   # Entry points
│   │   ├── reconcile.py           # Full apply
│   │   ├── drift_check.py         # Read-only drift detection
│   │   └── deploy_k3s.py          # k3s manifests + Helm releases
│   ├── utils/
│   │   ├── sops.py                # SOPS decryption helper
│   │   └── secrets.py              # Secret loading + OpenTofu output injection
│   └── templates/                 # Jinja2 templates
│       ├── junos/
│       ├── nftables/
│       ├── dnsmasq/
│       ├── nginx/
│       └── k3s/
├── k3s/
│   ├── manifests/                 # Kubernetes YAML, ordered by subdirectory
│   └── helm/                      # Helm releases with values overrides
├── secrets/                       # SOPS-encrypted host/group vars
│   ├── hosts/
│   │   ├── nas.sops.yaml          # NAS IP, user, ZFS devices
│   │   ├── firewall.sops.yaml     # Firewall IP, user, port forward dests
│   │   ├── switch-juniper-01.sops.yaml
│   │   └── ...
│   └── groups/
│       ├── all.sops.yaml          # Webhooks, subnets, DNS servers
│       └── baremetal.sops.yaml   # SSH keys, known hosts
├── .woodpecker/                   # CI pipeline definitions
│   ├── reconcile-infra.yml
│   ├── tofu-apply.yml
│   └── drift-check.yml
├── scripts/
│   ├── bootstrap-controller.sh    # One-time LXC setup
│   └── link-secrets.sh            # Symlink encrypted files for Ansible compat
├── .sops.yaml                     # SOPS config (PUBLIC — age pubkey only)
├── .gitignore
└── README.md
```

## Usage

### Prerequisites

- A machine (or LXC container) with network access to all infrastructure
- [Pixi](https://pixi.sh) installed
- The `age` private key for SOPS decryption (stored at `/opt/infra/secrets/age.key`)

### Quick Start

Clone the repository and reproduce the environment:

```bash
git clone git@git.saha.la:e.j./infra.git /opt/infra
cd /opt/infra
pixi install
export SOPS_AGE_KEY_FILE=/opt/infra/secrets/age.key
```

### Available Tasks

All tasks are defined in `pixi.toml` and invoked via `pixi run <task>`:

| Task               | Description                                                         |
| ------------------ | ------------------------------------------------------------------- |
| `reconcile`        | Full apply: Nornir pushes desired state to all reachable hosts      |
| `drift-check`      | Read-only: Nornir detects drift across all layers, exits 1 if found |
| `deploy-k3s`       | Apply k3s manifests and Helm releases to the NAS cluster            |
| `deploy-k3s-check` | Read-only: detect k3s manifest and Helm release drift               |
| `tofu-apply`       | Create/update cloud VMs and DNS records via OpenTofu                |
| `tofu-output`      | Export OpenTofu outputs to `.tofu/output.json` for Nornir           |
| `sync-all`         | Run tofu-apply → tofu-output → deploy-k3s → reconcile               |
| `drift-all`        | Run tofu-plan → drift-check → deploy-k3s-check                      |

### Examples

Deploy everything (cloud + physical + k3s):

```bash
pixi run sync-all
```

Check for drift across all layers (read-only):

```bash
pixi run drift-all
```

Apply only the Juniper switch configuration:

```bash
pixi run reconcile -- --hosts switch-juniper-01
```

### Drift Detection (Automated)

The controller LXC runs systemd timers for proactive drift detection:

- **Hourly:** `nornir-drift.service` runs `pixi run drift-all`
- **Daily:** `tofu-apply.service` runs `pixi run tofu-apply` (full cloud reconciliation)
- **On failure:** Alert webhook fires with structured JSON report

Drift reports are structured JSON with per-host, per-check granularity:

```json
{
  "timestamp": "2026-07-12T14:32:18Z",
  "summary": {
    "total_hosts": 9,
    "hosts_with_drift": 1,
    "checks_run": 27,
    "checks_passed": 25,
    "checks_failed": 2
  },
  "hosts": {
    "nas": {
      "checks": [
        { "check": "k3s_status", "passed": true, "drift": true, "result": { "issues": ["k3s node not Ready"] } }
      ],
      "drift": true
    }
  }
}
```

## Secrets Management

### What's Public vs Encrypted

| File                        | Visibility      | Contents                                     |
| --------------------------- | --------------- | -------------------------------------------- |
| `inventory/hosts.yaml`      | 🌍 Public       | Group structure, host aliases                |
| `inventory/groups.yaml`     | 🌍 Public       | Config defaults, package lists, templates    |
| `host_vars/*.yaml`          | 🌍 Public       | Config structure (ZFS pools, zones, exports) |
| `host_vars/*.sops.yaml`     | 🔒 Encrypted    | Per-host IPs, credentials, device paths      |
| `group_vars/*.sops.yaml`    | 🔒 Encrypted    | Subnets, webhooks, SSH keys                  |
| `cloud/dns-config.yaml`     | 🌍 Public       | DNS records (they're public anyway)          |
| `cloud/tfvars.yaml`         | 🌍 Public       | Non-sensitive OpenTofu defaults              |
| `cloud/secrets/*.sops.yaml` | 🔒 Encrypted    | Cloud provider API tokens                    |
| `.sops.yaml`                | 🌍 Public       | Age public key for encryption                |
| `secrets/age.key`           | 🚫 Never in Git | Age private key (controller only)            |

### Adding or Updating Secrets

```bash
# Edit an encrypted file in-place (requires age key)
export SOPS_AGE_KEY_FILE=/opt/infra/secrets/age.key
sops secrets/hosts/nas.sops.yaml

# Create a new encrypted file
sops --age age1<your-pubkey> --encrypt --in-place secrets/hosts/new-host.sops.yaml
```

### How the Public/Encrypted Split Works

The public repository describes **what** the infrastructure is and **how** it's configured. The encrypted layer describes **where** it is and **how to reach it**.

Nornir's `inject_secrets()` function loads the public inventory, then merges SOPS-decrypted group-level and host-level secrets at runtime. OpenTofu outputs (VM IPs, DNS records) are also injected dynamically after `tofu apply`.

The `age` private key lives **only** on the controller LXC. Nobody cloning the public repo can decrypt anything without it.

## Testing

```bash
# Run Nornir drift check (read-only, no changes)
pixi run drift-check

# Run OpenTofu plan (no changes applied)
pixi run tofu-plan

# Run k3s drift check
pixi run deploy-k3s-check

# Full read-only validation across all layers
pixi run drift-all
```

## Roadmap

### Make it work

- [ ] A single command to deploy everything (`pixi run sync-all`)
- [ ] Everything is defined as code
- [ ] Automated bare metal provisioning
  - [ ] Controller set up (Incus LXC on Alpine)
  - [ ] OS configuration (Nornir tasks for Alpine + Debian)
- [ ] Automated cluster creation (k3s on Alpine)
- [ ] Automated application deployment (Helm + manifests via deploy_k3s.py)
- [ ] Automated DNS management (OpenTofu, multi-provider: Linode + DigitalOcean)
- [ ] Initialize GitOps repository on Gitea automatically
- [ ] NAS applications
  - [ ] Gitea
  - [ ] Woodpecker
  - [ ] Private container registry
  - [ ] Homepage
- [ ] Declarative secret management (SOPS + age)

### Make it right

1Password Secrets Integration
Netbox Source-of-Truth Implementation

- [ ] NAS applications
  - [ ] Kanidm
    - [ ] SSO
  - [ ] 1Password server
- [ ] Automated testing
- [ ] Security audit
  - [ ] Automated certificate management
  - [ ] Replace all service account passwords with randomly generated ones
- [ ] Observability
  - [ ] Monitoring
  - [ ] Logging
  - [ ] Alerting

- [ ] Define [SLOs](https://en.wikipedia.org/wiki/Service-level_objective):
  - [ ] 70% availability (might break in the weekend due to new experimentation)

  - [ ] Bare-metal OS rolling upgrade
  - [ ] Kubernetes version rolling upgrade
  - [ ] Application version upgrade
  - [ ] Encrypted backups
  - [ ] Secrets rotation
  - [ ] Self healing (closed-loop drift detection + reconciliation)
- [ ] Secure by default
  - [ ] SELinux
  - [ ] Network policies
- [ ] Static code analysis
- [ ] Chaos testing
- [ ] Minimal dependency on external services
- [ ] Complete documentation
  - [ ] Diagrams as code
  - [ ] Walkthrough tutorial and feature demo
- [ ] Configuration script for new users (`pixi install`)
- [ ] More dashboards and alert rules
- [ ] SLOs:
  - [ ] 99.9% availability (less than 9 hours of downtime per year)
  - [ ] 99.99% data durability
- [ ] Clear upgrade path
- [ ] Additional applications
  - [ ] Matrix with bridges
  - [ ] VPN services
  - [ ] Blog
  - [ ] [Development dashboard](TBD)

### Make it fast

Speed however, is a consequence, rather than a true goal.

- [ ] Fully *automatic*, not just *automated* (self-healing drift remediation without human approval)

## License

This project is dual-licensed under:

- Apache-2.0
- MPL-2.0

See the LICENSE files for details.

## Acknowledgments

- [README Template](https://github.com/othneildrew/Best-README-Template)
- [Khue's Homelab](https://github.com/khuedoan/homelab)
- [Experiments with UniFi, Netbox, and Pulumi](https://scottstuff.net/posts/2024/11/18/unifi-netbox-and-pulumi/)

## Contributors

<!-- ALL-CONTRIBUTORS-BADGE:START - Do not remove or modify this section -->

<!-- ALL-CONTRIBUTORS-BADGE:END -->

Thanks goes to these wonderful people (emoji key):

<!-- ALL-CONTRIBUTORS-LIST:START - Do not remove or modify this section --> <!-- prettier-ignore-start --> <!-- markdownlint-disable --> <table> <tr> <td align="center"><a href="https://github.com/ejsdotsh"><img src="https://via.placeholder.com/100" width="100px;" alt=""/><br /><sub><b>e.j. sahala</b></sub></a><br /><a href="#code-ejsdotsh" title="Code">💻</a> <a href="#maintenance-ejsdotsh" title="Maintenance">🚧</a></td> </tr> </table> <!-- markdownlint-restore --> <!-- prettier-ignore-end --> <!-- ALL-CONTRIBUTORS-LIST:END -->

Made with ❤️ by e.j. sahala
