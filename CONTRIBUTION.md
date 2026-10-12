# Contributing Guide

This document describes how Team 47 contributes to SkillTrack.

## Code of Conduct

Team members are expected to communicate respectfully, provide constructive
feedback, and focus criticism on the work or process rather than the person.

Project concerns should first be discussed within the team. Issues that cannot
be resolved through the team process may be escalated to the capstone
instruction team.

## Getting Started

SkillTrack will use React Native with Expo and JavaScript with JSX.

The project scaffold and final local setup commands are not yet complete.
Exact installation, run, and environment setup instructions will be added
once the application scaffold is finalized.

Owner: Isaac will update this section when the application scaffold and
local setup process are established.

Do not commit credentials, API keys, personal data, partner data, or other
confidential information to the repository.

## Branching & Workflow

Development work will be completed on branches rather than directly on main.

Branches should correspond to a GitHub Issue whenever practical and use a
short descriptive name related to the task.

Changes intended for main must be submitted through a pull request and
reviewed before merging.

Owner: Ernest will update this section if the team adopts a more specific
branching or merge strategy.

## Issues & Planning

Sprint workload will be planned in Asana.

Individual technical tasks, acceptance criteria, assignees, progress, and
completion will be tracked in GitHub Issues.

Each issue should have a named owner and acceptance criteria that make it
clear when the task is complete.

## Commit Messages

Commit messages should briefly and clearly describe the change being made.

When practical, commits should reference the related GitHub Issue.

Owner: Ernest will update this section if the team adopts a formal commit
message convention.

## Code Style, Linting & Formatting

The team has not yet finalized the formatter and linter.

Once these tools are selected, this section will list:
- the formatter and linter,
- their configuration files,
- the exact commands for checking and fixing code locally.

Owner: Marina will update this section during the sprint in which the
formatter and linter are configured.

## Testing

The automated testing framework has not yet been finalized.

Until automated testing is available, contributors are responsible for
manually verifying that their work satisfies the acceptance criteria for
the associated GitHub Issue.

Once automated testing is configured, this section will list:
- required test types,
- exact test commands,
- when new or updated tests are required.

Owner: Ernest will update this section during the sprint in which the first
automated test framework and tests are added.

## Definition of Done

A task or change is considered Done when all of the following applicable
requirements are satisfied:

1. The task has clearly defined acceptance criteria.
2. All acceptance criteria have been completed and verified.
3. The implementation meets the requirements of the associated GitHub Issue
   and sprint.
4. All currently required builds, tests, linting checks, and CI checks pass.
5. The change has been reviewed and approved by at least one teammate other
   than the author through a pull request.
6. Required documentation has been updated.
7. The change does not introduce a known issue that prevents the project from
   being built, demonstrated, or released.
8. Any required PM, QO, or other role-specific approval has been obtained.
9. The associated GitHub Issue accurately reflects completion of the work.

A pull request is ready to merge only after the required review is approved
and all currently applicable automated checks pass.

The following automated gates are planned but do not exist yet:
- Linting/formatting gate — Marina will add this when linting is configured.
- Automated test gate — Ernest will add this when automated tests are created.
- CI build/test checks — Ernest will add these when the CI workflow is created.

## Contribution Norm

Every teammate is expected to complete at least one meaningful piece of
accepted work during every sprint.

Asana will be used for sprint workload planning and assignment.

GitHub Issues will be used for individual technical tasks, acceptance criteria,
assignees, progress, and completion.

Accepted code work means the associated acceptance criteria are satisfied and
the required pull request and review process has been completed.

Accepted non-code work means the assigned deliverable satisfies its acceptance
criteria and has been reviewed by the teammate or role responsible for that area.

Tasks should be sized so every teammate has a realistic opportunity to complete
accepted work during the sprint.

Teammates may pair on work, but each person's contribution should be identifiable
in sprint records.

Pull requests should normally receive an initial review within one working day.

Software work and technical project documentation will live in GitHub.
Course documentation intended for Canvas submission will live in Google Drive.

## Pull Requests & Reviews

All code changes intended for main must go through a pull request.

Each pull request should:
- identify the related GitHub Issue when applicable,
- summarize the change,
- satisfy the issue acceptance criteria,
- pass all currently available checks.

At least one teammate other than the author must review and approve the pull
request before it is merged.

Reviewers should check correctness, readability, acceptance criteria,
documentation impact, and available tests or checks.

Pull requests should normally receive an initial review within one working day.

## CI/CD

A complete CI/CD pipeline has not yet been established.

The team intends to add automated linting, build, and test checks as the
application scaffold and tooling mature.

Owner: Ernest, as Quality Owner, will update this section during the sprint
in which CI is introduced and will document the workflow files and required
status checks.

## Security & Secrets

Credentials, API keys, authentication secrets, private partner information,
personal information, and other sensitive data must never be committed to
the repository.

Secrets will use the project's approved environment/configuration method once
that method is established.

Potential security concerns should be reported through the team's private
communication channels rather than posted publicly.

Owner: Ernest will update repository security practices as project security
requirements are established.

## Documentation Expectations

Documentation should be updated whenever a change affects setup instructions,
project behavior, development workflow, or information another contributor
needs to work on the project.

Technical project documentation will live in the repository.

The README, CONTRIBUTING.md, and AGENTS.md should remain consistent with
current project practices.

## Release Process

A formal release process has not yet been established because the application
is still in early development.

Before the first formal release, the team will document:
- versioning,
- build and release steps,
- required release checks,
- rollback procedures.

Owner: Ernest, as Quality Owner, will update this section before the first
formal release.

## Support & Contact

Development questions should be posted in the appropriate Discord channel.

Questions about sprint scope or workload should be directed to the Project Manager.

Questions about CI, release readiness, or the Definition of Done should be
directed to the Quality Owner.

Questions about AI use or confidentiality should be directed to the AI Coordinator.

Team members should respond to direct project questions within 24 hours when
reasonably possible.
