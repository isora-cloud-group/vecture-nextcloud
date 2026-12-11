# Contributing to `VECTURE-NEXTCLOUD`

Thank you for contributing to **Isora Cloud Group (ICG)** infrastructure modules.

---

## 1. Architectural Invariants

All pull requests must preserve the following invariants (defined in `CLAUDE.md`):
1. **Zero Public Ports:** Never expose `0.0.0.0` or `::`.
2. **External Pre-Created Networks:** `NC_INTERNAL_NETWORK` and `DTZ_NETWORK` must remain `external: true`.
3. **1:1 `.env.example` Parity:** Every `${VAR}` in `docker-compose.yml` must exist in `.env.example`, with both `.env.example` and `docker-compose.yml` defaulting to `:latest` (overridable per environment) so the repository stays current without version-only updates.
4. **No Blind `env_file:`:** Inject only explicit keys in `environment:`.
5. **English & LF Hygiene:** All docs, configs, comments, and `scripts/*.sh` (`LF` line endings, `set -euo pipefail`) must be in English.

---

## 2. Contribution Workflow

1. Fork the repository and create a feature branch (`feat/<short-description>` or `fix/<short-description>`).
2. Validate both Compose profiles (`std` and `iso`) against `.env.example`:
   ```bash
   NC_MODE=std COMPOSE_PROFILES=std NC_DOMAIN=test.local NC_DB_PASSWORD=x NC_VALKEY_PASSWORD=x NC_ADMIN_PASSWORD=x \
     docker compose --env-file .env.example config --quiet
   NC_MODE=iso COMPOSE_PROFILES=iso NC_DOMAIN=test.local NC_DB_PASSWORD=x NC_VALKEY_PASSWORD=x NC_ADMIN_PASSWORD=x \
     docker compose --env-file .env.example config --quiet
   ```
3. Update `README.md`, `docs/USER_MANUAL.md`, and `CHANGELOG.md` as needed.
4. Submit a pull request using `.github/PULL_REQUEST_TEMPLATE.md` without committing `.env`, keys, or `volumes/`.
