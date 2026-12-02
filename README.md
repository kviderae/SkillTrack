SkillTrack
A planned educational portfolio app for nursing students to track clinical skill check-offs and organize drug cards.

## Project status
This repository currently contains project planning and design documentation, and a skeleton app with only navigation and a very basic framework provided. It does not yet contain a deployed API, or a provisioned DynamoDB data model. Do not expect npm install, an Expo start command, or an application build to work until the team adds and documents the actual scaffold.

## Start here
Requirements — functional scope, privacy boundaries, quality requirements, and open decisions.
System design — agreed logical model and current architecture status.
Contributing guide — branching, pull requests, reviews, and Definition of Done.
Agent guidance — project constraints and current tooling status.
RFCs — proposals for architecture decisions that have not necessarily been accepted.
frontend\SkillTrack: Reac Native Expo App. Contains a navigation skeleton as the foundation of our app. Startup guide found in docs\app_setup.md

Current automated checks:
GitHub Actions runs documentation baseline tests on pull requests and pushes to main:

python -m unittest discover -s tests -v
The tests verify required project documentation and important scope/privacy statements. They do not verify mobile application behavior. As application code and tooling are added, extend CI with the project's actual tests, linting, and build commands.

## Scope and data boundaries

SkillTrack is being developed as an educational portfolio application for nursing students to track clinical skill check-offs and organize drug cards.

The project does not currently connect to OHSU systems. The team is discussing potential integration with OHSU infrastructure for database and data storage purposes, pending input and approval from OHSU IT.

Only fictional data should be used in development, documentation, and testing. Credentials, real student data, real patient data, and confidential partner information must not be committed to the repository.

Depending on OHSU's feedback and the project's progress, SkillTrack may be transferred to OHSU for continued development or use after the academic year. Alternatively, the project may be continued by a future capstone team.
