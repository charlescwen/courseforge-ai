# CourseForge AI Codex Rules

1. Read `docs/master-specification.md` before making architectural or public-interface decisions.
2. Read only files needed for the assigned module.
3. Implement only the module named in the current phase prompt.
4. Do not implement future modules, refactor unrelated code, or expand MVP scope.
5. Do not add authentication, billing, multi-tenancy, Redis, Celery, PostgreSQL, Kubernetes, cloud storage, or required YouTube publishing.
6. Preserve public interfaces unless the prompt explicitly authorizes a change.
7. Keep vendor SDK types inside adapters.
8. Add deterministic tests; live OpenAI tests must remain opt-in.
9. Update only documentation directly affected by the change.
10. End with a concise summary covering files changed, tests run, assumptions, and the next task.
