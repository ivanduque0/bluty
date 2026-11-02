# ADR-0001: Use a monorepo

- **Status:** Accepted
- **Date:** 2026-10-07
- **Updated:** 2026-11-02 (the actual top-level folders)

## Context

The system has several components (backend, mobile app, firmware, infrastructure) that share contracts: MQTT topics and payloads, REST API shapes and event formats. The project is developed by a single engineer and is also a portfolio piece, so it must be easy to explore and run.

## Decision

Keep all components in a single repository: `backend/`, `mobile/`, `firmware/`, `infra/`, `docs/`.

- **Update, 2026-11-02:** as built, the top-level folders are `backend/`, `cms/`, `mobile/`, `firmware/`, `docker/` and `docs/`, plus `docker-compose.yml` and `docker-compose.local.yaml` at the root. There is no `infra/`: the local stack (database, MQTT broker) lives in `docker/` and the compose files, and the CMS has its own folder.

## Consequences

- ✅ A change to a shared contract (e.g. an event payload) can be made atomically across components in one pull request.
- ✅ One place for documentation, ADRs and `docker compose up`.
- ✅ Reviewers see the whole system in one repository.
- ❌ CI must be path-aware so a firmware change doesn't run backend tests (and vice versa).
- ❌ Mixed toolchains (Node, Flutter, ESP-IDF) in one repo; each folder keeps its own tooling.
