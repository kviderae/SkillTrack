<!-- docs/rfcs/YYYY-MM-DD-short-title.md (or docs/adr/, whichever your repo uses) -->

# RFC: Authentication and Authorization for SkillTrack

<!-- Decision record header. Leave Status as "Proposed" until your team decides,
     before or after the reviews. Then fill in the outcome and the decision date.
     The document stays where it is; this header is what makes it a record. -->

| Field | Value |
| --- | --- |
| Author | Marina Moger |
| Date | 2026-10-24 |
| Status | Proposed |
| Decision Date | (fill when decided) |
| Deciders | (who agreed to the outcome) |
| Superseded By | (link, if applicable) |

## Problem and Context

**What decision is needed, why now, and what happens if the team does nothing. Write this so a newcomer to the project understands the stakes. 2 to 4 paragraphs.**

SkillTrack is a mobile app for OHSU nursing students to track their clinical skills as they progress through nursing school. Instructors can also use this app to sign-off on students' skill competencies and give feedback. Users will need to sign-in securely, have an account that stores their skill progression and other data, and will see different information depending on their role (student vs instructor vs admin). 

The team has to decide how users prove who they are (authentication) and how the app decides what each user may do (authorization).

This decision is hard to reverse because identity gets baked into everything else. Every user-owned row in the database will reference a user ID, so changing identity systems later means migrating those IDs. Password hashes generally cannot be moved between systems that use different algorithms without forcing every user to reset. Every endpoint will carry a permission check, so changing the authorization model later means touching all of them. We expect user roles and their login email to touch at least 6 tables in the database. 

The decision is needed now because most features and views in the app are role dependent. If the team
does nothing, there is no auth, which means we will have to redesign each feature to fit the auth if we implement it later. It makes the most sense to do it early.  

## Options

**At least three options, including "do nothing". Give each option a short name, an account of its real costs, and the condition under which it would be the right choice. An option with no such condition is a strawman, and a strawman weakens the whole document.**

### Option A: Build new authentication and authorization on Cognito from scratch

Create a new Cognito user pool and design authorization from our own
requirements, referencing our new database design. 

- Benefits: we understand every piece because we built it, no inherited mistakes, the design will fit our roles and tables exactly. 
- Costs: the team has little auth experience, so we would likely rediscover problems that last year's team already solved. This also may be the slowest option.
- Right choice because: last year's code has multiple known security and functionality gaps (open sign-up, overly broad permissions, no role validation), and fixing them might take longer than recreating them. Writing auth from scratch would give our team a better understanding of how it works.


### Option B: Bend last year's approach on Cognito to fit with our database, with the known problems fixed

Reuse last year's authentication configuration pattern (API Gateway checks the Cognito token before any code runs, handlers take identity only from the verified token), reuse their permission matrix as a specification, but rewrite the authorization code to fit our database and fix the known gaps listed by last year's team.
- Benefits: their auth configuration is sound, the permission matrix gives us a ready-made spec, and we have a ready-made list of mistakes to fix. Fastest route to working accounts if we can fix known bugs and fit it with our database. Our two databases have auth roles that are named differently, but represent the same figures (student, instructor, admin).
- Costs: we inherit design assumptions we did not choose. Our two databases store teaching and enrollment info differently, so authorization cannot be copied directly.
- Right choice when: configuration changes work with our new database, and the fixes are small relative to starting over.


### Option C: Do Nothing

The app has no authentication or authorization today. Staying here costs nothing in effort now, but the cost arrives as soon as we try to specify features based on roles. Every user-specific feature and view is blocked and we cannot demo the app realistically. Trying to retrofit features we built before auth must be revisited later to add it, under deadline pressure. This option is the right choice if we were under harsh deadline pressure to deliver on other features. 


## Analysis

**The technical tradeoffs that matter for this decision: performance, complexity, maintainability, security, cost. Argue from evidence (benchmarks, prototypes, documentation, prior art) and cite what you relied on so a reviewer can check it. Acknowledge what you are uncertain about.**

Options A and B both use Cognito, so the real difference is the starting point: a blank project versus last year's configuration and permission spec. Authentication (Cognito checks the token) is mostly configuration in either option. Authorization (our rules about who may do what) must be written by us in both, so it is where most of the risk and effort sits.

Authorization mistakes are among the most common serious web application vulnerabilities (OWASP Top 10 category on broken access control). Many fixes needed to be made to last year's code in order to deploy it for testing. Our review of last year's code & last year's group's known bugs lists concrete gaps that Option B would need to fix, and that Option A would need to avoid independently:

- A user with a Cognito account but no database record caused a server error instead of a clean "not allowed" response.
- Any instructor could read any user's data, rather than only students in their own courses.
- Operations accepted student email addresses without checking that those students were actually enrolled in the instructor's course.
- User creation accepted any role string without validating it.
- Self-sign-up was left open, and cross-origin access was set to allow all.
- Functions that only read data were given full read/write permission.

Last year's handlers repeated the same permission-check code inline in each function. For our app we would write a small set of shared checks (for example, one that requires a given role and one that confirms an instructor teaches a given course) and call them everywhere. This reduces the chance that one endpoint gets a check wrong.

We plan to use AWS's free tier throughout most of our development. We may need to upgrade to a paid tier when stress testing or upon publishing. 

We have not confirmed that Cognito is the team's final choice for identity service provider. It made sense as it works well with AWS and that is what we inherited, but we have not yet weighed the specifics of other identity service providers. We do not yet know explicitly whether the partner restricts storing user data in AWS, though we assume not, as last year's team was allowed to use it.

## Recommendation and Verification Plan

**Which option you propose and why it wins the analysis above. Then, concretely: how will the team know it worked? List the tests, metrics, or acceptance criteria that would detect failure, and when they will be checked.**

Option B, rebuilding on Cognito using last year's configuration pattern and permission matrix as a starting spec, with authorization rewritten as shared functions and the known gaps fixed. It wins because it is the fastest path to working accounts, it starts from a documented design with a known list of defects, and the part that cannot be reused (authorization code) must be written in either option anyway. Condition for switching to Option A: if an attempt at implementation shows the reusable configuration is not as sound as our initial review showed.

How we will know it worked (checked at end of sprint 2):

- A request with no token to any protected endpoint returns 401.
- A student cannot read another student's data (returns 403 or 404).
- An instructor cannot check off a student who is not enrolled (we want any instructor to be able to check off any enrolled student as it fits better with OHSU's current process, despite it being listed as a known bug from last year's team).
- A user with a Cognito account but no database row gets a 401/403, not a 500.
- Creating a user with an invalid role is rejected.
- Self-sign-up is disabled; only admins can create accounts.
- Read-only functions cannot write to the database.
- All of the above run as automated tests in CI (which has not been written yet either).
## Constraints

**Licensing, data use, IP, and the partner confidentiality boundary as they bear on this decision. If none apply, say so explicitly and briefly explain why.**

AWS services are governed by the AWS Customer Agreement. The app stores emails, names, and roles in AWS. The partner has not imposed any explicit confidentiality rules. 

## Delegation and Validation

I did not use any AI tools for this RFC. 

## Decision

Proposed.