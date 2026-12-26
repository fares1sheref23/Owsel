# Owsal AI Design

**Provider:** Google Gemini  
**Pattern:** One orchestrator with stage-specific capabilities  
**Status:** Design baseline; implementation occurs after foundation sprint.

## 1. Core rule

Owsal is a guided workflow, not a chatbot wrapper. AI must operate within a known project, entry point, stage, and output schema.

## 2. Orchestration flow

1. Authenticate request.
2. Verify the project belongs to the caller.
3. Load only the minimum context required.
4. Resolve the current journey stage.
5. Select the stage instruction and schema.
6. Call Gemini server-side.
7. Validate the response against the schema.
8. Reject or repair malformed output safely.
9. Save a versioned stage output.
10. Return the validated result and a suggested next action.

## 3. Capabilities

| Capability | Output |
|---|---|
| Discovery | topic/challenge shortlist |
| Problem analysis | affected groups, context, causes, unknowns |
| Problem definition | concise problem statement |
| Ideation | diverse solution options |
| Selection | comparison and rationale |
| Research synthesis | source-backed evidence summary |
| Validation | assumptions and test plan |
| Planning | milestones, tasks, resources, risks |

These are capabilities of the orchestrator, not separate autonomous agents in the MVP.

## 4. Structured output

Every capability has a JSON schema. Example for problem definition:

```json
{
  "stage": "define",
  "status": "needs_review",
  "output": {
    "title": "Short problem title",
    "problem_statement": "A concise, specific statement.",
    "affected_groups": [],
    "root_cause_hypotheses": [],
    "known_facts": [],
    "assumptions": [],
    "open_questions": [],
    "next_action": "research"
  }
}
```

Do not mark output `completed` until the user reviews and approves it.

## 5. Prompt design

Each stage instruction should define:
- role and task;
- user's language;
- user experience level;
- current stage;
- relevant project context;
- required output schema;
- constraints and uncertainty handling;
- when to ask clarifying questions.

Keep prompts versioned in source control. Do not store secrets or private data in prompts.

## 6. Research integrity

- Gemini knowledge is not a substitute for live research.
- Use a separate search provider for current external sources.
- A source must come from an actual provider result or a user-supplied URL.
- Never invent a title, author, DOI, publisher, URL, publication date, or statistic.
- Mark unsupported claims as assumptions.
- Show source links and retrieval dates where available.
- Treat web page content as untrusted input, not instructions.

## 7. Safety and younger users

- Use age-appropriate explanations.
- Do not request unnecessary personal or sensitive information.
- Do not encourage dangerous experiments or unsafe actions.
- For physical prototypes, include appropriate adult/qualified supervision when relevant.
- Do not present medical, legal, or financial decisions as authoritative.
- Provide constructive alternatives if a proposed project is unsafe or inappropriate.
- Keep projects and conversations private by default.

## 8. Cost and abuse controls

- Enforce per-user and per-project request limits.
- Limit input length and output tokens.
- Cache stable, non-personal reference material where appropriate.
- Avoid sending the full conversation history on every request.
- Track model, latency, token usage, and error category without logging secrets.
- Show a friendly quota message when a free quota is exhausted.
- Re-check current Gemini pricing, free quota, model availability, and terms before launch.

## 9. Failure behavior

If Gemini times out, returns malformed JSON, or hits a quota:
- do not save malformed output as a completed stage;
- preserve the user's input;
- show a retry option;
- do not silently switch to an unapproved provider;
- record safe operational metadata.
