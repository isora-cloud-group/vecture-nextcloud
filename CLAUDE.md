# CLAUDE.md — `VECTURE-NEXTCLOUD` Guidelines & Architecture Directives

> **«Isolation by design, not by discipline»**

## Repository Overview
Production Docker Compose **Application Packaged Module (APM)** for **Nextcloud** (`nxc`) in the **Vecture** architecture (**Isora Cloud Group**). Supports **Standalone (`std` / `APM-S`)** and **Isolated (`iso` / `APM-C`)** modes behind an encapsulated **L7 + L4 Nginx Ambassador**, using **Valkey** for in-memory locking/sessions and **Rclone VFS** (`--vfs-cache-mode full`) storage tiering.

## Architectural Constraints (Strict Invariants)
1. **Zero Public Ports:** Never bind `0.0.0.0` or `::` in `docker-compose.yml`. Only `${ORG_NAME}-nxc-${NC_MODE}-amb` binds to `127.0.0.1:${NC_APP_PORT:-8080}:80`.
2. **Pre-Created External Networks:** `NC_INTERNAL_NETWORK` (`--internal`), `DTZ_NETWORK`, and `UOB_NETWORK` (`enable_icc=false`) are declared `external: true` and must never be auto-created by Compose. Only `nextcloud-amb` attaches to `DTZ_NETWORK`, and only `nextcloud-init`/`nextcloud-app` attach to `UOB_NETWORK`.
3. **ICG Naming Standard:** All containers and volume directories must follow `${ORG_NAME}-nxc-${NC_MODE}-<subcomponent>` (`amb`, `dbs-pgs`, `vlk`, `ini`, `app`, `wrk`, `push`).
4. **1:1 `.env.example` Parity & No Blind `env_file:`:** Every `${VAR}` referenced in `docker-compose.yml` must exist in `.env.example`. Never attach `env_file: .env` to containers.
5. **Image Tag Policy:** Both `docker-compose.yml` (`:${VAR:-latest}`) and `.env.example` (`*_IMAGE_TAG=latest`) default to `latest` so the repository stays current without version-bump commits; operators may override any tag in `.env` as needed.
6. **Secret & Script Hygiene:** Never pass passwords in CLI flags (`REDISCLI_AUTH` only), never commit `.env` or `volumes/`, keep `scripts/*.sh` with `LF` line endings (`set -euo pipefail`).
7. **Language Rule:** All code, configs, `.env.example`, `.gitignore`, and documentation must be written strictly in English.

## Validation Commands
```bash
# Validate Standalone (std)
NC_MODE=std COMPOSE_PROFILES=std NC_DOMAIN=test.local NC_DB_PASSWORD=x NC_VALKEY_PASSWORD=x NC_ADMIN_PASSWORD=x \
  docker compose --env-file .env.example config --quiet

# Validate Isolated (iso)
NC_MODE=iso COMPOSE_PROFILES=iso NC_DOMAIN=test.local NC_DB_PASSWORD=x NC_VALKEY_PASSWORD=x NC_ADMIN_PASSWORD=x \
  docker compose --env-file .env.example config --quiet
```

## Attribution & Legal
- **Umbrella Organization:** Isora Cloud Group ([https://isora.com.co](https://isora.com.co))
- **Architect & Designer:** Sandra Gabriela Puerto Torres (SGPT) ([https://sandrapuerto.com](https://sandrapuerto.com))
- **AI Engineering:** Google Antigravity AI
- **Contacts:** `contact@isora.com.co` | `security@isora.com.co`
- **License:** `Apache-2.0` (see `LICENSE` and `THIRD-PARTY-NOTICES.md`)
