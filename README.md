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

1. **Monolithic Pulumi Program:** A single `pulumi up` command to provision and configure existing cloud (DNS, web) and NAS resources, initially using Pulumi's ESC and cloud for state.
2. **Secrets & Inventory:** Programmatic management of secrets via **1Password** and integration of **Netbox** as the source-of-truth for inventory and configuration data.

## Features

- **Model-Driven Provisioning:** Replaces click-ops with declarative code.
- **Secrets Management:** Planned integration with 1Password.
- **Observability:** Comprehensive monitoring, alerting, and dashboarding.
- **Inventory Source-of-Truth:** Netbox integration for accurate infrastructure mapping.
- **Automated Workflow:** GitOps-style updates for web servers, NAS, and network gear.

## Installation

### Prerequisites

- [Go](https://go.dev/) (version requirement)
- [Pulumi CLI](https://www.pulumi.com/) (version requirement)
- [CUE](https://cuelang.org) (for validation)
- Access to DigitalOcean, Linode, and local network resources

### Quick Start

```bash
# Clone the repository
git clone https://[host]/[username]/[repo-name].git

# Navigate to project directory
cd [repo-name]

# Install Go dependencies
go mod download

# Initialize Pulumi stack (if not already done)
pulumi stack init [stack-name]

# Preview the infrastructure changes
pulumi preview

# Apply the changes
pulumi up
Usage
Basic Execution
The core workflow relies on the Pulumi CLI. Ensure your environment variables (or Pulumi ESC) are configured with necessary credentials before running:

# Deploy the entire infrastructure stack
pulumi up
Configuration & Validation
Configuration data is managed via Pulumi ESC. Validation of configuration models is performed using CUE:

# Validate CUE models against the configuration
cue vet ./config/...
Command Line Interface
# View current state
pulumi stack

# Destroy the infrastructure (use with caution)
pulumi destroy
```

## Documentation

Full documentation is available at: [link-to-documentation]

- Architecture Overview
- Netbox Integration Guide
- 1Password Secrets Setup
- FAQ

## Contributing

We welcome contributions! Please see our Contributing Guide for details.

### Development Setup

```bash
# Fork or branch the repository
git clone https://[host]/[username]/[repo-name].git

# Create a branch
git checkout -b feature/your-feature-name

# Make changes and commit
git commit -m "feat: add new infrastructure component"

# Push and create merge/pull request
git push origin feature/your-feature-name
```

### Code Style

- Follow Go formatting standards (gofmt)
- Run CUE validators before committing
- Ensure all new resources have corresponding tests

### Testing

```bash
# Run unit tests
go test ./...

# Run integration tests (requires live environment)
go test -tags=integration ./...
```

## Roadmap

See ROADMAP.md for planned features and improvements.

### Current Focus:

Monolithic Pulumi program (Phase 1)
1Password Secrets Integration
Netbox Source-of-Truth Implementation
Rebuilding Octopik3s

## Support

- Email: [ej@saha.la]
- Chat: [chat-platform-link]
- Issues: [issues-link]
- Discussions: [discussions-link]

## License

This project is dual-licensed under:

Apache-2.0
MPL-2.0
See the LICENSE files for details.

## Acknowledgments

Scott Stuff for inspiration regarding Unifi, Netbox, and Pulumi integration.
The Pulumi community for excellent tooling.
The Netbox Labs team for robust inventory management.

## Contributors

<!-- ALL-CONTRIBUTORS-BADGE:START - Do not remove or modify this section -->

<!-- ALL-CONTRIBUTORS-BADGE:END -->

Thanks goes to these wonderful people (emoji key):

<!-- ALL-CONTRIBUTORS-LIST:START - Do not remove or modify this section --> <!-- prettier-ignore-start --> <!-- markdownlint-disable --> <table> <tr> <td align="center"><a href="https://github.com/ejsdotsh"><img src="https://via.placeholder.com/100" width="100px;" alt=""/><br /><sub><b>e.j. sahala</b></sub></a><br /><a href="#code-ejsdotsh" title="Code">💻</a> <a href="#maintenance-ejsdotsh" title="Maintenance">🚧</a></td> </tr> </table> <!-- markdownlint-restore --> <!-- prettier-ignore-end --> <!-- ALL-CONTRIBUTORS-LIST:END -->

Made with ❤️ by e.j. sahala
