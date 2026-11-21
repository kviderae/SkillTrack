# AGENTS.md

## Project

SkillTrack is a custom educational portfolio app for nursing students.

Framework: React Native with Expo.
Language: JavaScript with JSX.

The agreed design, including the data model, is `docs/design.md`.
How to run the project is `README.md`.
How the team reviews and merges work is `CONTRIBUTION.md`.

Do not copy those documents into this file. Read them.

## Commands

The documentation check is:

```bash
python -m unittest discover -s tests -v
```

It checks that required project documentation exists. It does not run the app. The same command is in `README.md` and `.github/workflows/blank.yml`.

No install, run, or lint command for the app exists yet. Do not invent one.

Add those commands here once the corresponding project tooling exists.

## Work

Sprint workload is planned in Asana.

Task tracking, acceptance criteria, assignees, and completion live in
GitHub Issues.

Done means satisfying the Definition of Done in CONTRIBUTION.md.

Changes intended for main must go through the team's pull request and review
process described in CONTRIBUTION.md.

## Not Yet Finalized

Isaac Hutchison is the AI Coordinator. He owns this file and every AI decision in it, including what may be put into an AI tool.

The unfinished items below are not AI decisions. Each one names its own owner.

The following information cannot yet be finalized:

- Install and local run commands.
  Owner: Kyohei and Isaac.
  Add when the Expo application scaffold is finalized.

- Project folder structure and code organization conventions.
  Owner: Kyohei and Isaac.
  Add once the initial application structure is established.

- Linting and formatting tools, configuration files, and commands.
  Owner: Marina.
  Add during the sprint in which linting and formatting are configured.

- Application test framework and test commands.
  Owner: Ernest.
  A documentation check already runs: `python -m unittest discover -s tests -v`.
  Add the application tests during the sprint in which that framework is established.

- CI checks beyond the documentation baseline, and required status checks.
  Owner: Ernest, as Quality Owner.
  GitHub Actions already runs the documentation check on pull requests and pushes to `main` (`.github/workflows/blank.yml`).
  Add lint, build, and application-test jobs during the sprint in which they are configured.

- Project-specific dependency and library conventions.
  Owner: Kyohei and Isaac.
  Add as dependencies and libraries are approved by the team.

Do not invent any of the above before the corresponding project configuration
exists.

## Boundaries

Always:
- Change only what the current task asks for.
- Follow the acceptance criteria in the associated GitHub Issue.
- Follow CONTRIBUTION.md and the team's Definition of Done.

Ask first before:
- adding a dependency,
- choosing a new library,
- changing the application scaffold,
- making a project-wide architectural change.

Never:
- commit directly to main,
- commit credentials, secrets, personal data, or partner data.

AI tools may be used on this project. Do not put student personal information
into an AI tool. That includes names, email addresses, and any other record
that identifies a student. Questions about this boundary go to Isaac Hutchison,
the AI Coordinator.

AI-generated work must still be understood, reviewed, tested, and approved by
the team before it becomes part of the project.
