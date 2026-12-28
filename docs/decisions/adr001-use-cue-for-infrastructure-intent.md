---
created: 2026-12-27
updated: 2026-12-28T10:00
status: accepted
authors:
  - "[[REFERENCES/J. E.J. Sahala|jejs]]"
tags:
  - adr
url:
  - https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr001-use-cue-for-infrastructure-intent.md
---

# ADR001 - Use CUE for Infrastructure Intent

## Context and Problem Statement

I want to describe the desired state of my infrastructure - sites, nodes, services, clusters - in one type-checked language that is both human- and machine-readable, and that exports to the formats downstream tools consume. Today that intent is scattered across hand-written YAML/JSON and ad-hoc scripts, with no way to validate it before it reaches a device.

## Decision Drivers

* **Single source of intent** - define intent in one language rather than splitting it across YAML, JSON, HCL, Pulumi code.
* **Type safety and validation** - invalid or incorrect data must be caught before being committed or applied.
* **Composability** - the data structures must be composable, and support all deployed combinations of physical and logical devices and services.
* **Exportability** - the intent data must serialize / materialize cleanly to the expected input format that the executors require (e.g. the Ansible executor consumes JSON formatted as `ansible-inventory --list`).
* **Scalability** - the language must be capable of representing tens-of-thousands of sites, systems, and services, while still being manageable / managed by one person.

## Considered Options

* [CUE](https://cuelang.org/)
* [HCL](https://github.com/hashicorp/hcl)
* YAML + [JSON Schema](https://json-schema.org/)
* [Dhall](https://dhall-lang.org/) / [Nickel](https://nickel-lang.org/)

## Decision Outcome

Chosen option: **CUE**, because it unifies schema (shape), config (values), and validation (type-checking and unification) in one language, and exports directly to the JSON contract that each executor consumes.

### Consequences

* Good: one language for both `schemas/` (shape) and `configs/` (values), where unification lets each schema constrain (validate) every instance of it.
* Good: `cue export -e ./configs:<site> --out yaml` produces the validated export contract with no glue code.
* Neutral: existing hand-written YAML/JSON migrates incrementally per site as it is touched.
* Neutral: versioning occurs at the module rather than at the package, requiring a workaround using the package's name and the repo layout - see [ADR002](https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr002-encode-schema-version-in-import-path.md).
* Neutral: the unification/constraint model is math-based (lattice theory), which is unintuitive and advanced.

### Confirmation

* `schemas/` defines the shapes of the data.
* `configs/` holds the values.
* `cue vet ./...` validates the values against the schemas.
* `cue export -e ./configs:<site> --out yaml` materializes the validated export(s).

## Pros and Cons of the Options

### CUE

* Good: unifies data with strong type constraints.
* Good: first-class schema validation (`cue vet`) and JSON export (`cue export`).
* Neutral: based on lattice theory (values unify to their most specific consistent form), and the package/path rules require special consideration (ADR002).

### HCL

* Good: HCL is the syntax and API of OpenTofu/Terraform, which has a huge selection of provider modules.
* Bad: tied to Terraform/OpenTofu conventions (state, providers, plan/apply), and a poor fit for arbitrary export contracts and stateless resources.

### YAML + JSON Schema

* Good: the common, low-effort entrypoint.
* Bad: weak composition and validation is bolted on.

### Dhall / Nickel

* Good: typed, expressive.
* Bad: smaller ecosystems with slightly different design goals and fewer tooling integrations.

## More Information

The intent model (sites, systems, services, etc.) and the materialization-to-provisioning pipeline are described in `docs/DESIGN.md`. Schema versioning is decided separately in [ADR002](https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr002-encode-schema-version-in-import-path.md).
