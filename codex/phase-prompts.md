# CourseForge AI Codex Phase Prompts

Each section is an independent Codex task. `scripts/start-phase.sh` extracts only the requested section.

## 01-spec-review

Read `AGENTS.md` and `docs/master-specification.md`.
Review the specification only for internal contradictions, missing MVP module boundaries, or requirements that would block implementation.
Do not write application code. Do not expand scope. Make the smallest necessary documentation corrections. If no correction is required, make no changes and report that it is implementation-ready.

## 02-backend-skeleton

Read `AGENTS.md` and the architecture, coding standards, testing, and repository sections of `docs/master-specification.md`.
Implement only the backend skeleton: Python 3.12 project metadata, `src/courseforge` package layout, validated settings, structured logging, FastAPI application factory, `/health` endpoint, and minimal tests. Add a backend Dockerfile only if needed to test the skeleton. No domain services, database models, media processing, provider integrations, or frontend code.

## 03-project-service

Read `AGENTS.md` and only the Project domain, Project Service, artifact layout, and testing sections of `docs/master-specification.md`.
Implement only the Project Service and local project storage. Include typed domain models, create/get/update/delete operations, stable project-directory creation, metadata persistence, validation, error types, and deterministic tests. Use SQLite only if the existing skeleton already establishes it; otherwise prefer the simplest spec-compliant persistence boundary. Do not implement presentation, script, TTS, subtitle, video, workflow, REST endpoints, or frontend features.

## 04-presentation-service

Read `AGENTS.md` and only the Presentation Service, artifact layout, and relevant testing sections of `docs/master-specification.md`.
Implement only presentation import: validate PPTX input, copy it into the project, extract slide order and speaker notes with `python-pptx`, convert slides through LibreOffice headless PDF export and deterministic PDF-to-PNG rendering, persist slide metadata, and add unit/integration tests with fakes where external binaries are involved. Use safe argument arrays and timeouts. Do not implement scripts, TTS, subtitles, video rendering, workflows, REST, or frontend.

## 05-script-service

Read `AGENTS.md` and only the Script Service, Slide model, and testing sections of `docs/master-specification.md`.
Implement only script import, parsing, slide mapping, validation, and speech-rhythm formatting. Support the minimum useful MVP formats from the spec. Prove with tests that formatting changes only punctuation, whitespace, line breaks, and supported pause markers—not words or their order. Do not call an AI provider in this module. Do not implement TTS, subtitles, video, workflows, REST, or frontend.

## 06-tts-contract-fake

Read `AGENTS.md` and only the TTS Provider and testing sections of `docs/master-specification.md`.
Implement only the provider-neutral TTS request/result contracts, error taxonomy, provider protocol, and deterministic fake TTS provider suitable for tests and the future end-to-end fixture. The fake must create a valid small audio file without network access and return measured metadata. Do not add the OpenAI SDK yet. Do not implement subtitles, video, workflow, REST, or frontend.

## 07-openai-tts-adapter

Read `AGENTS.md` and only the TTS Provider, configuration, error-handling, and testing sections of `docs/master-specification.md`.
Implement only the OpenAI TTS adapter behind the existing provider contract. Keep OpenAI SDK types inside the adapter. Support model, voice, text, language, speed, output format, destination path, timeout, bounded retry behavior, and safe errors. Add deterministic unit tests using mocks/fakes; live API tests must be opt-in and excluded from default checks. Add `.env.example` entries without secrets. Do not modify unrelated modules.

## 08-subtitle-service

Read `AGENTS.md` and only the Subtitle Service and testing sections of `docs/master-specification.md`.
Implement only per-slide timing generation for valid SRT and VTT output. Accept typed slide text and durations, preserve slide order, handle empty narration deliberately, validate monotonic timestamps, use stable output paths, and add deterministic tests. Keep the interface extensible for future word-level timing without implementing it. Do not implement FFmpeg, video, workflow, REST, or frontend.

## 09-ffmpeg-wrapper

Read `AGENTS.md` and only the media-processing, Video Renderer safety, error-handling, and testing sections of `docs/master-specification.md`.
Implement only a safe FFmpeg/FFprobe process abstraction. Use argument arrays, no shell strings, explicit timeouts, captured bounded stderr, executable discovery, version/availability checks, duration probing, typed results, and deterministic command-construction tests. Do not yet implement slide segments or final rendering.

