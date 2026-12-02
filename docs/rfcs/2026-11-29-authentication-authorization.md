**\# RFC: Authentication and Authorization for SkillTrack**

\| Author \| Marina Moger \|  
\| Date \| 2026-10-24 \|  
\| Status \| Accepted \|  
\| Decision Date \| 2026-11-29 \|  
\| Deciders \| All team members and project partner \|

**\#\# Problem and Context**

SkillTrack is a mobile app for OHSU nursing students to track their clinical skills as they progress through nursing school. Students log skills and see their progress, instructors sign off on skill competencies and give feedback, and admins manage accounts and courses. Because each role sees different information, the app has to know who every user is and what they are allowed to do.

The team has to decide how users prove who they are (authentication) and how the app decides what each user may do (authorization). This decision is hard to reverse because identity gets baked into everything else. We expect user roles and their user ID to touch at least 6 tables in the database. Every user-owned row in the database will reference a user ID, so changing identity systems later means migrating those IDs. Password hashes generally cannot be moved between systems that use different algorithms without forcing every user to reset. Every endpoint will carry a permission check, so changing the authorization model later means touching all of them. 

The decision is needed now because most features and views in the app are role dependent. If the team does nothing, there is no auth, which means we will have to redesign each feature to fit the auth if we implement it later. It makes the most sense to do it early. 

This RFC covers two decisions, because a reviewer pointed out that how users log in and what they may do inside the app are two separate questions. 

**Decision 1 (sign-in method and credential storage):** users sign in with email and password, and we store passwords as Argon2id hashes, as an interim solution until OHSU IT confirms single sign-on (SSO). OHSU IT has told us SSO integration should not be a problem, but they have not confirmed it or given a date or any further information, so we cannot plan around it.

**Decision 2 (authorization):** a user's role is stored in our own database, and shared server-side checks enforce it on every endpoint. 

They are separate because they cost different amounts to reverse: the sign-in method can be swapped later if our user IDs do not depend on it, while the authorization model touches every endpoint. They share one RFC because both hang off the same user ID, and we initially did not consider the separate implications of each element of this decision.

**\#\# Options**

**\#\#\# Option A: Do Nothing**

The app has no authentication or authorization today. Staying here costs nothing in effort now, but the cost arrives as soon as we try to specify features based on roles. Every user-specific feature and view is blocked and we cannot demo the app realistically. Trying to retrofit features we built before auth must be revisited later to add it, under deadline pressure. This is the right choice only if we were under harsh deadline pressure to deliver features that do not depend on who the user is. Our features do depend on it, so we do not think that applies.

The option adjacent to doing nothing is to build nothing for sign-in until OHSU IT gives us the necessary info to implement single sign on (SSO), then use OHSU accounts. Benefits: we never store passwords, OHSU handles account creation and offboarding, and nobody gets a new password to remember. Costs: IT has not given us a date, we cannot test against a system we cannot reach, and role-based features stay blocked in the meantime. We would still need our own user table and role rules, because SSO tells us who someone is but not whether they are a student or an instructor in our app. 

This is the right choice if IT gives us a written date and test access before our first role-dependent feature is due.

**\#\#\# Option B: Cognito Managed Identity Provider**

Create a new Cognito user pool and design authorization from our own requirements, referencing our new database design.

Cognito is AWS's managed sign-in service. It stores user accounts, handles sign-up and passwords, and hands the app a signed token (a small piece of data that proves who the user is). Last year's team put Cognito in front of their API so API Gateway (the AWS service that receives requests) checked the token before any of their code ran. Cognito manages password hashing itself and does not let us choose the algorithm.

There are two sub-options: 

* **B1: New Cognito user pool, from scratch.** We create a pool, turn off self-sign-up, define groups for student, instructor, and admin, and write authorization ourselves against our new database. Benefits: we understand every piece because we built it, and the design fits our roles and tables exactly. Costs: the team has little auth experience, so we would likely rediscover problems last year's team already solved, and it is the slowest variant.  
* **B2: Reuse last year's Cognito setup with their known problems fixed.** We keep their pattern (API Gateway checks the token, handlers take identity only from the verified token), use their permission matrix as a specification, and rewrite the authorization code to fit our database. Benefits: the configuration is sound, the matrix gives us a ready-made spec, and we have a list of mistakes to fix. Costs: we inherit design assumptions we did not choose, and our two databases store teaching and enrollment info differently, so their authorization code cannot be copied directly.

A third-party provider other than Cognito would work the same way; password hashes live inside someone else's system and cannot be exported. The team has not compared specific providers, so this RFC does not rank them. The right choice for Option C is when we want the least security code of our own and are willing to accept the provider's password handling and token format.

**\#\#\# Option C: Email/password with Argon2id, built to swap in SSO later (chosen)**

