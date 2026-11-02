# Risks

**Objective:** By the week 10 production target agreed with Kristen, the database and API for the agreed new model are set up and serving requests, the frontend is a skeleton or clear design plan, and student data is protected.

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

(OHSU IT hasn't been cooperative with scheduling a meeting with our project partner; sign-in, storage, and hosting all wait on them)

OHSU IT has been delaying meeting our project partner, and we were not given permission to contact directly. Until they answer, the identity provider, data storage practices, security rules, and hosting stay undecided.

* **Owner:** Marina & Kyohei
* **Response:** Marina will follow up with a partner about scheduling a meeting. Our preferred team member to attend the OHSU IT meeting is Kyohei, as he will be managing our database.
* **Start by:** Sprint 2 end (Nov 8).
* **Trigger:** No reply or named reviewer two weeks after asking.

### R-2 - team - M/H

(one person holds the AWS account; no deploy has been tried)

As a temporary solution to R-1, we have pivoted to a personal AWS account for hosting. The AWS account is owned by Kyohei personally and is not OHSU's. If Kyohei is unavailable, no one else can deploy or roll back, and the rollback (redeploy the previous template) has never been tried because no stack exists. All teammates have access to Kyohei’s account, but this set up is not ideal longterm.

* **Owner:** Kyohei
* **Response:** Keep all infrastructure in the template, write the deploy steps down, and pair on the first deploy and a test rollback.
* **Trigger:** A deploy is needed while Kyohei is unavailable.

### R-3 - technical - M/M

(no scaffold or real tests yet)

There's no app scaffold, linting, or test framework; CI only checks that docs exist. If these arrive late, features are built without checks, and the skeleton frontend may not be ready.

* **Owner:** Ernest
* **Response:** Merge the scaffold and a CI job that can fail (lint, tests, template validation) before feature work. Turn the audit's known bugs into the first tests.
* **Trigger:** No scaffold merged by end of Sprint 2.
