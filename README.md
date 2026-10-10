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
3. **Self-Hosting & Hardening:** Forgejo on k3s for fully self-contained GitOps, Netbox as inventory source-of-truth, 1Password for secrets rotation, and comprehensive observability.

## Architecture

```text
┌─────────────────────────────────────────────────────────────┐
│                      Git Repository (Forgejo)               │
│         public config + encrypted secrets (SOPS)            │
└──────────────────────────────┬──────────────────────────────┘
                               │ webhook / poll
                               ▼
┌──────────────────────────────────────────────────────────────────────────────┐
│                        NAS (Alpine Linux Host)                               │
│                                                                              │
│  ┌──────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │  LXC Container (Debian 13)       │  │  k3s Cluster (Alpine host)       │  │
│  │  — GitOps Controller             │  │                                  │  │
│  │  • Woodpecker CI                 │  │  Workloads:                      │  │
│  │  • Ansible ('asb' repo)          │  │  • Forgejo                       │  │
│  │  • OpenTofu, SOPS, kubectl, helm │  │  • Prometheus + Grafana          │  │
│  │  • ~~Pixi environment~~          │  │  • Woodpecker agent              │  │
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

## Tech Stack

| Layer                   | Tool                                                                                | Notes                                       |
| ----------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------- |
| System containers       | [Incus](https://linuxcontainers.org/incus/)                                         | LXC controller on Alpine host               |
| GitOps engine           | [Woodpecker CI](https://woodpecker-ci.org/)                                         | Lightweight, Go-based, self-hosted          |
| Secrets                 | [SOPS](https://github.com/getsops/sops) + [age](https://github.com/FiloSottile/age) | Encrypted-at-rest in Git                    |
| OS (NAS, firewall)      | [Alpine Linux](https://alpinelinux.org/)                                            | Lightweight, OpenRC, musl                   |
| OS (controller LXC)     | Debian 13                                                                           | systemd, glibc, predictable tooling         |
| OS (workstations)       | [EndeavourOS](https://endeavouros.com/) / Arch                                      | pacman, pixi for project envs               |

## Repository Structure

```text
infrastructure/
├── configs/
│   ├── dns-config.yaml            # DNS records (PUBLIC — they're public anyway)
├── .sops.yaml                     # SOPS config (PUBLIC — age pubkey only)
├── vault.sops.yaml                # SOPS encrypted vault file
├── .gitignore
└── README.md
```

## Usage

### Prerequisites

- A machine (or LXC container) with network access to all infrastructure
- The `age` private key for SOPS decryption (stored at `/opt/infra/secrets/age.key`)

### Quick Start

Clone the repository and reproduce the environment:

```bash
git clone git@git.saha.la:infrastructure.git /opt/infrastructure
cd /opt/infrastructure
export SOPS_AGE_KEY_FILE=/opt/infra/secrets/age.key
```

## Roadmap

### Make it work

- [ ] Everything is defined as code
- [ ] Initialize GitOps repository on Forgejo automatically
- [ ] NAS applications
  - [ ] Forgejo
  - [ ] Woodpecker
  - [ ] Private container registry
  - [ ] Homepage
- [ ] Declarative secret management (SOPS + age)
- [ ] Website and blog/digital garden content is automagically built and deployed

### Make it right

~~1Password Secrets Integration~~
~~Netbox Source-of-Truth Implementation~~

~~- [ ] A single command to deploy everything (`pixi run sync-all`)~~
- [ ] Automated bare metal provisioning
  - [ ] Controller set up (Incus LXC on Alpine)
  - [ ] OS configuration (Nornir tasks for Alpine + Debian)
- [ ] Automated cluster creation (k3s on Alpine)
- [ ] Automated application deployment (Helm + manifests via deploy_k3s.py)
- [ ] Automated DNS management (OpenTofu, multi-provider: Linode + DigitalOcean)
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
~~- [ ] Configuration script for new users (`pixi install`)~~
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