We store a user ID, email, and role in our own database, and store a password hash separately. Passwords are hashed with Argon2id. Accounts are created by admins only using a bulk CSV upload, with no open sign-up. When SSO is confirmed, we link each SSO login to the existing user ID by verified email, then delete the password hashes. Benefits: we can start building role-based features now, we control the hashing algorithm and the user ID, and moving to SSO later does not change any user-owned rows. Costs: we hold passwords, so a breach of our database is our problem. We also have to build the pieces a managed service would give us, which are password reset, email verification, rate limiting of login attempts, and session handling. Each of those is a place to get something wrong. 

This is the right choice when SSO is not available on our timeline and we want real accounts now.

**\#\# Analysis**

Argon2id is the strongest password storage choice we have evidence for. If the database leaks, the hash algorithm decides how hard it is to recover passwords. The OWASP Password Storage Cheat Sheet lists Argon2id as its first choice, with minimum settings of 19 MiB of memory, 2 iterations, and 1 degree of parallelism. RFC 9106 defines Argon2. It needs a lot of memory to compute, so cracking it on GPUs costs more than with algorithms that need little memory. Cognito's hashing is not ours to pick, so Option B cannot offer this choice. This evidence shows that Argon2id is a strong hash. It does not show that we will build everything around it correctly.

Hashing adds a cost to every login that we have not measured. Each login runs one hash computation, and the settings that slow attackers down also use our server's time and memory. We do not know yet whether the OWASP minimum settings will slow down our app, so the verification plan includes a timing test before we fix the final settings.

Option C is the most work to build. A managed service gives us password reset, lockout, and email verification as configuration, and under Option C we write each one ourselves. This is the biggest cost of the decision. We’ve decided to proceed anyway because we have a small feature set with admin-created accounts, and NIST SP 800-63B is short and specific about passwords (require length instead of complicated composition rules, check passwords against known-breached lists, and rate-limit guessing). We have no prototype yet, so our effort estimate is a judgment, not a measurement.

Keeping our own user ID is what makes a later move to SSO cheap. If the user ID is ours and credentials live in their own table, adding SSO means linking an SSO identity to an existing user, with no changes to the 6+ tables that reference the user. If we used a provider's ID as our user ID, which a Cognito setup naturally would, switching would mean migrating every reference. Cognito can also connect to outside identity providers, so Option B is not a dead end for SSO. We cannot yet say whether OHSU's SSO will work with Cognito, because that depends on what IT confirms.

Authorization carries the most risk under every option, because no identity provider writes our rules for us. Broken access control is the first category in the OWASP Top 10 (2021). Our review of last year's code and their team's known bug list found these gaps, which any option has to avoid:

* A user with an account but no database record caused a server error instead of a clean "not allowed" response.  
* Any instructor could read any user's data, rather than only students in their own courses.  
* Operations accepted student email addresses without checking that those students were enrolled.  
* User creation accepted any role string without validating it.  
* Self-sign-up was left open, and cross-origin access was set to allow all.  
* Read-only functions were given full read/write permission.

Last year's handlers repeated the same permission check inline in each function. We would write a small set of shared checks (for example, one that requires a given role) and call them everywhere, which reduces the chance that one endpoint gets a check wrong. One of the listed gaps above is not a gap for us; we want any instructor to be able to check off any enrolled student, because it fits OHSU's current process better.

Cost is low for now but has one unpriced item. We plan to use AWS's free tier through most of development and may need a paid tier for stress testing or publishing. Option C adds an email service for password setup and reset messages, which we have not picked or priced.

Three things are still uncertain. 

1. We do not know when or whether OHSU IT will confirm SSO. They told our project partner that implementing SSO should not be an issue, but since then, our messages have gone unanswered for weeks, so we do not necessarily have high hopes of getting it implemented in time.   
2. We have not tuned the hash settings.   
3. We do not know explicitly whether the partner restricts storing user data in AWS, though we assume not, as last year's team was allowed to use it.

**\#\# Recommendation and Verification Plan**

The team has decided on Option C. Email and password sign-in with Argon2id fits our timeline, keeps the hashing algorithm and user ID in our hands, and leaves a clean path to SSO. It carries conditions: user IDs are generated by us and never taken from an outside provider, password hashes sit in a separate table that only the auth code can read, and authorization uses the shared checks described above, with last year's permission matrix as the starting specification. We would revisit this choice and look again at Option B2 if the first implementation shows that password reset, rate limiting, and sessions are taking much more time than the feature work they unblock.

We will check the following at the end of sprint 4, and again when OHSU IT confirms SSO:

