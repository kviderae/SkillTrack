\# RFC: Frontend Framework for SkillTrack

Author: Ernest Kvidera  
Date: 11-17-2026  
Status: Accepted  
Decision Date: 11-17-2026  
Deciders: Ernest, Marina, Isaac, Kyohei  
Superseded By: N/A

\# 1\. Problem and Context

SkillTrack is an app for OHSU nursing students to track their clinical skills. It will be used by instructors to check the progress of the students, sign off on completed skills, and give feedback. This new version of the app also includes enhancements to the drug cards and rubrics, checklists, and guidelines for individual skills. This request for comments (RFC) relates to the frontend part of the application where students and instructors complete these tasks.

The decision has been made to rebuild the frontend part of SkillTrack using React Native instead of extending it further. The specific rationale behind this is that in the past the development of this project went in the direction that did not satisfy the partner. Adding more functionality would only result in spending even more time in implementing something in the wrong direction. A rebuild allows us to structure our interface based on agreed-upon requirements and new workflows.

React Native is an application development framework based on React and JavaScript/TypeScript, in which components are rendered as native components, rather than having the whole user interface treated like a regular web page \[1\]. The component approach applies to SkillTrack’s mobile workflows, but does not ensure out of the box usability, security, performance, or maintenance; it depends on the implementation and testing.

Choosing one of the alternatives at this point is important as the approach choice has implications for how the application is navigated, components are designed, backend system is integrated, and how tasks among team members are divided. Procrastinating the choice will lead to implementing more functionality based on the approach that the partner does not want to pursue any longer, creating a need for refactoring.

The scope of the change is limited to frontend of the application. The backend system and the data model are to remain unchanged, and existing APIs, authorization and role management features are to be retained as well. The current implementation is to be used as the reference for desired behavior rather than to dictate the components that are to be reused.

\# 2\. Options

Option 0: Do nothing for now. Retain the current frontend and postpone the redesign. The immediate cost is minimized; there will be no migration issues, and the team will work on other activities. Yet the partner's dissatisfaction is left unattended, and the development of the new features will be put off. It might be an acceptable choice if the partner agreed with the current course or if the schedule was incompatible with redesign. Neither condition applies to the current state of the team.

Option A: Complete rewrite with React Native (selected). Develop the whole application from scratch, including a new navigation flow, screens organization, styles, and components based on the redesigned workflow for the students and teachers. Treat the previous application as a source of behaviors, but not the architectural choices for the frontend per se. It is the most expensive option regarding implementation and regression testing costs, and there is a possibility of overlooking some useful functionality. Option A offers the best chance of alignment in terms of architecture with the expected direction from the partner.

Option B: Move the useful functionality to the new React Native frontend. Refactor most of the interface, but consciously move the tested workflows and the non-UI reusable code from the current implementation. In this way, it might be possible to keep some useful behaviors, but the team would need to analyze dependencies and adapt the code using browser-specific APIs or web components. The analysis and migration of the existing code may take quite a lot of time. This option might be preferred in case there is any valuable separated functionality in the current implementation, which could be reused without adopting the wrong direction.

Option C: Gradually extend the current frontend. Keep the existing architecture and add redesigned functionality with the least effort. Although this approach can deliver features quickly and preserve the current behavior, the risk here is to implement design/architectural decisions inconsistent with the expectations of the partner. In case the existing frontend was designed for the web, React Native components cannot simply replace the web components because the React Native for Web allows using only a part of the existing dependencies in browsers \[2\].

The main difference among the options is the portion of the current implementation to be preserved, where Option A implements a new frontend according to the requirements, while Option B migrates selected features intentionally and Option C retains the existing architecture. It should be stated that rebuild is not necessarily quicker or better from the technical perspective because it is chosen due to the requirement to change the direction of the project.

\# 3\. Analysis

