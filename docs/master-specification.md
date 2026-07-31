# CourseForge AI Master Specification

**Version:** 1.0  
**Status:** MVP Constitution  
**License:** MIT

## 1. Product Vision

CourseForge AI is an open-source application that converts a PowerPoint presentation and a prepared narration script into a narrated course video.

The product is intended for educators, churches, trainers, presenters, and content creators who already have teaching material and want to produce a polished video without manually recording, timing, and editing every slide.

The core workflow is:

```text
PowerPoint + Script
        ↓
Slide extraction and script mapping
        ↓
Optional speaking-rhythm formatting
        ↓
Text-to-speech generation
        ↓
Subtitle generation
        ↓
Slide and audio synchronization
        ↓
MP4 video export
```

CourseForge AI must prioritize simplicity, repeatability, local control, transparent processing, and replaceable service providers.

## 2. MVP Goals

The first production-ready release must allow a user to:

1. Create a local video project.
2. Upload or select a `.pptx` presentation.
3. import a prepared narration script.
4. Associate narration text with individual slides.
5. Optionally add punctuation, paragraph breaks, and pause markers without changing any words.
6. Generate narration through a text-to-speech provider.
7. Generate SRT and VTT subtitle files.
8. render slides, narration, and optional subtitles into an MP4 file.
9. Preview project status and recover from a failed step.
10. Regenerate one slide or one audio segment without rebuilding the entire project.

## 3. Non-Goals for Version 1

Version 1 must not include:

- Multi-tenant workspaces.
- User roles or enterprise authorization.
- Billing or subscriptions.
- Learning-management-system features.
- Course assessments, grading, enrollment, or learner analytics.
- Real-time collaboration.
- Autonomous rewriting of source content.
- Voice cloning.
- Mobile-native applications.
- Kubernetes deployment.
- Automatic YouTube publishing as a required feature.

These capabilities may be added later only after the core local generation pipeline is stable.

## 4. Product Principles

1. **Do not alter source meaning.** Script rhythm formatting may change punctuation, spacing, and line breaks only.
2. **One module, one responsibility.** Parsing, narration, subtitles, rendering, and orchestration remain separate.
3. **Providers are replaceable.** TTS and AI providers must be accessed through owned interfaces.
4. **Every step is repeatable.** Intermediate artifacts must be stored so failed steps can be retried independently.
5. **The project directory is the source of truth.** Conversation history must never be required to rebuild a video.
6. **Local-first MVP.** The application must run through Docker Compose on a developer workstation.
7. **No hidden automation.** Every generated artifact and processing step must be visible in project metadata and logs.

## 5. Recommended Technology Stack

### Frontend

- Next.js
- React
- TypeScript
- Tailwind CSS

### Backend

- Python 3.12
- FastAPI
- Pydantic
- SQLAlchemy
- SQLite for MVP metadata

### Media and Document Processing

- LibreOffice headless mode for PowerPoint-to-PDF conversion
- PDF rendering tools for slide-image extraction
- `python-pptx` for notes and presentation metadata
- FFmpeg and FFprobe for media rendering and duration inspection

### AI and Speech

- OpenAI API through an owned provider adapter
- OpenAI TTS as the first TTS implementation

### Deployment and Quality

- Docker Compose
- Pytest
- Ruff
- MyPy
- ESLint
- Prettier
- GitHub Actions

Redis, Celery, PostgreSQL, and cloud storage are deferred until the local MVP requires them.

## 6. System Architecture

CourseForge AI must begin as a modular monolith with two deployable applications:

```text
Web Client
    ↓ REST
FastAPI Backend
    ↓
Application Services
    ↓
Project Storage + Media Tools + Provider Adapters
```

The backend owns all file processing and workflow execution. The frontend must never call FFmpeg, LibreOffice, or external providers directly.

Long-running jobs may initially run through a controlled background-process abstraction inside the backend. The abstraction must allow a future queue implementation without changing module contracts.

## 7. Core Domain Model

### Project

A project represents one video-generation workspace.

Required fields:

- `id`
- `name`
- `status`
- `created_at`
- `updated_at`
- `source_pptx_path`
- `output_directory`
- `settings`

### Slide

A slide represents one ordered presentation frame.

Required fields:

- `id`
- `project_id`
- `index`
- `image_path`
- `speaker_notes`
- `script_text`
- `formatted_script_text`
- `audio_path`
- `audio_duration_ms`
- `status`

### RenderJob

A render job represents one execution of a project step.

Required fields:

- `id`
- `project_id`
- `job_type`
- `status`
- `progress`
- `started_at`
- `completed_at`
- `error_code`
- `error_message`

## 8. Module Interfaces

### 8.1 Project Service

Responsibilities:

- Create, load, update, and delete local projects.
- Manage project directories and metadata.
- Track project and slide status.
- Expose project settings.

Public interface:

```python
class ProjectService(Protocol):
    def create_project(self, request: CreateProjectRequest) -> Project: ...
    def get_project(self, project_id: str) -> Project: ...
    def update_project(self, project_id: str, request: UpdateProjectRequest) -> Project: ...
    def delete_project(self, project_id: str) -> None: ...
```

### 8.2 Presentation Service

Responsibilities:

- Validate `.pptx` input.
- Extract slide order and speaker notes.
- Convert each slide into a stable PNG image.
- Store presentation metadata.

Public interface:

```python
class PresentationService(Protocol):
    def import_presentation(self, project_id: str, pptx_path: Path) -> PresentationImportResult: ...
```

The module must not generate narration or video.

### 8.3 Script Service

Responsibilities:

- Import plain text, Markdown, JSON, or speaker notes.
- Map script sections to slide indexes.
- Validate missing or duplicated mappings.
- Format speaking rhythm without changing words.

Public interface:

```python
class ScriptService(Protocol):
    def import_script(self, project_id: str, request: ScriptImportRequest) -> ScriptImportResult: ...
    def format_for_speech(self, text: str, settings: SpeechFormattingSettings) -> str: ...
```

The formatter may change only punctuation, whitespace, line breaks, and supported pause markers.

### 8.4 TTS Provider

Responsibilities:

- Convert one script segment into one audio file.
- Return provider metadata and measured duration.
- Support retries and deterministic output paths.

Public interface:

```python
class TTSProvider(Protocol):
    def synthesize(self, request: TTSRequest) -> TTSResult: ...
```

`TTSRequest` must include text, voice, model, language, output format, speed, and destination path.

The OpenAI implementation must remain inside an adapter package. OpenAI SDK types must not escape the adapter.

### 8.5 Subtitle Service

Responsibilities:

- Generate SRT and VTT files.
- Use per-slide timing in MVP.
- Support future word-level timing without changing the public interface.

Public interface:

```python
class SubtitleService(Protocol):
    def generate(self, request: SubtitleRequest) -> SubtitleResult: ...
```

### 8.6 Video Renderer

Responsibilities:

- Create one video segment per slide.
- Match each segment duration to its narration audio.
- Concatenate segments in slide order.
- Add audio, transitions, and optional burned-in subtitles.
- Produce a standards-compliant MP4 file.

Public interface:

```python
class VideoRenderer(Protocol):
    def render(self, request: VideoRenderRequest) -> VideoRenderResult: ...
```

The initial renderer must use FFmpeg commands executed through a safe process wrapper. It must not use shell-string concatenation.

### 8.7 Workflow Engine

Responsibilities:

- Coordinate modules in the required order.
- Record progress and errors.
- Resume from completed artifacts.
- Regenerate one slide, one audio segment, subtitles, or the final video independently.

Public interface:

```python
class WorkflowEngine(Protocol):
    def run_project(self, project_id: str, options: WorkflowOptions) -> RenderJob: ...
    def run_step(self, project_id: str, step: WorkflowStep, target_id: str | None = None) -> RenderJob: ...
```

The workflow engine must orchestrate only. It must not contain presentation parsing, TTS, subtitle, or FFmpeg implementation logic.

## 9. Required Processing Pipeline

The default pipeline is:

1. Validate project inputs.
2. Import the presentation.
3. Render slide images.
4. Import and map the script.
5. Optionally format speaking rhythm.
6. Generate narration per slide.
7. Measure narration duration with FFprobe.
8. Generate subtitle timing.
9. Render per-slide video segments.
10. Concatenate segments.
11. Validate the final video.
12. Write final project metadata.

Each step must be idempotent. Existing valid artifacts should be reused unless the user requests regeneration or input checksums have changed.

## 10. File and Artifact Layout

Each project must use a predictable structure:

```text
projects/{project_id}/
├── project.json
├── source/
│   ├── presentation.pptx
│   └── script.md
├── slides/
│   ├── slide-0001.png
│   └── slide-0002.png
├── audio/
│   ├── slide-0001.mp3
│   └── slide-0002.mp3
├── subtitles/
│   ├── course.srt
│   └── course.vtt
├── segments/
│   ├── slide-0001.mp4
│   └── slide-0002.mp4
├── output/
│   └── course.mp4
└── logs/
    └── jobs.jsonl
```

Generated files must use stable names based on slide order, not titles supplied by users.

## 11. REST API Boundaries

All endpoints must be rooted at `/api/v1`.

Minimum API:

```text
POST   /api/v1/projects
GET    /api/v1/projects
GET    /api/v1/projects/{projectId}
DELETE /api/v1/projects/{projectId}
POST   /api/v1/projects/{projectId}/presentation
POST   /api/v1/projects/{projectId}/script
PATCH  /api/v1/projects/{projectId}/slides/{slideId}
POST   /api/v1/projects/{projectId}/generate
POST   /api/v1/projects/{projectId}/slides/{slideId}/generate-audio
POST   /api/v1/projects/{projectId}/render
GET    /api/v1/projects/{projectId}/jobs/{jobId}
GET    /api/v1/projects/{projectId}/artifacts
```

