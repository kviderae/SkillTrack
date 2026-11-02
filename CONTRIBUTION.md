# Contributing Guide

Listed in README.md.

## Code of Conduct

Provide constructive feedback when reviewing other people's code. Be specific as to what changes you would like to be seen made. 
Be responsive if other people have questions about your code, a rule of thumb is to reply within 24 hours.
Follow merging guidelines, do not merge code unless the appropriate review has been made on it.

## Getting Started

Listed in README.md.

## Branching & Workflow

Using GitHub standard practices and naming conventions.

## Issues & Planning

Explain how to file issues, required templates/labels, estimation, and triage/assignment practices.

Issues must be filed with GitHub issues, as well as being documented and delegated within the Asana board.

## Commit Messages

Never commit to main. Commit to branch and start a pull request to be approved. Conventional commits: describe functionality added or issues fixed when committing.

## Code Style, Linting & Formatting

Basic JavaScript/JSX formatting, camelCase variables, and expo-router based compatible file structure.
(Add requirements for database/backend related functionality when language and style are determined)

## Testing

Currently, testing is done manually, as an automated testing framework has not yet been implemented.

Before submitting a pull request, contributors should run the application locally when possible and verify that their changes meet the functional and usability requirements outlined in the associated task or GitHub Issue.

Contributors should also check that their changes do not break existing functionality.

The team plans to implement automated testing in the future. Once a testing framework is established, this section will be updated with the required tests and instructions for running them.

## Definition of Done

A task or change is considered Done when all of the following applicable requirements are satisfied:

1. The task has clearly defined acceptance criteria.
2. All acceptance criteria have been completed and verified.
3. The implementation meets the requirements of the associated GitHub Issue or sprint.
4. The contributor has manually tested their changes to verify that they work as intended.
5. At least one other team member has reviewed the pull request and independently tested the changes on their own machine when the required environment is available.
6. All currently implemented tests, builds, linting, and CI checks pass, when applicable.
7. Any required documentation has been updated.
8. The change does not introduce known issues that prevent the project from being demonstrated or released.
9. Any required QO, PM, or other role-specific approval has been obtained when applicable.

A pull request is ready to merge once the required review and testing have been completed and all applicable checks have passed.

If a reviewer cannot test the changes locally due to environment limitations, this should be documented in the pull request before merging.

## Contribution Norm

The team will use an Asana project board for sprint workload planning and assignment because it provides the team with a simple, shared overview of who is responsible for what and helps balance workload across teammates.
GitHub Issues and the project board will be used for the actual tracking of individual tasks, acceptance criteria, progress, and completion. The Asana is therefore a planning and workload-allocation tool rather than a replacement for GitHub's issue-tracking system.
Every teammate is expected to complete at least one meaningful piece of work per sprint, with additional work assigned based on each person's specialty, availability, and the needs of the sprint.
Software work and technical project documentation will live in the GitHub repository. Class documentation that needs to be uploaded to canvas will live in Google Drive.

## Pull Requests & Reviews

Pull Requests must fulfill the definition of done, and contribution norm. 

## CI/CD

The project does not currently have an automated CI/CD pipeline configured. The team plans to implement one as development progresses to help ensure code quality and consistency.

Once implemented, the CI pipeline will automatically check pull requests before changes are merged into `main`. Planned checks include building the application, running automated tests, and checking code formatting and linting.

Contributors will be expected to resolve any failed required checks before their pull requests can be merged.

Until CI/CD is implemented, contributors and reviewers are responsible for manually verifying that changes work as intended and meet the requirements outlined in the Definition of Done.

The team is currently waiting on input from OHSU IT regarding database and data storage practices, which may affect future CI/CD configuration and deployment procedures.

This section will be updated once the pipeline is established to include workflow files, required checks, instructions for viewing logs and rerunning failed jobs, and any release or deployment procedures.

## Security & Secrets

State how to report vulnerabilities, prohibited patterns (hard-coded secrets), dependency update policy, and scanning tools.

Waiting on OHSU IT input.

## Documentation Expectations

Specify what must be updated (README, docs/, API refs, CHANGELOG) and docstring/comment standards.

If any major changes to setup/runtime, update README accordingly. Documentation for other functionality updated during development before pull requests are approved.

## Release Process

Release Notes and versioning are separated into the Front-end and the Back-end, these will have separate versions. Each has a file called ReleaseNotes.md. Each time a merge is made into the main branch counts as a release and requires a new version entry in the ReleaseNotes file, but only for the affected component (ie. a backend feature update only requires an entry on the backend release notes.). Each merge into main should increment the front or backend version, i.e. the version after 1.2.3 should be 1.2.4, the one after that, 1.3.4, depending on whether the front end or backend was updated. The middle version number indicates the front end version and the last version number indicates the backend version. If there is a MAJOR release, to be determined by the team, then the initial digit can be incremented. Each merge should also detail what features are being added, in this box.
**Subject to change with first few releases. 

## Support & Contact

Listed in README.md

