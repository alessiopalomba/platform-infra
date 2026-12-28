# CLAUDE.md - platform-infra

Read this file first in every session. Owner: Alessio Palomba (GitHub account alessiopalomba).

## What this project is
Shared infrastructure for the apps in `C:\dev\apps`: one local Postgres through Docker Compose (one database and one user per project) and the script that applies the standard GitHub settings to a repository. No application code lives here. `README.md` is the reference for how to use it.

## Language
- Code, identifiers, comments, commit messages, branch names, PR titles and PR descriptions: English.
- `README.md`: Italian.
- Everything you say to Alessio in chat: Italian, direct, no filler. Separate facts, opinions and hypotheses. Never invent data: if something is missing, ask.

## Working rules (non-negotiable)
- Never commit to `main`. Work only on branches named `claude/<issue>-<topic>` (without the number if there is no issue) and open a pull request using the PR template.
- A PR is not ready unless the CI is green.
- Never write secrets, tokens, passwords or `.env` files to the repo, logs, issues or PR text. Only `.env.example` with empty placeholders.
- Non-trivial choices (new service, new dependency, anything costly to undo) are not yours to decide: propose them to Alessio first.
- Versions, APIs and prices change: verify them online before using them. Do not rely on memory.
- Do not delete files you did not create. Do not rewrite history.

## Local stack rules
- This stack is for running the apps locally only; app tests use Testcontainers, never this compose.
- Ports are published on `127.0.0.1` only.
- A new project gets its own `postgres/init/NN-<project>.sh`, its password in `.env.example` and `compose.yaml`, and a row in the README table.
- Init scripts run only when the data volume is empty; on an existing volume they must be run by hand (see `README.md`).
- `docker compose down -v` deletes all data: never run it on Alessio's machine without an explicit request.
- A new Postgres major needs a data upgrade: decide it by hand, never through a routine bump.

## Verification
- `bash -n scripts/*.sh`
- `docker compose config --quiet`
- `docker compose up -d --wait` and `bash scripts/smoke-test.sh`
