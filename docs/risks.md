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

(OHSU IT cannot review, host, or confirm SSO for this project)

On 2026-12-03 Kirsten told the team that her OHSU IT contact does not have bandwidth to work on SkillTrack. The team may not contact OHSU IT directly. Until someone at OHSU takes this on, there is no security review, no SSO, and no OHSU-hosted environment, and the rules for protecting student data come from industry standards instead of OHSU policy.

* **Rank:** 1. Likelihood high: IT has already said it cannot take this on. Impact high: hosting, SSO, and security sign-off all depended on it.
* **Owner:** Marina 
* **Response:** Follow industry security standards as the working rule (R-5). Keep the code free of OHSU-specific settings so any host can run it: database and API addresses come from the environment. Ask Kirsten who else at OHSU could help us implement single sign on by winter term week 1.
* **Asked:** Kirsten, who relays to OHSU IT. On 2026-12-03 she reported IT has no bandwidth.
* **Trigger:** No information on single sign on by inter term week 5.

### R-2 - team - M/H

(deploy, database restore, and rollback steps live with one person)

Kyohei manages the database and the deployment. If he is unavailable, no one else has written steps to deploy, restore the database, or roll back a bad change.

* **Rank:** 5. Likelihood medium: the work is split but this knowledge is not. Impact high: a bad change could not be undone quickly by anyone other than Kyohei.
* **Owner:** Kyohei
* **Response:** Write the deploy, restore, and rollback steps in the repository, and have a second teammate run them once.
* **Exercise:** Changes are tried on the local Docker Postgres database (port 1234) with `db/seed.sql`, and the API on `127.0.0.1:8000`, before they merge.
* **Rollback:** A bad change is undone by reverting its pull request. `docker compose down -v` wipes the local database volume and is not a rollback. Reverting a pull request does not undo changes already applied to a database.
* **Trigger:** A deploy or restore is needed while Kyohei is unavailable.

### R-3 - technical - M/M

(automated CI & tests cover little of the app)

CI runs unit tests for login input checks and password matching. It does not run against the database, test other behavior, lint, or check the frontend. A change that breaks behavior outside those tests can merge with a green check.

* **Rank:** 6. Likelihood medium: checks are narrow. Impact medium: bugs show up in review or by hand, not in CI.
* **Owner:** Ernest
* **Response:** Add a Postgres service to CI with tests for login success, wrong password, and unknown email; add lint and a frontend type check; make the job a required check on `main` all completed before we enter our development focused phase in week 2 of winter term. 
* **Trigger:** A bug reaches `main` that a test would have caught.

### R-4 - business - H/H

(the app will likely be handed off at the end of the year, and no one is named to receive it)

On 2026-12-03 Kirsten said the team will likely hand SkillTrack off at the end of the year. No one at OHSU is named to host or maintain it. If the handoff lands with no recipient, the app runs nowhere and no one can change it.

* **Rank:** 2. Likelihood high: OHSU IT is unavailable (R-1). Impact high: our partner gets nothing that she can handle on her own.
* **Owner:** Isaac
* **Response:** Keep the README quickstart working from a clean clone. Write the handoff document where the partner keeps project documents. Use standard parts (Python, PostgreSQL, Expo) so any host can run them. Ask Kirsten who will receive the project and by when.
* **Asked:** We will figure out a plan for this with Kirsten by week 2 of winter term.
* **Trigger:** No recipient is named by Spring term.

### R-5 - technical - M/H

(security rules are checked by the team, not reviewed by OHSU)

With OHSU IT unable to review, the team picks the security standard and checks itself against it. Student names, emails, and check-off history (DR-02) could be exposed by a gap no one notices before the app is in someone else's hands.

* **Rank:** 3. Likelihood medium: a self-check misses things. Impact high: student data is sensitive.
* **Owner:** Ernest & Kyohei
* **Response:** Use OWASP ASVS Level 1 as the checklist for the API, NIST SP 800-63B for password handling (Argon2id is already chosen), and the OWASP Top 10 for review. Record each checklist item as met or unmet in `docs/design.md`. Check each pull request that touches login or student data against it.
* **Trigger:** An item marked met is found unmet, or a login or data pull request merges without the check.

### R-6 - technical - H/M

(login has known security and robustness gaps)

`POST /login` has no rate limit or lockout, so passwords can be guessed repeatedly. Unknown emails answer faster than wrong passwords. It returns `userID` and `role` but no session or token, so later endpoints cannot identify the caller. It serves plain HTTP from Python's `http.server`, which is not built for public traffic. A bad `Content-Length`, a non-UTF-8 body, or a missing `.env` value drops the connection instead of returning an error, and there is no request size limit.

* **Rank:** 4. Likelihood high: these are present in `main`. Impact medium: harm needs the API reachable beyond a developer's machine.
* **Owner:** Kyohei
* **Response:** Fix in this order: input handling and size limit, rate limit, a caller-identity decision recorded in `docs/design.md`, then HTTPS and a production server before any shared environment.
* **Trigger:** The API becomes reachable from any machine other than a developer's before the first three are fixed.