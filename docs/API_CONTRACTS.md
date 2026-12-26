# Owsal API Contracts

**Version:** 1.0  
**Transport:** Supabase client + Supabase Edge Functions

These are logical contracts. Some CRUD operations may use Supabase's generated Data API under RLS; external AI/search operations must use Edge Functions.

## 1. Projects

### Create project
`POST /functions/v1/projects-create` (or equivalent authenticated database insert)

Request:
```json
{
  "title": "Project title",
  "description": "Optional description",
  "entry_type": "found_problem"
}
```

Response:
```json
{
  "project": {
    "id": "uuid",
    "title": "Project title",
    "current_stage": "understand",
    "status": "active"
  }
}
```

### List projects
Authenticated query filtered by RLS. Return only the caller's projects.

## 2. AI response

`POST /functions/v1/ai-orchestrator`

Request:
```json
{
  "project_id": "uuid",
  "stage": "define",
  "message": "The problem I want to work on is..."
}
```

Response:
```json
{
  "status": "needs_review",
  "stage": "define",
  "output": {},
  "next_action": "review_output"
}
```

The server must:
- validate JWT;
- verify ownership;
- validate request body;
- enforce rate and size limits;
- call Gemini using a server-side secret;
- validate structured output;
- save the output version.

## 3. Research

`POST /functions/v1/research`

Request:
```json
{
  "project_id": "uuid",
  "query": "Existing approaches to the selected problem"
}
```

Response:
```json
{
  "sources": [
    {
      "title": "Real source title",
      "url": "https://example.org/real-page",
      "publisher": "Publisher",
      "published_at": null,
      "summary": "Short summary"
    }
  ]
}
```

The example URL above is illustrative only. Production responses must contain real provider-returned URLs.

## 4. Roadmap

`POST /functions/v1/generate-roadmap`

Request:
```json
{
  "project_id": "uuid",
  "selected_solution_output_id": "uuid"
}
```

Response:
```json
{
  "roadmap": {
    "goal": "Project goal",
    "milestones": [
      {
        "title": "Research",
        "tasks": [
          {
            "title": "Review existing solutions",
            "status": "not_started"
          }
        ]
      }
    ]
  }
}
```

## 5. Error response

```json
{
  "error": {
    "code": "RATE_LIMITED",
    "message": "Please wait before trying again."
  }
}
```

Allowed error codes:
- `UNAUTHENTICATED`
- `FORBIDDEN`
- `NOT_FOUND`
- `VALIDATION_ERROR`
- `RATE_LIMITED`
- `PROVIDER_UNAVAILABLE`
- `INTERNAL_ERROR`

Never expose raw stack traces, provider secrets, or private environment values.