## 10-video-renderer

Read `AGENTS.md` and only the Video Renderer, pipeline, artifact layout, and testing sections of `docs/master-specification.md`.
Implement only the video renderer using the existing FFmpeg wrapper: render one standards-compliant MP4 segment per slide matched to audio duration, optionally burn subtitles when requested, concatenate segments in order, validate the final file, and reuse valid artifacts where possible. Add deterministic unit tests plus narrowly scoped integration tests that skip when FFmpeg is unavailable. Do not implement workflow, REST, or frontend.

## 11-workflow-engine

Read `AGENTS.md` and only the Workflow Engine, processing pipeline, idempotency, RenderJob, and testing sections of `docs/master-specification.md`.
Implement only orchestration across existing module interfaces. Record job progress and errors, detect valid existing artifacts, resume after failure, support whole-project execution and targeted regeneration, and keep implementation logic out of the orchestrator. Use dependency injection and fakes in tests. Do not add a distributed queue, Redis, Celery, REST endpoints, or frontend.

## 12-rest-api

Read `AGENTS.md` and only the REST API, domain models, module interfaces, and error-handling sections of `docs/master-specification.md`.
Implement only `/api/v1` endpoints required by the specification, backed by existing application services. Keep controllers thin, validate uploads and identifiers, return `202` plus job IDs for long operations, use `application/problem+json`, and add REST contract tests. Do not implement authentication, billing, cloud storage, or frontend code.

## 13-frontend-skeleton

Read `AGENTS.md` and only the Frontend MVP, REST boundaries, TypeScript standards, and repository sections of `docs/master-specification.md`.
Implement only a Next.js TypeScript strict-mode frontend skeleton with Tailwind, accessible layout/navigation, project-list route, new-project route, project-detail route placeholders, typed API client boundary, and loading/empty/error components. Do not connect real workflows yet. Do not modify backend code.

## 14-frontend-integration

Read `AGENTS.md` and only the Frontend MVP and REST sections of `docs/master-specification.md`.
Connect the existing frontend to the existing backend API. Implement project creation/list/detail, presentation upload, script import and slide mapping, slide preview/editing, TTS settings, generation/regeneration actions, job progress/error polling, artifact listing, and final video preview/download. Preserve accessible loading, empty, error, retry, and partial-progress states. Do not expand scope or alter backend contracts unless a demonstrated contract defect requires the smallest compatible fix with tests.

## 15-docker-compose

Read `AGENTS.md` and only the local-first deployment and technology-stack sections of `docs/master-specification.md`.
Implement only local Docker Compose deployment for frontend and backend with required FFmpeg, FFprobe, LibreOffice, and PDF-rendering dependencies, persistent project storage, health checks, environment examples, and documented commands. Do not add Redis, Celery, PostgreSQL, Kubernetes, or cloud services. Add a compose validation or smoke check.

## 16-github-actions

Read `AGENTS.md` and only the quality, testing, and deployment requirements of `docs/master-specification.md`.
Implement only GitHub Actions CI for backend formatting/linting/type checks/tests, frontend lint/type checks/tests/build, Docker/Compose validation, and the deterministic smoke test where practical. Use dependency caching and least-privilege permissions. Do not add deployment or release automation.

## 17-e2e-smoke

Read `AGENTS.md` and only the required pipeline, artifact layout, fake TTS, and testing sections of `docs/master-specification.md`.
Implement only one deterministic end-to-end smoke fixture using a tiny sample presentation, mapped script, fake TTS audio, subtitles, and FFmpeg rendering. It must run without OpenAI credentials and verify final artifacts and resumability. Keep fixtures small and repository-safe. Fix only defects directly exposed by this test, with regression coverage.

## 18-release-readiness

Read `AGENTS.md` and all of `docs/master-specification.md`.
Perform an MVP release-readiness pass without adding features. Run all checks; fix only specification violations, broken tests, unsafe defaults, missing setup documentation, inconsistent environment examples, or failures in the documented local workflow. Complete README, CONTRIBUTING, CHANGELOG, architecture overview, setup instructions, troubleshooting, privacy/security notes, and an explicit list of deferred non-goals. Do not redesign architecture or expand scope.