Errors must use `application/problem+json`. Long-running operations must return `202 Accepted` and a job identifier.

## 12. Frontend MVP

The frontend must provide:

1. Project list.
2. New-project form.
3. Presentation upload.
4. Script import and slide mapping.
5. Slide-by-slide preview.
6. TTS model, voice, speed, and format settings.
7. Generate and regenerate controls.
8. Job progress and error display.
9. Final video preview and download.

The MVP does not require authentication.

## 13. Coding Standards

### General

- Implement only the requested module in each Codex session.
- Do not refactor unrelated code.
- Do not introduce infrastructure before it is needed.
- Prefer explicit, typed interfaces over framework magic.
- Avoid generic modules named `utils`, `helpers`, or `common`.
- Configuration and secrets must come from validated environment settings.
- Public interfaces require docstrings and type annotations.

### Python

- Python 3.12.
- Ruff formatting and linting.
- MyPy strict mode where practical.
- Pytest for tests.
- Path handling through `pathlib.Path`.
- External commands through argument arrays, never interpolated shell strings.

### TypeScript

- TypeScript strict mode.
- ESLint and Prettier.
- Feature-oriented frontend structure.
- API calls isolated in a typed client.
- Loading, empty, error, and retry states are required.

### Error Handling

- Never use a bare `except`.
- Preserve the original exception as the cause.
- Translate internal errors at API boundaries.
- Return user-safe error messages with actionable recovery guidance.
- Never expose API keys, provider payloads, command strings containing secrets, or stack traces through the API.

## 14. Testing Requirements

Every module must include unit tests before integration.

Required test categories:

- Presentation parsing and ordering.
- Speaker-note extraction.
- Script-to-slide mapping.
- Proof that rhythm formatting does not change words.
- TTS adapter behavior using fakes.
- Subtitle timestamp generation.
- FFmpeg command construction.
- Workflow resume and retry behavior.
- REST contract tests.
- One end-to-end test using a small sample presentation and fake TTS audio.

Live OpenAI API tests must be opt-in and excluded from the default CI workflow.

## 15. Repository Structure

```text
courseforge-ai/
├── backend/
│   ├── src/courseforge/
│   │   ├── api/
│   │   ├── domain/
│   │   ├── application/
│   │   ├── modules/
│   │   │   ├── projects/
│   │   │   ├── presentations/
│   │   │   ├── scripts/
│   │   │   ├── tts/
│   │   │   ├── subtitles/
│   │   │   ├── video/
│   │   │   └── workflows/
│   │   ├── infrastructure/
│   │   └── main.py
│   └── tests/
├── frontend/
│   ├── src/
│   │   ├── app/
│   │   ├── features/
│   │   ├── components/
│   │   └── api/
│   └── tests/
├── docs/
│   ├── master-specification.md
│   ├── architecture-decisions.md
│   └── module-contracts/
├── examples/
├── scripts/
├── docker/
├── .github/workflows/
├── docker-compose.yml
├── README.md
├── CONTRIBUTING.md
├── CHANGELOG.md
└── LICENSE
```

## 16. Implementation Sequence

Codex sessions must implement the system in this order:

1. Repository and documentation.
2. Backend skeleton and health endpoint.
3. Project service and local storage.
4. Presentation service.
5. Script service.
6. TTS provider interface and fake provider.
7. OpenAI TTS adapter.
8. Subtitle service.
9. FFmpeg process wrapper.
10. Video renderer.
11. Workflow engine.
12. REST endpoints.
13. Frontend skeleton.
14. Frontend integration.
15. Docker Compose.
16. CI workflow.
17. End-to-end example.
18. Release documentation.

A session must not implement a later module unless explicitly instructed.

## 17. Definition of Done

A module is complete only when:

- Its public interface is documented.
- Its implementation respects module boundaries.
- Unit tests pass.
- Static analysis passes.
- No live external provider is required for the default test suite.
- Errors include actionable context.
- Generated artifacts use stable paths.
- Relevant documentation is updated.
- The change can be committed independently.

The MVP is complete when a clean checkout can run one command, process the maintained example project with a fake or configured TTS provider, and produce a valid MP4 file with synchronized slides, narration, and subtitles.

## 18. Codex Session Rules

Every Codex task must begin with these instructions:

```text
Read docs/master-specification.md.
Read only the files required for this task.
Implement exactly one requested module or integration boundary.
Do not implement future modules.
Do not refactor unrelated code.
Preserve existing public interfaces unless the task explicitly changes them.
Use fakes for external providers in the default test suite.
Run the smallest relevant test and lint commands before broader checks.
Update only documentation affected by this change.
End with: files changed, tests run, assumptions, risks, and next recommended task.
```

This specification takes precedence over generated plans, previous Codex conversation history, and undocumented implementation assumptions.
