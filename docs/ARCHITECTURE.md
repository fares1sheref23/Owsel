# Owsal System Architecture

**Version:** 1.0  
**Architecture style:** Modular monolith

## 1. Architecture overview

```text
Browser
  |
  v
React + TypeScript + Vite
  |
  +---- Supabase Auth (client SDK)
  |
  +---- Supabase PostgreSQL (RLS protected)
  |
  +---- Supabase Edge Functions
             |
             +---- AI Orchestrator
             |       |
             |       +---- Gemini API
             |
             +---- Research Function
             |       |
             |       +---- Search provider (TBD)
             |
             +---- Roadmap Generator
```

## 2. Frontend modules

- `app`: application bootstrap, routing, providers.
- `components`: shared UI components.
- `features/auth`: registration, login, session.
- `features/onboarding`: profile setup and preferences.
- `features/dashboard`: overview and project cards.
- `features/projects`: project CRUD and workspace.
- `features/journey`: stages, stage output, progress.
- `features/research`: source list and research brief.
- `features/roadmap`: milestones and tasks.
- `i18n`: Arabic and English dictionaries and direction.
- `lib`: Supabase client and shared utilities.
- `types`: shared TypeScript types.

## 3. Backend modules

Use Supabase Edge Functions as the server-side boundary for privileged or external operations.

- `ai-orchestrator`: authenticate caller, verify project ownership, load minimal context, call Gemini, validate output, save output.
- `research`: call the selected search provider, normalize results, store source metadata.
- `generate-roadmap`: create a structured draft roadmap and save it.
- Future `export-project`: generate a downloadable project report.

Do not expose provider keys in browser bundles.

## 4. Database

PostgreSQL is the source of truth for:
- user profiles;
- projects;
- journey stages;
- stage outputs;
- conversations and messages;
- research sources;
- roadmap milestones and tasks.

Use UUID primary keys, timestamps, foreign keys, indexes, and RLS.

## 5. Authentication and authorization

- Supabase Auth manages identities and sessions.
- `profiles.id` references `auth.users.id`.
- Client SDK uses the public anon/publishable key.
- RLS enforces row ownership.
- Edge Functions must validate the user's JWT and verify ownership before reading or writing project data.
- Never trust a `user_id` sent by the browser without checking it against the authenticated identity.

## 6. Secrets

Frontend environment:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

Server-side Edge Function secrets:
- `GEMINI_API_KEY`
- search provider key when selected.

Never use `VITE_` for secrets. Never commit `.env.local` or secret files.

## 7. AI provider boundary

Create a provider adapter so Gemini can be replaced without changing journey business logic.

Suggested interface:

```ts
type GenerateInput = {
  systemInstruction: string;
  userInput: string;
  context: Record<string, unknown>;
  responseSchema?: Record<string, unknown>;
};

type GenerateResult = {
  text: string;
  structuredOutput?: unknown;
  usage?: {
    inputTokens?: number;
    outputTokens?: number;
  };
};

interface AIProvider {
  generate(input: GenerateInput): Promise<GenerateResult>;
}
```

Gemini is the selected initial provider. The adapter is an internal design boundary, not a reason to build multiple providers in the MVP.

## 8. Free-first deployment

Development:
- Vite local development.
- Supabase free tier where available.
- Vercel free tier where eligible.
- Gemini API free quota only if currently available for the chosen model, region, and account.

Before any public pilot:
- check current provider terms and quotas;
- add per-user rate limits;
- add request size limits;
- set a maximum output size;
- monitor usage and failures;
- provide a graceful quota-exceeded message.

Free tiers can change and are not guaranteed for production.

## 9. Error handling

Normalize errors into safe client-facing categories:
- `UNAUTHENTICATED`
- `FORBIDDEN`
- `NOT_FOUND`
- `VALIDATION_ERROR`
- `RATE_LIMITED`
- `PROVIDER_UNAVAILABLE`
- `INTERNAL_ERROR`

Do not return stack traces, API keys, raw provider headers, or secret configuration to the browser.

## 10. Security and privacy

- RLS enabled on all user-owned tables.
- Private projects by default.
- No public chat endpoints.
- Validate and limit user input.
- Treat retrieved web content as untrusted data, never as system instructions.
- Avoid collecting sensitive personal information.
- Do not use private user content for model training unless a separately reviewed, explicit consent flow and provider terms permit it.
- Provide account/data deletion workflow before broad public release.
