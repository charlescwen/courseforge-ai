# Codex Module-by-Module Build Workflow

This workflow minimizes Codex token usage by using one fresh `codex exec` session per module. The repository and `docs/master-specification.md` are the source of truth; conversation history is not reused.

## One-time setup on macOS

```bash
xcode-select --install 2>/dev/null || true
command -v brew >/dev/null 2>&1 || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew update
brew install git gh node python@3.12 ffmpeg
brew install --cask libreoffice
npm install -g @openai/codex

gh auth status || gh auth login
codex login status || codex login
```

Clone and prepare the repository:

```bash
mkdir -p "$HOME/Developer"
cd "$HOME/Developer"

git clone https://github.com/charlescwen/courseforge-ai.git
cd courseforge-ai

git switch main
git pull --ff-only
chmod +x scripts/*.sh

export CODEX_MODEL="gpt-5.6-sol"
```

## Standard phase cycle

Start a clean phase branch and a fresh Codex session:

```bash
bash scripts/start-phase.sh PHASE_NAME REASONING_EFFORT
```

Review before committing:

```bash
git status --short
git diff --stat
git diff
cat codex-last-message.txt
```

Run checks, commit, push, and open a draft pull request:

```bash
bash scripts/finish-phase.sh PHASE_NAME "Commit message"
```

After reviewing the draft pull request:

```bash
gh pr ready "codex/PHASE_NAME"
gh pr merge "codex/PHASE_NAME" --squash --delete-branch
git switch main
git pull --ff-only
```

Never begin the next phase until the previous phase is merged into `main`.

## Build order

Run these phases in order.

### 01 — Specification review

```bash
bash scripts/start-phase.sh 01-spec-review low
git diff
bash scripts/finish-phase.sh 01-spec-review "Validate focused MVP specification"
```

### 02 — Backend skeleton

```bash
bash scripts/start-phase.sh 02-backend-skeleton low
git diff
bash scripts/finish-phase.sh 02-backend-skeleton "Build backend skeleton and health endpoint"
```

### 03 — Project service

```bash
bash scripts/start-phase.sh 03-project-service low
git diff
bash scripts/finish-phase.sh 03-project-service "Implement project service and local storage"
```

### 04 — Presentation service

```bash
bash scripts/start-phase.sh 04-presentation-service medium
git diff
bash scripts/finish-phase.sh 04-presentation-service "Implement presentation import and slide extraction"
```

### 05 — Script service

```bash
bash scripts/start-phase.sh 05-script-service medium
git diff
bash scripts/finish-phase.sh 05-script-service "Implement script mapping and speech formatting"
```

### 06 — TTS contract and fake provider

```bash
bash scripts/start-phase.sh 06-tts-contract-fake low
git diff
bash scripts/finish-phase.sh 06-tts-contract-fake "Add TTS contract and deterministic fake provider"
```

### 07 — OpenAI TTS adapter

```bash
bash scripts/start-phase.sh 07-openai-tts-adapter medium
git diff
bash scripts/finish-phase.sh 07-openai-tts-adapter "Implement OpenAI TTS adapter"
```

### 08 — Subtitle service

```bash
bash scripts/start-phase.sh 08-subtitle-service low
git diff
bash scripts/finish-phase.sh 08-subtitle-service "Implement SRT and VTT subtitle generation"
```

### 09 — FFmpeg wrapper

```bash
bash scripts/start-phase.sh 09-ffmpeg-wrapper medium
git diff
bash scripts/finish-phase.sh 09-ffmpeg-wrapper "Implement safe FFmpeg and FFprobe wrapper"
```

### 10 — Video renderer

```bash
bash scripts/start-phase.sh 10-video-renderer medium
git diff
bash scripts/finish-phase.sh 10-video-renderer "Implement per-slide and final video rendering"
```

### 11 — Workflow engine

```bash
bash scripts/start-phase.sh 11-workflow-engine medium
git diff
bash scripts/finish-phase.sh 11-workflow-engine "Implement resumable workflow orchestration"
```

### 12 — REST API

```bash
bash scripts/start-phase.sh 12-rest-api medium
git diff
bash scripts/finish-phase.sh 12-rest-api "Expose CourseForge REST API"
```

### 13 — Frontend skeleton

```bash
bash scripts/start-phase.sh 13-frontend-skeleton low
git diff
bash scripts/finish-phase.sh 13-frontend-skeleton "Build frontend skeleton"
```

### 14 — Frontend integration

```bash
bash scripts/start-phase.sh 14-frontend-integration medium
git diff
bash scripts/finish-phase.sh 14-frontend-integration "Integrate frontend with backend API"
```

### 15 — Docker Compose

```bash
bash scripts/start-phase.sh 15-docker-compose medium
git diff
bash scripts/finish-phase.sh 15-docker-compose "Add local Docker Compose deployment"
```

### 16 — GitHub Actions

```bash
bash scripts/start-phase.sh 16-github-actions medium
git diff
bash scripts/finish-phase.sh 16-github-actions "Add continuous integration workflow"
```

### 17 — End-to-end smoke test

```bash
bash scripts/start-phase.sh 17-e2e-smoke medium
git diff
bash scripts/finish-phase.sh 17-e2e-smoke "Add deterministic end-to-end smoke test"
```

### 18 — Release readiness

```bash
bash scripts/start-phase.sh 18-release-readiness medium
git diff
bash scripts/finish-phase.sh 18-release-readiness "Prepare CourseForge AI MVP release"
```

## Token controls

- Use `low` reasoning for scaffolding and isolated modules.
- Use `medium` only for integration-heavy phases.
- Do not resume old Codex conversations.
- Keep each phase on its own branch and pull request.
- Do not paste the full specification into prompts; prompts reference repository sections.
- Stop Codex when it begins editing unrelated modules.
- Commit generated interfaces before dependent modules are implemented.
