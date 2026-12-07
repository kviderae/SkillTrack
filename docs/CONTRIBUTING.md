# Contributing Guide

How the SkillTrack team changes this repository. The quickstart is in README.md. Instructions for AI coding tools are in AGENTS.md.

## Code of Conduct

Provide constructive feedback when reviewing other people's code. Be specific as to what changes you would like to be seen made. 
Be responsive if other people have questions about your code, a rule of thumb is to reply within 24 hours.
Follow merging guidelines, do not merge code unless the appropriate review has been made on it.

## Getting Started

Follow Setup in README.md: start Docker, run docker compose up -d, create the virtual environment, and copy .env.example to .env. The frontend startup guide is app_setup.md.

Then run the tests from the repository root:
.venv/bin/python -m unittest discover -s tests -v

## Branching & Workflow

1. Branch from an up-to-date main: git switch main && git pull && git switch -c <branch>.
2. Name the branch in short, lowercase, hyphenated words with a prefix: feature/, fix/, docs/, or ci/.
3. Keep one topic per branch and per pull request.
4. Never commit to main. Nothing reaches main except through a reviewed pull request. Nobody force-pushes main.
5. Commit under your own GitHub account, with your real name and email, so each person's work can be traced.
6. Merge with "Squash and merge" so each pull request becomes one commit.

## Issues & Planning

- Each task is a GitHub Issue. It states what to change, the acceptance criteria, and the risk ID from docs/risks.md if one applies.
- Each issue has a matching card on the Asana sprint board. Asana plans workload and assignment. GitHub tracks the work itself.
- Tasks are assigned at sprint planning. If you are blocked, say so in the issue and in the team chat.

## Commit Messages

Never commit to main. Commit to branch and start a pull request to be approved. Conventional commits: describe functionality added or issues fixed when committing.

## Code Style, Linting & Formatting

- Frontend: TypeScript and TSX in frontend/SkillTrack, with expo-router file structure and camelCase variables.
- Python: function names are camelCase. 
- SQL: column and table names stay snake_case.
- JSON: keys use the camelCase names in the ER diagram and design.md.
- Every code file starts with a docstring or header comment that says what the file does. Every function has a one-line docstring.
- No linter or formatter is configured yet. Adding them is tracked in R-3.

## Adding an API path

The API is one process, `api/server.py`, on `127.0.0.1:8000`. A new path joins that process.

1. Add `api/<name>.py` with the function for that path.
2. Import the function in `api/server.py`.
3. Add the path and its HTTP method to `routes`.
4. Call the function from `dispatch` after the path and method match. A new `routes` entry alone still runs login.
5. In the same pull request, write the path, method, request, response, and error codes in the Interfaces section of `docs/design.md`.

Do not start a second server or a second port.

## Testing

- Command: python -m unittest discover -s tests -v. It needs the Docker database running and .env in place. CI runs the same command.
- Unit tests: tests/test_login.py checks input validation and password matching without a database.
- Integration tests: tests/test_login_api.py starts the real API handler and tests POST /login against PostgreSQL loaded with db/seed.sql.
- Every new endpoint ships with tests in the same pull request: success, bad input (400), unauthorized (401 or 403), and wrong method or path (405 or 404).
- Test names are camelCase and start with test.
- Prove a new test can fail. Break the code locally once, watch the test fail, then restore it.
- Synthetic data only in tests and fixtures (DR-03).
- Not automated yet: the frontend has no tests or lint in CI (R-3). Run the Expo app by hand with app_setup.md and say what you tried in the pull request.
- Reviewers run the tests locally when a change affects behavior.

## Exercising and Rolling Back Changes
- Exercise before merge: run the change on the local Docker PostgreSQL database loaded with db/seed.sql. CI runs the same checks on every pull request. No staging or hosted environment exists yet (R-1, R-4).
- Rollback: revert the pull request on GitHub (the Revert button on the merged PR opens a new PR). Review and merge the revert like any other change.
- Reverting code does not undo database changes. After reverting a schema change, reset your local database with docker compose down -v and then docker compose up -d. That command wipes local data, so it is a reset, not a rollback.
- Schema changes: db/schema.sql loads only into a new volume, and there are no migrations yet. A pull request that changes the schema says so in its description, updates the ER diagram and design.md, and tells teammates to reset their volume.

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

A pull request is ready to merge once the required review and testing have been completed and all applicable checks have passed.

If independent testing cannot be completed due to environment limitations, this should be documented in the pull request.

## Contribution Norm

The team will use an Asana project board for sprint workload planning and assignment because it provides the team with a simple, shared overview of who is responsible for what and helps balance workload across teammates.
GitHub Issues and the project board will be used for the actual tracking of individual tasks, acceptance criteria, progress, and completion. The Asana is therefore a planning and workload-allocation tool rather than a replacement for GitHub's issue-tracking system.
Every teammate is expected to complete at least one meaningful piece of work per sprint, with additional work assigned based on each person's specialty, availability, and the needs of the sprint.
Software work and technical project documentation will live in the GitHub repository. Class documentation that needs to be uploaded to canvas will live in Google Drive.

## Pull Requests & Reviews

Pull Requests must fulfill the definition of done, and contribution norm. 

## CI/CD

- Workflow: .github/workflows/ci.yml runs on every pull request and on every push to main.
- Job tests: starts PostgreSQL 17, loads db/schema.sql and db/seed.sql, installs api/requirements.txt, and runs python -m unittest discover -s tests -v.
- Not covered yet: linting, a frontend type check, and any endpoint other than login (R-3).
- View logs: open the pull request, then Checks, then the failing step. The Actions tab shows the same runs.
- Re-run: Actions tab, open the run, then "Re-run failed jobs". If a failure looks unrelated to your change, re-run once and tell the Quality Owner.
- Deployment: nothing deploys automatically, and there is no deployment pipeline. Hosting is undecided (R-1, R-4).

## Security & Secrets

- No secrets in the repository (DR-04): no passwords, keys, tokens, real student data, or partner-private information.
- .env is gitignored. .env.example holds local-development placeholders only.
- Seed data is local only. db/seed.sql begins with TRUNCATE and its users share one documented password. Never load it into a shared or hosted database.
- Synthetic data only in development, tests, screenshots, and demos (DR-03).
- If a secret is committed, treat it as leaked. Revoke or rotate it right away, tell the team, and say so in the commit that removes it. Do not rewrite the history of main.
- Reporting a vulnerability: tell the Quality Owner (Ernest) directly, not in a public issue or pull request comment.
- Standards: we follow OWASP ASVS Level 1, NIST SP 800-63B for passwords, and the OWASP Top 10, with the checklist in the Security baseline section of design.md (R-5).
- Dependencies: pin versions in api/requirements.txt and keep the frontend lockfile committed. Adding a dependency needs team agreement.
- Scanning: run gitleaks on the full history before handoff and after any suspected leak.

## Documentation Expectations

Specify what must be updated (README, docs/, API refs, CHANGELOG) and docstring/comment standards.

If any major changes to setup/runtime, update README accordingly. Documentation for other functionality updated during development before pull requests are approved.

## Release Process

Nothing is released or deployed yet, so merges to main are not releases. Until a hosted target exists (R-1, R-4), the squashed commit messages and pull request descriptions are the change log. When the first release is cut, tag it v0.1.0 and record the date and what changed in the tag message.

## Support & Contact

- For CI, tests, security reports ask Ernest (Quality Owner)
- For Database and hosting ask Kyohei
- For Login and the OHSU or partner follow-up ask Marina
- For AI tool rules ask Isaac (AI Coordinator)
- For Problems between teammates ask the TA
