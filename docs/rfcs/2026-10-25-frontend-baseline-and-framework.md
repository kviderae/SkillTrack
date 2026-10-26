# RFC: Frontend Framework for SkillTrack

| Field | Value |
| --- | --- |
| Author | Ernest Kvidera |
| Date | 2026-10-25 |
| Status | Proposed |
| Decision Date | (fill when decided) |
| Deciders | (who agreed to the outcome) |
| Superseded By | (link, if applicable) |

## Problem and Context

SkillTrack is an app for OHSU nursing students to track their clinical skills. Instructors can review student progress, sign off on skills, and give feedback. Our redesign will also improve drug cards and add rubrics, checklists, and guidelines for each skill.

Our team needs to decide how to build the frontend using React Native. We have three options: create a completely new framework, rebuild the existing frontend into something new, or keep the existing framework and build on top of it.

This decision matters because it will affect how we build screens, reuse components, and connect the frontend to the backend. Choosing an approach early should help us avoid unnecessary work and make the app easier to maintain.

## Options

### Option A: Create a New Framework Using React Native

Build the frontend from scratch using React Native. We would create new components, navigation, styling, and screens based on the redesigned app.

**Benefits:**
- Complete control over the design and structure.
- Avoids carrying over problems from the old frontend.
- Lets us build the app around our new requirements.

**Costs:**
- Takes the most time because we must rebuild everything.
- Increases the risk of missing existing functionality.
- Requires us to create and test the entire frontend architecture.

This option makes sense if the existing frontend is difficult to work with or cannot support the redesign.

### Option B: Rebuild the Existing Frontend Using React Native

Use the existing frontend as a reference but rebuild most of it using React Native. We could keep useful logic and features while changing the UI and overall structure.

**Benefits:**
- Lets us improve the existing design and architecture.
- Allows us to reuse useful code and existing functionality.
- Gives us more control over the redesigned app without starting completely from zero.

**Costs:**
- Still requires rewriting many components.
- Some existing code may not work with React Native.
- We must spend time figuring out what can be reused.

This option makes sense if the existing frontend has useful functionality but needs major changes.

### Option C: Build on the Existing Framework Using React Native

Keep as much of the existing frontend as possible and introduce React Native where it makes sense. We would focus on improving the current app instead of replacing most of it.

**Benefits:**
- Could save time by reusing existing code.
- Preserves functionality that already works.
- Lets us focus more time on new features like drug cards, rubrics, and checklists.

**Costs:**
- Existing design or code problems may remain.
- Some web components and libraries may not work with React Native.
- Combining the existing frontend with React Native could make the architecture more complicated.

This option makes sense if the existing frontend is in good shape and can support most of the redesign.

## Analysis

The main difference between these options is how much of the existing frontend we keep. Starting over gives us the most control but takes the most time. Rebuilding the frontend lets us fix existing problems while keeping useful code. Building on the current framework could save time, but it depends on how well the existing code supports the redesign.

React Native is worth considering because SkillTrack is a mobile app. It supports reusable components and helps us build mobile interfaces. However, existing web components cannot always be reused directly, so we need to check how the current frontend is built before deciding how much code we can keep.

All three options will need to support the backend API, authentication, and different student and instructor features. We also need to make sure the app works on mobile devices and that features like checklists and rubrics are easy to use.

We have not tested these options against each other yet. Before making a final decision, we should review the existing repository and build a small prototype to see which approach works best.

Documentation we can use:
- React Native: https://reactnative.dev/docs/getting-started
- React: https://react.dev/
- Expo: https://docs.expo.dev/

## Recommendation and Verification Plan

**Recommendation: Option A — Create a New Framework Using React Native. **

This option gives us a chance to redesign the UI, and create reusable components, without having to worry about keeping track of the old database system or the old UI that we don’t love.

**How we will check to see if we need to rebuild:**

1. Review the existing frontend and identify code we can reuse.
2. Build a sample skill page with a checklist and rubric using React Native.
3. Test the page with the backend API or a mock API.
4. Check that the interface works on mobile devices.
5. Make sure students and instructors see the correct features.
6. Check for accessibility problems and test the main interactions.
7. Have another team member review the code and setup instructions.

We should review the results before rebuilding the entire frontend. If the prototype works better than the demo’s we have, and can be mutated to fit our new database design, we should reconsider our choice to option B.

## Constraints

We need to follow any OHSU requirements for privacy, security, accessibility, and data handling. We also need to check the licenses of any libraries we use.

The frontend should not store sensitive credentials or handle authorization by itself. The backend must still verify that users have permission to perform restricted actions.

We have not confirmed all partner requirements or the final deployment targets yet, so those should be checked before the decision is finalized.

## Delegation and Validation

**What we used AI for:**

AI helped explain and elaborate the options we have discussed as a team. The recommendation has not been confirmed through group discussion.

**What we need to verify:**

We need to review the existing repository, test a React Native prototype, and confirm that the frontend can communicate with the backend. We should also check which testing and CI tools already exist rather than assuming they are available.

**What we will review ourselves:**

A team member should check the existing code, identify what can be reused, and test the prototype before we commit to rebuilding the frontend. This is important because changing the frontend later could require rewriting many screens.

The requirements for AI use are described in AGENTS.md

## Decision

**Draft — not yet accepted.**

We recommend Option A because it gives us a fresh start to implement our new database design. The team should make the final decision after reviewing the repository and testing a small prototype.

When the team decides, update this section with the outcome, date, and person who led the decision.
