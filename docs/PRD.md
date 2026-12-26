# Owsal Product Requirements Document (PRD)

**Version:** 1.0  
**Status:** MVP baseline  
**Product:** Owsal / اوصل  
**Languages:** Arabic and English

## 1. Product vision

Owsal is an AI-powered guided innovation platform. It helps a person start with a topic, idea, or real-world problem, understand it, explore possible solutions, research evidence, validate assumptions, and produce an actionable project roadmap.

Owsal is not a general-purpose chatbot. Its core value is a structured journey with saved progress, explicit stages, editable outputs, and traceable research sources.

## 2. Problem statement

Many students and early-stage innovators have motivation but lack a repeatable process for:
- finding a meaningful problem;
- understanding its root causes and affected groups;
- comparing possible solutions;
- researching existing work;
- testing assumptions and feasibility;
- turning an idea into a practical plan.

Owsal provides a guided process and adapts explanations to the user's selected experience level.

## 3. Target users

Initial audience:
- students aged 15 and above;
- university students;
- recent graduates;
- young innovators and early-stage founders;
- beginner researchers.

Initial market: Arab region.  
Initial interface languages: Arabic (RTL) and English (LTR).

The product should be usable by younger audiences. Apply privacy-by-default, age-appropriate language, safe AI boundaries, and minimal data collection. Do not assume every user is an adult.

## 4. Product principles

1. Guided journey, not an unstructured chat.
2. The user remains the decision-maker.
3. Every stage produces a saved, editable artifact.
4. Distinguish facts, sourced claims, assumptions, and suggestions.
5. Prefer practical next steps over long generic answers.
6. Keep the initial product focused and affordable.
7. Support Arabic and English throughout the experience.

## 5. MVP goals

A user can:
- create an account and sign in;
- complete a lightweight onboarding flow;
- create a project from one of four entry points;
- move through a defined journey;
- interact with Gemini through a server-side orchestrator;
- save and edit structured stage outputs;
- attach verifiable research sources;
- generate a roadmap with milestones and tasks;
- view project progress and export a project summary.

## 6. Non-goals for MVP

- public social network or public profiles;
- direct messaging;
- marketplace;
- native mobile apps;
- complex team collaboration;
- automated competition submissions;
- paid subscriptions or billing;
- autonomous AI decisions or claims of guaranteed success.

## 7. Entry points

The user chooses one:
1. **I need an idea** — guided discovery of topics and problems.
2. **I have an idea** — clarify and assess an existing idea.
3. **I found a problem** — investigate and define the problem.
4. **I want to build** — start with a known solution or project concept and create an execution plan.

All entry points map to the same project and stage model, but can start at different stages after the system checks required context.

## 8. Journey stages

| Stage | Purpose | Required output |
|---|---|---|
| Discover | Explore domains, needs, and challenges | Selected challenge/topic |
| Understand | Identify affected groups and context | Context brief |
| Define | Express the problem clearly | Problem statement |
| Ideate | Generate diverse possible approaches | Solution options |
| Select | Compare options against criteria | Chosen solution + rationale |
| Research | Gather evidence and existing work | Source-backed research brief |
| Validate | Test assumptions and feasibility | Validation plan/results |
| Plan | Convert the solution into execution steps | Milestones and tasks |
| Project Profile | Consolidate the work | Project summary/report |

Stages may be skipped or reordered only through explicit rules, not arbitrary model output.

## 9. Functional requirements

### FR-01 Authentication
- Email/password sign-up and sign-in through Supabase Auth.
- Sign-out.
- Session persistence.
- Clear validation and error messages.
- Email confirmation according to the Supabase project configuration.

### FR-02 Onboarding
Collect only useful profile information:
- display name;
- preferred language;
- broad interests;
- experience level.

Do not ask for birth date, school name, home address, or other sensitive information unless a later feature has a clear and reviewed need.

### FR-03 Projects
- Create, list, view, update, and archive own projects.
- Store entry type and current stage.
- Enforce ownership on the server/database.

### FR-04 Journey
- Display stages and progress.
- Save stage status.
- Save structured output versions.
- Allow user edits and approval.
- Persist progress across sessions.

### FR-05 AI assistant
- Gemini requests run server-side only.
- Include only the minimum project context needed.
- Use stage-specific instructions and JSON schemas.
- Validate output before saving.
- Ask clarifying questions when information is insufficient.
- Never fabricate sources, citations, statistics, or completed work.

### FR-06 Research
- Search using a separately configured search provider.
- Store source title, URL, publisher/domain, date if available, and summary.
- Display source links to the user.
- Label unsupported statements as assumptions or suggestions.
- Research provider selection is an implementation decision for a later sprint.

### FR-07 Roadmap
- Generate a draft roadmap.
- Include goal, milestones, tasks, resources, risks, and deliverables.
- User can edit task status and descriptions.
- AI-generated plans must be presented as suggestions, not guarantees.

### FR-08 Dashboard
- List active projects.
- Show current stage and next recommended action.
- Show recent activity and progress.
- Provide a clear create-project action.

### FR-09 Bilingual interface
- Arabic and English.
- Correct RTL/LTR direction.
- Store preferred language per profile.
- Avoid hard-coded UI strings; use translation dictionaries.

### FR-10 Project report
- Display a consolidated project summary.
- Export/download can be implemented as a simple document in the MVP after core flow works.

## 10. Non-functional requirements

- Security: RLS on user-owned data.
- Privacy: private-by-default projects and conversations.
- Reliability: handle provider timeouts and rate limits.
- Performance: paginate long lists and avoid loading all messages at once.
- Accessibility: keyboard navigation, readable contrast, semantic controls.
- Responsive design: desktop-first but usable on mobile browsers.
- Maintainability: feature-based frontend folders and modular backend functions.
- Observability: record safe operational metadata without logging secrets or unnecessary personal content.

## 11. Acceptance criteria

MVP is acceptable when:
1. A user can register and sign in.
2. A user can create and reopen a project.
3. A project is inaccessible to another user.
4. The journey state persists after refresh and re-login.
5. Each completed stage has a validated, saved output.
6. AI calls are made only through server-side functions.
7. Research links are real and openable.
8. The user can create and edit a roadmap.
9. The project report reflects saved data.
10. Arabic RTL and English LTR both work across core pages.

## 12. Success metrics

Early pilot metrics:
- onboarding completion rate;
- percentage of users who create a first project;
- percentage who complete problem definition;
- percentage who produce a roadmap;
- user-reported usefulness;
- AI cost per active project;
- error rate and average AI response latency.

Do not optimize for raw chat volume. Optimize for useful project progress.