Compatibility is, therefore, the key issue at stake here, both in terms of the partner's needs and cost/time required to replace what is already being done. Evidence of the statement in question from the team's perspective with respect to the project is the dissatisfaction with the results of the previous implementation. This is one of the reasons why Option C should be discarded. Thus, any cost/time considerations will have a qualitative nature.  
Additional time is required to come up with and test the new structure of the frontend. This takes more time than adding new features to the existing implementation does. At the same time, in case of option C, less time might be required if it is possible to add changes to the current implementation without using any hacks. Less time would also be needed to get used to the approach which is not supported by the partner. In case of option B, time would be saved during the re-implementation due to portability of the logic.

React Native has its own built-in components and native rendering \[1\], and, therefore, the existing web UI components have to be refactored. The reusability level of the business logic, APIs, validation, and flows will depend on how independent these parts are of the UI. It is necessary to perform package analysis, navigation, UI components, API clients, and dependency analysis to discover which parts can be reused in the project. In this way, we won’t lose any valuable functionality and waste our time with trying to reuse UI code that cannot be reused. We performed code analysis, and it turned out that refactoring of the backend requires refactoring of the frontend as well.

The use of a new front-end allows setting the boundaries of components, navigation, and UI for skill summary, checklist item, rubric, and status. The code review and documentation concerning the project configuration should make sure that another developer can run and understand the architecture of the application. The quality of the new code is most important now.

Performance and Usability. Selecting a framework does not provide any evidence that an application will perform better and will be more user-friendly. It is important to review screens on all devices where the application will work in order to identify some errors. Problems with interaction, layout and workflow, as well as errors in working on particular devices, must be identified prior to the development of screens, and not afterwards. Performance requirements need to be reasonable and realistic in the context of the project and not fabricated for testing purposes.

Security and Data Integrity. The implementation of the new frontend should not negatively affect access control in the current system. Showing different buttons for students and teachers is only a convenience function while validation of the process will occur at the backend. API should be implemented according to existing standards.

Audit has been conducted on the old codebase and there is a conclusion that can be reached on our Codebase Audit \[4\]. After the audit has been conducted on the old codebase, it became clear to us that we needed to prototype the frontend we wanted as opposed to the old one.

Option A is justifiable since the partner wants to stray away from the way things have been done previously. Some of the risks involved in this process include the further development and loss of functionality. These risks will be solved by documenting all important workflows, knowing the dependencies and APIs and finally conducting a vertical slice test.

\# 4\. Recommendation and Verification Plan

Recommendation: Option A — complete frontend rebuild using React Native.

Option A was chosen by the team due to the fact that the former frontend implementation was heading in the wrong direction for the project partner. It is possible that extending the former frontend implementation would revive some features which were planned to be abandoned. The former implementation will become the source of knowledge about the necessary behavior, however, the frontend architecture won't be taken into consideration by default. Any changes to the backend and data model are out of scope unless considered separately.

We discussed within our group the functionality in which the new frontend should provide for both students and instructors. It involved such aspects as viewing clinical skills by students, completing checklists and understanding the criteria presented in the rubrics as well as instructors' work with the application, viewing their students' achievements. 

Figma was chosen by our group to create the prototype with a checklist and rubric on the sample skill page, which is a good start to evaluate the new frontend before making it complete and adding other functions to it. Also, it was decided that the following steps would help us see what issues could arise and whether it is the correct choice for the project.

\# 5\. Constraints

The frontend application must use the authorized authentication method and does not keep any server-side secrets. There can be different opinions of students and teachers, but the abilities of actions on the backend side must be restricted. 

Consider all of the license agreements for React Native, possibly Expo and other third-party libraries prior to their use in your project. Prepare the document of dependency and license agreement review together with the required changes in your project. Do not use any library without consideration of all of the possible obligations.

\# 6\. Delegation and Validation

AI tools were used to format, improve the RFC’s structure, and as a thesaurus. AI output was treated as drafting assistance. 

The existing Repository was audited by Marina, and was discussed as a group. Audit found here: https\://github.com/kviderae/SkillTrack/blob/main/docs/inherited%20Codebase%20Audit.pdf 

\# Decision

\*\*Accepted — Option A: Complete frontend rebuild using React Native.\*\*