* A request with no valid session to any protected endpoint returns 401\.  
* A student cannot read another student's data (403 or 404).  
* An instructor can check off any enrolled student (this matches OHSU's process), and cannot check off someone who is not enrolled.  
* A user with credentials but no database row gets a 401/403, not a 500\.  
* Creating a user with an invalid role is rejected.  
* Self-sign-up is disabled, and only admins can create accounts.  
* Read-only functions cannot write to the database.  
* A database inspection shows only Argon2id hashes, no plaintext passwords, and settings at or above the OWASP minimums. Passwords and hashes never appear in logs.  
* A login with an unknown email and a login with a wrong password return the same response, and repeated failed logins are rate-limited.  
* Password setup and reset links work once and expire.  
* A login takes under 1 second on our deployed hardware at the chosen hash settings. If not, we lower the settings only down to the OWASP minimum, and otherwise revisit the decision.  
* Removing a user's password hash does not break any foreign key or user-owned row, which proves a later SSO switch will not require migrating user IDs.  
* All of the above run as automated tests in CI. 

**\#\# Constraints**

**AWS terms:** AWS services are governed by the AWS Customer Agreement. We store emails, names, roles, and now password hashes in AWS.

**Student data:** The app holds nursing students' skill progress and instructor feedback. The partner has not imposed explicit confidentiality rules, but we have not asked whether this counts as an education record under privacy law such as FERPA. We will ask our partner during our next planned meeting on 12/03/2026. The answer could change where data may be stored, and it affects Option C, because a third-party provider outside AWS would mean sending student data to another company that the partner has not approved.

**Partner-owned systems:** The details of how OHSU's identity systems work are the partner's information. Anything IT shares for the SSO integration stays out of the public repository.

**Licensing and reuse:** Whichever Argon2 library we choose must have a license compatible with our project, and we will check it before adding it. 

**\#\# Delegation and Validation**

I wrote the final draft of this RFC myself, and had Claude review it for formatting and anything that I missed. It did a better job explicitly stating the things we will check as part of our verification plan, so I added a few of its proposed bullet points. 

**\#\# Decision**

Accepted, as an interim. The team will use email/password sign-in with Argon2id password hashes and our own user IDs, and shared server-side role checks for authorization, until OHSU IT confirms SSO. When SSO is confirmed, this RFC will be superseded by a new RFC covering the switch.

**\#\# References**

* OWASP Password Storage Cheat Sheet: [https\://cheatsheetseries.owasp.org/cheatsheets/Password\_Storage\_Cheat\_Sheet.html](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)  
* RFC 9106, Argon2 Memory-Hard Function: [https\://www\.rfc-editor.org/rfc/rfc9106](https://www.rfc-editor.org/rfc/rfc9106)  
* OWASP Top 10 (2021), A01 Broken Access Control: [https\://owasp.org/Top10/A01\_2021-Broken\_Access\_Control/](https://owasp.org/Top10/A01_2021-Broken_Access_Control/)  
* NIST SP 800-63B, Digital Identity Guidelines (Authentication and Lifecycle Management): [https\://pages.nist.gov/800-63-3/sp800-63b.html](https://pages.nist.gov/800-63-3/sp800-63b.html)  
* Amazon Cognito Developer Guide, "What is Amazon Cognito?": [https\://docs.aws.amazon.com/cognito/latest/developerguide/what-is-amazon-cognito.html](https://docs.aws.amazon.com/cognito/latest/developerguide/what-is-amazon-cognito.html)  
* Last year's team's code: [https\://github.com/OHSU-SkillTrack/OHSU-SkillTrack](https://github.com/OHSU-SkillTrack/OHSU-SkillTrack)  
* SkillTrack schema draft: [https\://github.com/kviderae/SkillTrack/blob/main/docs/diagrams/skilltrack-er.png](https://github.com/kviderae/SkillTrack/blob/main/docs/diagrams/skilltrack-er.png)

**\#\# Revision Log**

| Source | Feedback | Decision | Where or why |
| ----- | ----- | :---: | ----- |
| Adison Daggett | The second through fourth paragraphs of the problem framing should be one paragraph | Changed | Problem and context: I improved the problem statement significantly with more project details and a better overview for newcomers. |
| Adison Daggett | A third-party configuration could be an option | Changed | Options: Option B now covers a managed identity provider, Cognito or a third party, with its costs and the condition for choosing it. I did not rank specific third-party providers because they mostly pose the same costs. |
| Adison Daggett | Many areas could be formatted better  | Changed | Whole document: long paragraphs split, option details separated into labeled blocks |
| Levi Cook | The decision could be two decisions: how users log in and what permissions they have | Changed | Problem and Context: now names Decision 1 (sign-in method) and Decision 2 (authorization model), why they are separate, and why they share one RFC. |
| Levi Cook | Explain what Cognito is, and how it is or would be used | Changed | Options: plain explanation of Cognito, tokens, and how last year's team used it. Options B1 and B2 and Analysis (moving to SSO) say how it would be used.  |
| Levi Cook | Option A (from scratch) felt vague; describe the ways to bend current rules or build from scratch | Changed | Options: the old Option A and B are now B1 and B2, each with concrete steps (disable self-sign-up, groups per role, token check at API Gateway, permission matrix as spec) and their own costs |

