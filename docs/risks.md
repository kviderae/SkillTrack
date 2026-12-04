# Risks

**Objective:** By the week 10 production target agreed with Kirsten, the database and API for the agreed new model are set up and serving requests, the frontend is a skeleton or clear design plan, and student data is protected.

Each risk needs:

* **Rank:** likelihood/impact (H/M/L) and why.
* **ID:** R-1, R-2, so a pull request, an issue, or a design document can point at it.
* **Statement:** the condition that’s true now and the consequence if the risk lands.
* **Category:** business, technical, or team (see below).
* **Likelihood and impact:** each high, medium, or low, with a short reason.
* **Owner:** the person who watches the risk and runs the response.
* **Response:** what you’re doing about it.
* **Trigger:** the observable sign that the risk is turning into an issue.
* **Asked:** for a risk that waits on someone outside the team, who you asked and when; until you’ve asked, a start-by date instead.

## Open risks

### R-1 - business - H/H

(OHSU IT has not reviewed this repository; SSO and the move onto their servers wait on that review)

OHSU IT has been delaying meeting our project partner, and we were not given permission to contact them directly. The hosting target is their servers, but only after this repository passes their security review. Until they answer, SSO and the security rules stay open.

* **Owner:** Marina & Kyohei
* **Response:** Marina will follow up with the partner about scheduling a meeting. Our preferred team member to attend the OHSU IT meeting is Kyohei, as he will be managing our database. Development continues on the shared local Docker setup.
* **Asked:** Not asked as of 2026-12-02. The team was not given permission to contact OHSU IT directly, so there is no request date.
* **Start by:** Sprint 2 end (Nov 8). That date passed with no ask.
* **Trigger:** No reply or named reviewer two weeks after asking.

### R-2 - team - M/H

(the personal AWS account is not the host; no deploy to OHSU has been tried)

The earlier idea of hosting on Kyohei's personal AWS account is not the plan. The app stays on the shared local Docker setup until OHSU's security review passes, and then it moves to OHSU's servers. No one has deployed there, and the steps for that move are not written.

* **Owner:** Kyohei
* **Response:** Keep developing against the local Docker database. Do not deploy to the personal AWS account. Write the OHSU deploy steps after the security review says the repository can be hosted.
* **Exercise:** As of 2026-12-02, changes are tried on local Docker Postgres (port 1234) with `db/seed.sql`, and the API on `127.0.0.1:8000`, before any OHSU deploy.
* **Rollback:** As of 2026-12-02, a bad change is undone by reverting its pull request. Do not run `sam delete`. `docker compose down -v` wipes the local volume and is not the rollback.
* **Trigger:** A deploy is attempted before the security review passes.

### R-3 - technical - M/M

(no scaffold or real tests yet)

There's no app scaffold, linting, or test framework; CI only checks that docs exist. If these arrive late, features are built without checks, and the skeleton frontend may not be ready.

* **Owner:** Ernest
* **Response:** Merge the scaffold and a CI job that can fail (lint, tests, template validation) before feature work. Turn the audit's known bugs into the first tests.
* **Trigger:** No scaffold merged by end of Sprint 2.
