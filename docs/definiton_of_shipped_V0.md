# Definition of Shipped v0: SkillTrack

**Team 47:** Ernest, Marina, Kyohei, Isaac  |  **Partner:** Kirsten (OHSU nursing)  |  **Status:** draft v0 for partner review. **Not yet agreed by the partner.**

## 1. Target level: what shipped means for SkillTrack

- **Our committed level (custom scale, because OHSU IT cannot review or host the project for the time being):** Kirsten watches SkillTrack run on a course roster she supplies (loaded from CSV), and a person she names at OHSU brings it up from our repository using the README alone, without our help.
- **Why not higher:** real student use needs an OHSU host and a security review, and Kirsten told us on 2026-12-03 that her OHSU IT contact has no bandwidth for this project (R-1 in docs/risks.md). The partner scores us on the scale below.

| Level | Meaning |
|---|---|
| 1 | Runs for the team only |
| 2 | Partner watches it run on a roster she supplies |
| **3 (committed)** | Level 2, and a named OHSU person reproduces the setup from the README alone |
| 4 | Instructors and students use it in a real course on a partner-approved host |

## 2. Commitments to the partner

| # | We commit to | By |
|---|---|---|
| C-1 | A handoff document, kept where the partner keeps project documents | Spring week 5 |
| C-2 | A README quickstart that works from a clean clone at handoff | Spring week 5 |
| C-3 | Following OWASP ASVS Level 1, NIST SP 800-63B (passwords), and the OWASP Top 10, with the checklist kept in docs/design.md (R-5) | Spring week 8 |
| C-4 | Telling Kirsten in writing, and recording her agreement, if the target level changes | When it changes |

## 3. Success metrics

| # | Signal that it worked | How it is measured | Collection starts |
|---|---|---|---|
| M-1 | A person outside the team brings SkillTrack up from the README alone and logs in as a seed user in 30 minutes or less | Timed cold run by Kirsten's nominee or a non-team classmate, logged in the handoff document. CI also runs the login integration test against PostgreSQL on every pull request. | CI: from the day the workflow merges. Cold run: winter term week 6. |
| M-2 | At least 2 of 3 instructors or students in a real-user session record a skill check-off without help | Observation sheet per session, plus a SQL count of ATTEMPT rows created during the session (query kept in the repository) | First winter real-user session, end of winter term |
| M-3 | Every OWASP ASVS Level 1 item that applies to the API is marked met, or tied to an owned risk in docs/risks.md | Checklist table in docs/design.md, updated in each pull request that touches login or student data | When the checklist merges |

## 4. Prerequisites and lead times

Each item is tracked in docs/risks.md until it lands.

| # | Prerequisite we do not control | Needed for | Owner | Start by | Risk |
|---|---|---|---|---|---|
| P-1 | OHSU confirmation on single sign-on, or a written partner decision to keep email and password | Spring handoff | Marina | Winter week 1 | R-1 |
| P-2 | A named OHSU recipient to host and maintain SkillTrack, and the handoff date | Spring handoff | Isaac | Winter week 2 | R-4 |
| P-3 | A host for the app, and who owns that account | Spring handoff | Kyohei | Winter week 6 | R-1, R-4 |
| P-4 | OHSU security review of the repository, or Kirsten's written acceptance of our ASVS-based self-check | Spring handoff | Marina | Winter week 10 | R-1, R-5 |
| P-5 | Partner approval of what data real users may enter and how long it is kept (DR-02, DR-05) | Winter sessions | Ernest | Fall Finals Week | R-5 |
| P-6 | Real users named by Kirsten: course or cohort, and session dates | Winter sessions | Marina | Fall finals week | R-4 |

## 5. User access plan

| Item | Plan |
|---|---|
| Real users or evaluators | OHSU nursing instructors who run skill check-offs, and students in the course Kirsten names [course: confirm with Kirsten] |
| How we reach them | Through Kirsten, because the team may not contact OHSU IT directly [confirm whether she can arrange student sessions] |
| When | Winter real-user sessions, Winter week 8 |
| What they do | Log in, view the skill catalog, and record a check-off (M-2) |

## 6. Partner agreement

| Item | Status |
|---|---|
| Draft v0 sent to Kirsten | Not yet sent. Planned for winter term week 2. |
| Partner agreement | **None yet.** Evidence (meeting note or email) will be added here as v1. Nothing in this document is agreed until it is. |