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

Unit test based on usability/functional requirements stated in task description.

## Definition of Done
A task or change is considered Done when all of the following requirements are satisfied:
The task has clearly defined acceptance criteria.
All acceptance criteria have been completed and verified.
The implementation meets the requirements of the associated issue or sprint.
Required tests, builds, linting, or other CI checks pass.
The change has been reviewed and approved by at least one other team member through a pull request.
Any required documentation has been updated.
The change does not introduce known issues that prevent the project from being demonstrated or released.
The required QO, PM, or other role-specific approval has been obtained when applicable.
A pull request with an approved review and all required CI checks passing can be considered ready to merge.

## Contribution Norm

The team will use an Asana project board for sprint workload planning and assignment because it provides the team with a simple, shared overview of who is responsible for what and helps balance workload across teammates.
GitHub Issues and the project board will be used for the actual tracking of individual tasks, acceptance criteria, progress, and completion. The Asana is therefore a planning and workload-allocation tool rather than a replacement for GitHub's issue-tracking system.
Every teammate is expected to complete at least one meaningful piece of work per sprint, with additional work assigned based on each person's specialty, availability, and the needs of the sprint.
Software work and technical project documentation will live in the GitHub repository. Class documentation that needs to be uploaded to canvas will live in Google Drive.

## Pull Requests & Reviews

Pull Requests must fulfill the definition of done, and contribution norm. 

## CI/CD

Link to pipeline definitions, list mandatory jobs, how to view logs/re-run jobs, and what must pass before merge/release.

Waiting on OHSU IT input for database and data storage practices.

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

