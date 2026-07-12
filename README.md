# Reanimating My Personal Infrastructure...as Code

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen)](link-to-ci-status)
[![Version](https://img.shields.io/badge/version-0.1.0-blue)](link-to-releases)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MPL--2.0-green)](LICENSES)
[![Contributors](https://img.shields.io/badge/contributors-1-orange)](link-to-contributors)

> Rewriting 20+ years of ad-hoc scripts into a model-driven, GitOps-like workflow for my personal infrastructure.

[![Demo](https://img.shields.io/badge/demo-watch-blue)](link-to-demo-or-screenshots)
[![Documentation](https://img.shields.io/badge/docs-read-green)](link-to-docs)

## Description

This repository documents the **re-animation** of personal infrastructure previously managed via 20+ years of ad-hoc scripts and manual "click-ops" (graphical/web UI interactions). The primary goals are to:

- Replace manual UI interactions with a **model-driven and GitOps-like workflow**.
- Implement comprehensive **observability, monitoring, testing, and alerting**.
- Serve as a learning vehicle to improve infrastructure-as-code (IaC) knowledge.

Following the maxim *"Make it work; Make it right; Make it fast"*, the project is structured around two major milestones:

1. **Monolithic Pulumi Program:** A single `pulumi up` command to provision and configure existing cloud (DNS, web) and NAS resources.
2. **Secrets & Inventory:** Programmatic management and integration of **1Password** and **Netbox**, and migration from Pulumi's ESC and cloud for state and secrets.

### Features

- **Model-Driven Provisioning:** Replaces click-ops with declarative code.
- **Secrets Management:** Planned integration with 1Password.
- **Observability:** Comprehensive monitoring, alerting, and dashboarding.
- **Inventory Source-of-Truth:** Netbox integration for accurate infrastructure mapping.
- **Automated Workflow:** GitOps-style updates for web servers, NAS, and network gear.

## Tech Stack

- [Go](https://go.dev/)
- [Pulumi CLI](https://www.pulumi.com/)
- [CUE](https://cuelang.org)
- [Linode](https://www.linode.com)
- [DigitalOcean](https://www.digitalocean.com)
- [Alpine Linux](https://alpinelinux.org/)

## Usage

The core workflow currently relies on the Pulumi CLI.

Deploy the entire infrastructure stack:

```sh
pulumi up --yes
```

Configuration data is managed via Pulumi ESC:

```sh
pulumi esc edit ejsdotsh/uw/esc
```

Validation of configuration models is performed using CUE:

```sh
cue vet ./config/...
```

View current state

```sh
pulumi stack
```

Destroy the infrastructure (use with caution)

```sh
pulumi destroy
```

### Testing

```bash
# Run unit tests
go test ./...

# Run integration tests (requires live environment)
go test -tags=integration ./...
```

## Roadmap

### Make it work

- [ ] A single command to deploy everything

- [x] Everything is defined as code
- [x] Automated bare metal provisioning
  - [x] Controller set up (Docker)
  - [x] OS installation (PXE boot)
- [x] Automated cluster creation (k3s)
- [x] Automated application deployment (ArgoCD)
- [x] Automated DNS management
- [x] Initialize GitOps repository on Gitea automatically

- [ ] NAS applications
  - [ ] Gitea
  - [ ] Woodpecker
  - [ ] Private container registry
  - [ ] Homepage

Rebuilding Octopik3s

### Make it right

1Password Secrets Integration
Netbox Source-of-Truth Implementation

- [ ] NAS applications
  - [ ] Kanidm
  - [ ] 1Password server

- [x] SSO
  - [x] Automated certificate management
  - [x] Declarative secret management
  - [ ] Replace all default passwords with randomly generated ones
  - [x] Expose services to the internet securely with Cloudflare Tunnel
- [ ] Automated testing
- [ ] Security audit

- [x] Observability
  - [x] Monitoring
  - [x] Logging
  - [x] Alerting

- [x] Only use open-source technologies (except external managed services in `./external`)
- [ ] Backup solution (3 copies, 2 seperate devices, 1 offsite)
- [ ] Define [SLOs](https://en.wikipedia.org/wiki/Service-level_objective):
  - [ ] 70% availability (might break in the weekend due to new experimentation)

  - [x] Bare-metal OS rolling upgrade
  - [x] Kubernetes version rolling upgrade
  - [x] Application version upgrade
  - [ ] Encrypted backups
  - [ ] Secrets rotation
  - [x] Self healing
- [ ] Secure by default
  - [ ] SELinux
  - [ ] Network policies
- [ ] Static code analysis
- [ ] Chaos testing
- [x] Minimal dependency on external services
- [ ] Complete documentation
  - [x] Diagram as code
  - [x] Book (this book)
  - [ ] Walkthrough tutorial and feature demo (video)
- [x] Configuration script for new users
- [ ] More dashboards and alert rules
- [ ] SLOs:
  - [ ] 99,9% availability (less than 9 hours of downtime per year)
  - [ ] 99,99% data durability
- [ ] Clear upgrade path
- [ ] Additional applications
  - [ ] Matrix with bridges
  - [ ] VPN server
  - [ ] PeerTube
  - [x] Blog
  - [ ] [Development dashboard](https://github.com/khuedoan/homelab-backstage)

### Make it fast

Speed however, is a consequence, rather than a true goal.

- [ ] Fully *automatic*, not just *automated*

## License

This project is dual-licensed under:

Apache-2.0
MPL-2.0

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
