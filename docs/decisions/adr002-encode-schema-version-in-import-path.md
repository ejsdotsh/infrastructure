---
created: 2026-12-27
updated: 2026-12-28T10:02
status: accepted
authors:
  - "[[REFERENCES/J. E.J. Sahala|J. E.J. Sahala]]"
tags:
  - adr
url:
  - https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr002-encode-schema-version-in-import-path.md
---

# ADR002 - Encode Schema Version in Import Path

## Context and Problem Statement

With [[NOTES/Infrastructure ADR001 Use Cue for Infrastructure Intent|ADR001]] making CUE the intent language, I need a way to version the schemas so existing configs keep validating against the schema they were written for, while new configs can adopt an updated one. CUE infers a package's identity from its import path, so the versioning scheme has to work with that rule rather than against it.

## Decision Drivers

* **Backward compatibility** - configs written against v1 must keep passing `cue vet`.
* **Explicit targeting** - the schema version a config uses must be obvious from its import.
* **Coexistence** - multiple schema versions must be able to live side by side.
* **Gradual migration** - must support incremental changes and upgrades.
* **No special tooling** - the scheme uses only CUE's language mechanics.

## Considered Options

* Encode the version in the directory / import path (`schemas/v1`), with the package named after the version (`package v1`).
* Use one `schemas` package and encode a `#version` field inside each schema.
* Split each version into its own module / repository.

## Decision Outcome

Chosen option: **encode the version in the path** (`schemas/v1` → `package v1`), because this keeps import versions explicit while also supporting version coexistence.

### Consequences

* Good: the version is explicit in the import path (`.../schemas/v1`) and multiple versions can coexist without interference.
* Good: migration is incremental.
* Neutral: CUE recommends that the file path's last segment match the `package` name (`schemas/v1/` → `package v1`).
* Bad: adopting a new version means multiple version imports and manually updating every consumer.

### Confirmation

* `schemas/v1/*.cue` declares `package v1`.
* Configs import `github.com/ejsdotsh/infrastructure/schemas/v1` and reference
  `v1.#Node`, `v1.#Site`, etc.
* `cue vet ./... -c` passes (`-c` means that unused definitions are treated as errors).

## Pros and Cons of the Options

### Version in the path

* Good: explicit, idiomatic, versions coexist.
* Good: mirrors Go-style semantic import versioning.
* Bad: the version is in every import path.

### Version field in each schema

* Good: no path churn.
* Bad: CUE cannot resolve a package by an inner field; every config would see one
  schema, so there is no real versioning.

### Separate module per version

* Good: strong isolation.
* Bad: too labor-intensive for solo maintenance.

## More Information

This decision follows from [ADR001](https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr001-use-cue-for-infrastructure-intent.md) (CUE as the intent language). The CUE package/path rule that drives this scheme is part of the language spec. The repo layout is described in `docs/DESIGN.md`.
