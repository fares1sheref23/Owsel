# Owsal Database Design

**Version:** 1.0  
**Database:** Supabase PostgreSQL

## 1. Core entities

### profiles
One row per authenticated user. `id` equals `auth.users.id`.

Fields:
- `id` UUID primary key
- `display_name` text
- `preferred_language` text: `ar` or `en`
- `interests` text array
- `experience_level` text
- timestamps

### projects
A user's project workspace.

Fields:
- `id`
- `user_id`
- `title`
- `description`
- `entry_type`: `need_idea`, `have_idea`, `found_problem`, `want_to_build`
- `status`: `active`, `paused`, `completed`, `archived`
- `current_stage`
- timestamps

### journey_stages
Ordered stages for each project.

Fields:
- `id`
- `project_id`
- `stage_type`
- `status`: `locked`, `not_started`, `in_progress`, `needs_review`, `completed`
- `position`
- timestamps

### stage_outputs
Versioned structured outputs.

Fields:
- `id`
- `stage_id`
- `output_type`
- `content_json` JSONB
- `version`
- `created_by`: `user` or `ai`
- timestamps

### ai_conversations / ai_messages
Conversation metadata and messages, scoped to a project and optionally a stage. Keep message content private and avoid storing unnecessary sensitive information.

### research_sources
Source records attached to a project. Store title, URL, publisher, publication date if known, summary, and retrieval timestamp.

### roadmap_milestones / roadmap_tasks
Milestones belong to a project. Tasks belong to milestones.

## 2. Relationships

```text
auth.users 1---1 profiles
profiles 1---many projects
projects 1---many journey_stages
journey_stages 1---many stage_outputs
projects 1---many ai_conversations
ai_conversations 1---many ai_messages
projects 1---many research_sources
projects 1---many roadmap_milestones
roadmap_milestones 1---many roadmap_tasks
```

## 3. Migration

The initial SQL migration is provided at:
`supabase/migrations/0001_initial_schema.sql`

Review and run it in a development Supabase project first. Do not apply unreviewed schema changes to production.

## 4. RLS policy model

- A profile can be selected/updated only by its owner.
- A project can be selected/inserted/updated/deleted only by its owner.
- Child records are accessible only if their parent project belongs to the authenticated user.
- Avoid broad policies such as `using (true)` for private application data.

## 5. Data lifecycle

- Use timestamps for auditability.
- Archive projects rather than immediately deleting them in normal UI.
- Provide a deliberate account deletion/data cleanup process before public launch.
- Consider retention limits for AI messages and logs.
