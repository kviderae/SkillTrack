# SkillTrack

A planned educational portfolio app for nursing students to track clinical skill check-offs and organize drug cards.

## Project status

This repository currently contains project planning and design documentation. It does not yet contain a runnable Expo app, a deployed API, or a provisioned DynamoDB data model. Do not expect `npm install`, an Expo start command, or an application build to work until the team adds and documents the actual scaffold.

## Start here

- [Requirements](docs/requirements.md) — functional scope, privacy boundaries, quality requirements, and open decisions.
- [System design](docs/design.md) — agreed logical model and current architecture status.
- [Contributing guide](CONTRIBUTION.md) — branching, pull requests, reviews, and Definition of Done.
- [Agent guidance](AGENTS.md) — project constraints and current tooling status.
- [RFCs](docs/rfcs/) — proposals for architecture decisions that have not necessarily been accepted.

## Current automated checks

GitHub Actions runs documentation baseline tests on pull requests and pushes to `main`:

```bash
python -m unittest discover -s tests -v
```

The tests verify required project documentation and important scope/privacy statements. They do not verify mobile application behavior. As application code and tooling are added, extend CI with the project's actual tests, linting, and build commands.

## Scope and data boundaries

SkillTrack does not connect to OHSU systems. Use fictional data in examples and tests. Do not commit credentials, real student data, real patient data, or confidential partner information.