A total reimplementation was chosen by the team due to the fact that the direction of the previous frontend implementation did not meet the expectations of the partner of the project. The frontend will now be developed based on the previously agreed upon requirements and rethought workflows of students and instructors. The current app will be utilized in order to get the required behavior and data interaction, but the frontend architecture of the current app will not be maintained by default.

The team is ready to pay the price of higher implementation and regression testing costs for better chances to match the frontend to the direction of the partner. The backend, authentication, role enforcement and data model stay the same as a result of this choice unless the separate review and approval are done.

Decision date: 11-17-2026. Deciders: Marina, Isasc, Ernest, Kyohei.

\# References

\[1\] React Native. “Core Components and Native Components.” https\://reactnative.dev/docs/intro-react-native-components (accessed 22 Nov. 2026).

\[2\] React Native for Web. “React Native for Web.” https\://necolas.github.io/react-native-web/docs/ (accessed 22 Nov. 2026).

\[3\] Expo. “Expo Documentation.” https\://docs.expo.dev/ (accessed 22 Nov. 2026). Use this source for project-specific claims only if the team is using or evaluating Expo.

Project evidence: The team’s stated rationale is that the previous codebase took a direction the project partner was not satisfied with. The earlier draft is recorded in “RFC \- Frontend Baseline \_ Framework.pdf.” Add precise repository evidence before submission where available, such as relevant files, commits, issues, pull requests, or written partner feedback. No repository inspection results or measured prototype results were supplied for this draft.

\[4\] https\://github.com/kviderae/SkillTrack/blob/main/docs/Inherited%20Codebase%20Audit.pdf 

\# Revision Log (submission only)

\| Source \| Feedback \| Decision \| Where or why \|  
\|---\|---\|---\|---\|

\| Collin \| The problem stakes were generally understandable, but the RFC needed a brief explanation of React Native and why the team was considering it. \| Changed \| Problem and Context: goes into more depth on React Native and explains its relevance to SkillTrack’s mobile workflows. \|

\| Collin \| The analysis did not deeply compare the options’ time costs. \| Changed \| Options and Analysis: compare relative factors between reimplementation and mutation \|

\| Sangwoo  \| The current frontend framework and its shortcomings were not identified, and the urgency of the decision was unclear. \| Changed \| Problem and Context: states the partner’s dissatisfaction with the existing implementation direction and explains the cost of continuing or doing nothing. Exact framework details remain to be verified from the repository. \|

\| Sangwoo  \| A do-nothing option was missing. \| Changed \| Options: adds Option 0, explains its immediate savings and the consequence of leaving partner concerns unresolved. \|

\| Sangwoo  \| Options B and C sounded too similar. \| Changed \| Options: distinguishes migrating useful functionality into a new React Native frontend from incrementally extending the existing architecture. \|

\| Sangwoo  \| The verification plan lacked pass/fail criteria. \| Changed \| Recommendation and Verification Plan: adds eight testable criteria covering requirements alignment, workflows, data, roles, devices, accessibility, setup, and schedule. \|

\| Sangwoo  \| The recommendation and prototype plan were confusing because the RFC recommended A before testing but then suggested switching to B if the prototype worked. \| Changed \| Recommendation and Verification Plan and Decision: records the team’s accepted rebuild decision and defines how verification will evaluate implementation success rather than implying that prototype success automatically selects B. \|

\| Sangwoo  \| The existing repository should be reviewed before recommending a rebuild. \| Changed \| Analysis and Delegation and Validation: identifies repository inspection as a required check and states it was completed. \|

\|  Kirsten  \| The introduction and constraints should clarify the history and extent of the redesign. \| Changed \| Problem and Context and Constraints: explains why the existing direction is being replaced and distinguishes frontend scope from backend/data-model scope. \|

\| Kirsten  \| Recommendations need clearer evidence and citations. \| Changed \| Analysis and References: cites official React Native, React Native for Web, and Expo documentation, and explicitly identifies the project evidence currently available and the evidence still to add. \|

\| Kirsten  \| Some sections read like an outline and need more formal final-draft prose. \| Changed \| All sections: converted outline-style statements into statements with a tone that matches that of a final draft. \|  
