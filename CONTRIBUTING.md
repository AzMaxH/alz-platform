# Contributing

Thanks for taking the time to contribute.

## Scope

This repository provides an opinionated Azure Landing Zones (ALZ) platform skeleton using Bicep:
- Platform (hub connectivity + governance)
- Landing zones archetypes
- Deployment Stacks templates
- CI validation (Bicep build/lint + PSRule)

## Prerequisites (local)

- Azure CLI (`az`)
- Bicep CLI (either via `az bicep install` or standalone)
- PowerShell 7+ (recommended) for PSRule/Pester

## Conventions

- Bicep files: use lowerCamelCase for params/vars, and prefer typed params.
- Parameter files: use `*.bicepparam` and the `using` directive.
- Keep modules small and reusable under `platform/` and `landingzones/`.

## Validation

Typical checks:
- Bicep compilation: `bicep build stacks/*.bicep`
- PSRule (optional locally): see `.psrule/README.md`

## Pull requests

- One logical change per PR.
- Update docs if a deployment surface or parameter changes.
- Prefer adding/adjusting parameter files in `params/` for new environments.
