# CUE Infrastructure Intent

> Rewriting 20+ years of ad-hoc scripts and click-ops into a declarative, closed-loop workflow for managing my personal infrastructure.

From [Designing Network Automation at Scale](https://designingnetworkautomation.com/), this repo holds my [intent](https://designingnetworkautomation.com/series/part1-rethinking-networking-with-automation/03-architectural-thinking/):

> ... the logic to handle and the persistence layer to store the desired state ...

[![Documentation](https://img.shields.io/badge/docs-read-green)](./docs/)

## Built With

CUE is used to define the intent and configuration for my infrastructure. Markdown is used for the content. The CUE
materializes (exports) to JSON consumable by Ansible, [asb](https://github.com/ejsdotsh/asb).

**future** [ejsb](https://github.com/ejsdotsh/ejsb) (Pulumi Automation API)

**future** Website and blog content is written in Markdown (using Helix and/or Obsidian), rendered using Hugo, and
pushed to my webserver (replacing Github Actions).

## Repository Structure

```text
infrastructure/
├── configs
│   ├── asb.cue
│   ├── globals.cue
│   └── nodes
├── content
│   ├── blog
│   │   ├── content
│   │   │   └── blog
│   │   └── static
│   │       ├── favicons
│   │       └── images
│   └── website
│       ├── content
│       │   ├── categories
│       │   ├── projects
│       │   └── tags
│       ├── data
│       └── static
│           ├── favicons
│           └── images
├── .gitignore
├── cue.mod
├── docs
├── export
├── LICENSES
├── schemas
│   └── infra.cue
├── .sops.yaml
├── README.md
└── vault.sops.yml
```

## Usage

### Prerequisites

* [pgavlin/dawn](https://github.com/pgavlin/dawn) as the polyglot build system
* CUE for intent validation and exporting the configuration
* The `age` private key for SOPS decryption
* Hugo for static site generation (future)
* REUSE for license verification

```sh
reuse lint

dawn build //:asb
```

## License

This project uses [REUSE](https://reuse.software/) to manage multiple licenses:

* [![MPL-2.0](https://img.shields.io/badge/License-MPL%202.0-brightgreen.svg)](./LICENSES/MPL-2.0.txt)
* [![Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](./LICENSES/Apache-2.0.txt)
* [![CC BY-SA 4.0](https://img.shields.io/badge/License-CC--4.0--BY--SA-lightgrey)](./LICENSES/CC-BY-SA-4.0.txt)

See [LICENSES](./LICENSES/) for details.

## Acknowledgments

* [README Template](https://github.com/othneildrew/Best-README-Template)

Made with ❤️ by [j. e.j. sahala](https://ej.saha.la)
