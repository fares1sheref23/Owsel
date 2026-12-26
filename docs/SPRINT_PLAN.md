# Owsal MVP Sprint Plan

## Sprint 1 — Foundation

Goal: a clean, runnable, bilingual application foundation connected to Supabase.

### Step 1 — Create repository and app
- Create GitHub repository `owsal`.
- Create React + TypeScript + Vite app.
- Add formatting/linting conventions.
- Verify local development server runs.

### Step 2 — Install baseline dependencies
- `@supabase/supabase-js`
- `react-router-dom`
- `lucide-react`
- Tailwind CSS and shadcn/ui setup.

### Step 3 — Establish project structure
Create feature folders for auth, onboarding, dashboard, projects, journey, research, and roadmap.

### Step 4 — Add bilingual foundation
- Translation dictionaries for Arabic and English.
- Language switcher.
- Set document `lang` and `dir`.
- Verify RTL layout does not break navigation.

### Step 5 — Create Supabase project
- Create development project.
- Copy project URL and anon/publishable key.
- Add them to local environment.
- Never copy service-role key into frontend.

### Step 6 — Database migration
- Review `0001_initial_schema.sql`.
- Apply to development database.
- Verify tables, indexes, foreign keys, and RLS policies.

### Step 7 — Authentication baseline
- Sign-up, sign-in, sign-out.
- Session restoration.
- Protected route.
- Friendly loading/error states.

### Step 8 — Foundation QA
- Test registration and login.
- Test refresh/session persistence.
- Test Arabic/English switching.
- Test that one user cannot read another user's project.
- Check browser console and network errors.

### Sprint 1 definition of done
- App starts locally.
- Supabase connection works.
- Database migration is applied.
- Auth flow works.
- RLS ownership test passes.
- Arabic RTL and English LTR foundation works.
- No secrets committed.

## Sprint 2 — Core Platform
- Dashboard shell.
- Create/list/update/archive projects.
- Entry point selection.
- Journey stage initialization.
- Progress UI.

## Sprint 3 — AI Engine
- Gemini server-side integration.
- Provider adapter.
- Stage prompt registry.
- Structured response validation.
- Save output versions.
- Rate and usage controls.

## Sprint 4 — Research and Validation
- Choose search provider.
- Search Edge Function.
- Source normalization and persistence.
- Evidence vs assumption labels.
- Validation plan.

## Sprint 5 — Roadmap and Project Report
- Roadmap generation.
- Milestone/task CRUD.
- Project summary.
- Exportable report.

## Sprint 6 — Pilot readiness
- Security review.
- RLS tests.
- Responsive/accessibility review.
- AI reliability and cost tests.
- Deployment and monitoring.
- Small controlled pilot.

## Working agreement

Build one feature at a time:
1. Understand requirement.
2. Implement.
3. Run it.
4. Test happy path.
5. Test failure/permission path.
6. Review code and security.
7. Commit.
8. Move to next feature.
