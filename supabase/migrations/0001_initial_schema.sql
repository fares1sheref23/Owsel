-- Owsal MVP initial schema
-- Apply only to a development Supabase project first.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  preferred_language text not null default 'en'
    check (preferred_language in ('ar', 'en')),
  interests text[] not null default '{}',
  experience_level text
    check (experience_level is null or experience_level in ('beginner', 'intermediate', 'advanced')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 120),
  description text,
  entry_type text not null
    check (entry_type in ('need_idea', 'have_idea', 'found_problem', 'want_to_build')),
  status text not null default 'active'
    check (status in ('active', 'paused', 'completed', 'archived')),
  current_stage text not null default 'discover',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.journey_stages (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  stage_type text not null
    check (stage_type in ('discover', 'understand', 'define', 'ideate', 'select', 'research', 'validate', 'plan', 'project_profile')),
  status text not null default 'not_started'
    check (status in ('locked', 'not_started', 'in_progress', 'needs_review', 'completed')),
  position integer not null check (position > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(project_id, stage_type),
  unique(project_id, position)
);

create table if not exists public.stage_outputs (
  id uuid primary key default gen_random_uuid(),
  stage_id uuid not null references public.journey_stages(id) on delete cascade,
  output_type text not null,
  content_json jsonb not null default '{}'::jsonb,
  version integer not null default 1 check (version > 0),
  created_by text not null default 'ai'
    check (created_by in ('user', 'ai')),
  created_at timestamptz not null default now(),
  unique(stage_id, output_type, version)
);

create table if not exists public.ai_conversations (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  stage_id uuid references public.journey_stages(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ai_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.ai_conversations(id) on delete cascade,
  role text not null check (role in ('user', 'assistant', 'system')),
  content text not null check (char_length(content) <= 20000),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.research_sources (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  url text not null,
  publisher text,
  published_at date,
  summary text,
  retrieved_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.roadmap_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  description text,
  position integer not null check (position > 0),
  status text not null default 'not_started'
    check (status in ('not_started', 'in_progress', 'completed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(project_id, position)
);

create table if not exists public.roadmap_tasks (
  id uuid primary key default gen_random_uuid(),
  milestone_id uuid not null references public.roadmap_milestones(id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'not_started'
    check (status in ('not_started', 'in_progress', 'completed')),
  due_date date,
  position integer not null default 1 check (position > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_projects_user_updated
  on public.projects(user_id, updated_at desc);
create index if not exists idx_journey_project_position
  on public.journey_stages(project_id, position);
create index if not exists idx_stage_outputs_stage_created
  on public.stage_outputs(stage_id, created_at desc);
create index if not exists idx_conversations_project
  on public.ai_conversations(project_id, created_at desc);
create index if not exists idx_messages_conversation
  on public.ai_messages(conversation_id, created_at);
create index if not exists idx_sources_project
  on public.research_sources(project_id, retrieved_at desc);
create index if not exists idx_milestones_project
  on public.roadmap_milestones(project_id, position);

-- Enable RLS on all application tables.
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.journey_stages enable row level security;
alter table public.stage_outputs enable row level security;
alter table public.ai_conversations enable row level security;
alter table public.ai_messages enable row level security;
alter table public.research_sources enable row level security;
alter table public.roadmap_milestones enable row level security;
alter table public.roadmap_tasks enable row level security;

-- Profiles: owner only.
create policy "profiles_select_own"
on public.profiles for select
using (auth.uid() = id);

create policy "profiles_insert_own"
on public.profiles for insert
with check (auth.uid() = id);

create policy "profiles_update_own"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

-- Projects: owner only.
create policy "projects_select_own"
on public.projects for select
using (auth.uid() = user_id);

create policy "projects_insert_own"
on public.projects for insert
with check (auth.uid() = user_id);

create policy "projects_update_own"
on public.projects for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "projects_delete_own"
on public.projects for delete
using (auth.uid() = user_id);

-- Child rows are visible only when the parent project belongs to the caller.
create policy "journey_stages_owner_all"
on public.journey_stages for all
using (
  exists (
    select 1 from public.projects p
    where p.id = journey_stages.project_id
      and p.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.projects p
    where p.id = journey_stages.project_id
      and p.user_id = auth.uid()
  )
);

create policy "stage_outputs_owner_all"
on public.stage_outputs for all
using (
  exists (
    select 1
    from public.journey_stages s
    join public.projects p on p.id = s.project_id
    where s.id = stage_outputs.stage_id
      and p.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from public.journey_stages s
    join public.projects p on p.id = s.project_id
    where s.id = stage_outputs.stage_id
      and p.user_id = auth.uid()
  )
);

create policy "conversations_owner_all"
on public.ai_conversations for all
using (auth.uid() = user_id and exists (
  select 1 from public.projects p
  where p.id = ai_conversations.project_id
    and p.user_id = auth.uid()
))
with check (auth.uid() = user_id and exists (
  select 1 from public.projects p
  where p.id = ai_conversations.project_id
    and p.user_id = auth.uid()
));

create policy "messages_owner_all"
on public.ai_messages for all
using (
  exists (
    select 1
    from public.ai_conversations c
    where c.id = ai_messages.conversation_id
      and c.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from public.ai_conversations c
    where c.id = ai_messages.conversation_id
      and c.user_id = auth.uid()
  )
);

create policy "research_sources_owner_all"
on public.research_sources for all
using (
  exists (
    select 1 from public.projects p
    where p.id = research_sources.project_id
      and p.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.projects p
    where p.id = research_sources.project_id
      and p.user_id = auth.uid()
  )
);

create policy "milestones_owner_all"
on public.roadmap_milestones for all
using (
  exists (
    select 1 from public.projects p
    where p.id = roadmap_milestones.project_id
      and p.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.projects p
    where p.id = roadmap_milestones.project_id
      and p.user_id = auth.uid()
  )
);

create policy "tasks_owner_all"
on public.roadmap_tasks for all
using (
  exists (
    select 1
    from public.roadmap_milestones m
    join public.projects p on p.id = m.project_id
    where m.id = roadmap_tasks.milestone_id
      and p.user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from public.roadmap_milestones m
    join public.projects p on p.id = m.project_id
    where m.id = roadmap_tasks.milestone_id
      and p.user_id = auth.uid()
  )
);

-- Create a profile row when a new auth user is created.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    nullif(new.raw_user_meta_data ->> 'display_name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
