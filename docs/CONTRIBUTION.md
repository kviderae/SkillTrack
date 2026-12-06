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

Never commit directly to `main`. All changes must be committed to a separate branch and submitted through a pull request for review and approval.

Commit messages must clearly describe what changed and why the change was necessary. Contributors should follow the Conventional Commits format:

`<type>: <description of the change>`

Common commit types include:

- `feat`: Adds new functionality.
- `fix`: Resolves a bug or incorrect behavior.
- `docs`: Updates project documentation.
- `test`: Adds or modifies automated tests.
- `refactor`: Restructures existing code without changing functionality.
- `ci`: Updates continuous integration workflows.
- `chore`: Performs general repository maintenance.
- `style`: Updates code formatting without changing functionality.

Commit messages should:

- Use concise and descriptive language.
- Identify the specific feature, component, or document being changed.
- Explain why the change was made, either in the subject or the commit message body.
- Avoid vague descriptions such as "update," "fix," "final," or "add files."

Examples:

- `feat: add navigation bar to enable movement between main screens`
- `test: add login tests to verify authentication behavior`
- `docs: clarify local setup instructions to improve reproducibility`
- `docs: add acceptance criteria to reduce implementation ambiguity`
- `fix: enforce unique drug-case associations to prevent duplicate records`

For complex changes, include a commit message body explaining the motivation, relevant decisions, and important limitations.

Reviewers must verify that commit messages adequately describe the changes and their purpose before approving a pull request. When squash merging, the resulting commit message must summarize what changed and why.

## Code Style, Linting & Formatting

Basic JavaScript/JSX formatting, camelCase variables, and expo-router based compatible file structure.

Python functions we write use camelCase. SQL column names stay snake_case. JSON keys use the camelCase names in the ER diagram and `docs/design.md`.

## Adding an API path

The API is one process, `api/server.py`, on `127.0.0.1:8000`. A new path joins that process.

1. Add `api/<name>.py` with the function for that path.
2. Import the function in `api/server.py`.
3. Add the path and its HTTP method to `routes`.
4. Call the function from `dispatch` after the path and method match. A new `routes` entry alone still runs login.
5. In the same pull request, write the path, method, request, response, and error codes in the Interfaces section of `docs/design.md`.

Do not start a second server or a second port.

## Testing

The project currently uses automated documentation tests through GitHub Actions. These tests verify required project documentation and important scope and privacy requirements.

Documentation tests can be run using:

```bash
python -m unittest discover -s tests -v
```

Application functionality is currently tested manually when a working local environment is available. Before submitting a pull request, contributors should verify that their changes meet the functional and usability requirements outlined in the associated GitHub Issue.

Reviewers should also independently test changes when possible to ensure they work across different environments.

The team plans to introduce automated application testing as development progresses. This section will be updated with additional testing requirements and commands once a framework is established.

## Definition of Done

A task or change is considered Done when all of the following applicable requirements are satisfied:

1. The task has clearly defined acceptance criteria.
2. All acceptance criteria have been completed and verified.
3. The implementation meets the requirements of the associated GitHub Issue or sprint.
4. The contributor has manually tested application changes when a working environment is available.
5. At least one other team member has reviewed and approved the pull request and independently tested functionality when possible.
6. All currently required automated checks, including documentation tests, pass.
7. Any required documentation has been updated.
8. The change does not introduce known issues that prevent the project from being demonstrated or released.
9. Any required QO, PM, or other role-specific approval has been obtained when applicable.
10. Commit messages clearly describe what changed and why, following the project's Commit Message Guidelines.

A pull request is ready to merge once the required review and testing have been completed and all applicable checks have passed.

If independent testing cannot be completed due to environment limitations, this should be documented in the pull request.

## Contribution Norm

The team will use an Asana project board for sprint workload planning and assignment because it provides the team with a simple, shared overview of who is responsible for what and helps balance workload across teammates.
GitHub Issues and the project board will be used for the actual tracking of individual tasks, acceptance criteria, progress, and completion. The Asana is therefore a planning and workload-allocation tool rather than a replacement for GitHub's issue-tracking system.
Every teammate is expected to complete at least one meaningful piece of work per sprint, with additional work assigned based on each person's specialty, availability, and the needs of the sprint.
Software work and technical project documentation will live in the GitHub repository. Class documentation that needs to be uploaded to canvas will live in Google Drive.

## Pull Requests & Reviews

Pull requests must fulfill the Definition of Done and Contribution Norm.

Reviewers must verify that the changes meet their acceptance criteria, required automated checks pass, relevant documentation is updated, and commit messages clearly explain what changed and why.

Pull requests containing unnecessary intermediate commits, temporary changes, or repeated corrections should be squash merged to maintain a clear and readable repository history. The final squash commit message must follow the Commit Message Guidelines.

At least one teammate other than the author must review and approve the pull request before it is merged into `main`.

## CI/CD

The project currently uses GitHub Actions to run automated documentation tests on pull requests and pushes to `main`.

These tests verify required project documentation and important scope and privacy requirements. They can also be run locally using:

```bash
python -m unittest discover -s tests -v
```

The team plans to expand the CI pipeline as application development progresses. Future checks will include automated application testing, linting, and build verification.

Contributors must resolve failed required checks before merging pull requests into `main`. Until application-level checks are implemented, contributors and reviewers are responsible for manually verifying functionality when possible.

The team is currently waiting on input from OHSU IT regarding database and data storage practices, which may affect future CI/CD configuration and deployment procedures.

This section will be updated as new workflows are introduced, including instructions for viewing logs, rerunning failed jobs, and completing release or deployment procedures.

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

