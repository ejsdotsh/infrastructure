---
created: 2026-09-12
updated: 2026-12-28T09:49
status: accepted
authors:
  - [[REFERENCES/J. E.J. Sahala|jejs]]"
tags:
  - adr
url:
  - https://github.com/ejsdotsh/dotfiles/blob/main/docs/decisions/adr000-use-madr-for-decisions.md
  - https://github.com/ejsdotsh/infrastructure/blob/main/docs/decisions/adr000-use-madr-for-decisions.md
---

# ADR000 - Use MADR Template For Decisions

## Context and Problem Statement

I want to record architectural decisions in a human- and machine-readable format that is consistent, comprehensible, and complete, yet text-based and minimal.

## Decision Drivers

* **Discoverability** - future readers (i.e. me) must find a decision and understand why it was made without any archaeology.
* **Machine-readability** - the format should be parseable (frontmatter, structured sections) to support search, filtering, and automation.
* **Minimalism** - the overhead of recording a decision must not exceed the overhead of not recording it.
* **Solo context** - it must be usable and maintainable by one person.

## Considered Options

* [MADR 4.0.0](https://adr.github.io/madr/) template - detailed, versioned, community-maintained list of decisions at <https://adr.github.io/madr/decisions/>
* Michael Nygard's, [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions) - the original ADR format
* Other ADR examples at <https://github.com/architecture-decision-record/architecture-decision-record>

## Decision Outcome

Chosen option: **MADR 4.0.0**, because it is simple, concise, complete, and I have prior experience with it.

### Consequences

* Good: consistent structure for decisions which encourages better documentation.
* Good: MADR's decision catalogue and templates offer ready-made scaffolding with YAML frontmatter.
* Neutral: the raw MADR-4.0 templates are team-oriented (RACI, multi-author) and required adaptation for solo use.

### Confirmation

* The adapted template exists in the vault at `TEMPLATES/MADR Template.md`.
* New decisions are created from that template and tagged `#adr`.
* The Bases dashboard `TEMPLATES/BASES/Decisions.base` lists all decisions by status and recency.

## Pros and Cons of the Options

### MADR 4.0.0

* Good: active community, versioned, large catalogue of example / reusable decisions.
* Good: Markdown is well-supported.
* Neutral: raw template assumes team context and requires solo adaptation.

### Nygard's original ADR

* Good: minimal, well-known, simple.
* Bad: no versioning or frontmatter.

### Other ADR examples

* Good: variety of perspectives.
* Bad: fragmented across multiple sources of truth.

## More Information

The adapted template is the canonical source and is paired with the Design Template for the ADR → Design workflow:

> **Decisions** (ADRs) record the *choices*.
> **Designs** (Design Docs) apply those choices.

If a design requires that a new decision be made, an ADR is created, and then referenced from the design doc.

