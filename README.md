SkillTrack
A planned educational portfolio app for nursing students to track clinical skill check-offs and organize drug cards.

## Project status
This repository has a local PostgreSQL database, a Python login API, and an Expo navigation skeleton. The API is not deployed, and hosting is undecided (see docs/design.md and docs/risks.md). The team will likely hand the app off at the end of the year.

## Setup

You need Docker Desktop (running) and Python 3.12 or newer. CI uses Python 3.12.

From a clean clone, in the repository root:

### Mac or Linux
```
docker compose up -d
python3 -m venv .venv
.venv/bin/pip install -r api/requirements.txt
cp .env.example .env
.venv/bin/python api/server.py
```

### Windows
```
docker compose up -d
py -m venv .venv
.venv\Scripts\pip install -r api\requirements.txt
copy .env.example .env
.venv\Scripts\python api\server.py
```
PostgreSQL listens on port 1234. The API listens on `127.0.0.1:8000` and reads the database address from `.env`. `.env` is not committed. `docker compose up` loads `db/schema.sql` and `db/seed.sql` only when the `skilltrack_pg` volume is new. An existing volume keeps its old rows.

## Login

In another terminal:
```
curl -sS -X POST http://127.0.0.1:8000/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"kyohei.student@example.com","password":"skilltrack-seed"}'
```

Success is HTTP 200:

```json
{"userID": "00000000-0000-4000-8000-000000000003", "role": "Student"}
```

A wrong password is HTTP 401:

```json
{"error": "invalid email or password"}
```

The seed password `skilltrack-seed` is for the example.com users only. Any other path is HTTP 404. `GET /login` is HTTP 405.

## Run the tests
 
From the repository root, with the database running and `.env` in place:
 
```
.venv/bin/python -m unittest discover -s tests -v
```
 
On Windows, use `.venv\Scripts\python`. All tests should pass.
 
If a test fails with `missing environment variable SKILLTRACK_DB_HOST`, `.env` is missing from the repository root. Run the copy step from Setup.

## Automated checks
 
GitHub Actions runs `python -m unittest discover -s tests -v` on every pull request and on pushes to `main`. It starts PostgreSQL, loads `db/schema.sql` and `db/seed.sql`, and tests login against the database. It does not yet lint the code or test the mobile app. Details are in [docs/CONTRIBUTING.md].

## Start here
Requirements — functional scope, privacy boundaries, quality requirements, and open decisions.
System design — agreed logical model and current architecture status.
Contributing guide — branching, pull requests, reviews, and Definition of Done.
Agent guidance — project constraints and current tooling status.
RFCs — proposals for architecture decisions that have not necessarily been accepted.
`frontend/SkillTrack` is the React Native Expo app. It contains a navigation skeleton. Its startup guide is `docs/app_setup.md`.

Current automated checks:
GitHub Actions runs documentation baseline tests on pull requests and pushes to main:

GitHub Actions runs `python -m unittest discover -s tests -v` on every pull request and on pushes to main. It starts PostgreSQL, loads db/schema.sql and db/seed.sql, and tests login against the database. It does not yet lint or test the mobile app. To run the same tests locally, start the database and create `.env` as in Setup, then run that command.

## Scope and data boundaries

SkillTrack is being developed as an educational portfolio application for nursing students to track clinical skill check-offs and organize drug cards.

The project does not currently connect to OHSU systems. The team is discussing potential integration with OHSU infrastructure for database and data storage purposes, pending input and approval from OHSU IT.

Only fictional data should be used in development, documentation, and testing. Credentials, real student data, real patient data, and confidential partner information must not be committed to the repository.

Depending on OHSU's feedback and the project's progress, SkillTrack may be transferred to OHSU for continued development or use after the academic year. Alternatively, the project may be continued by a future capstone team.
