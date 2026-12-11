# Changelog — `VECTURE-NEXTCLOUD`

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.3] - 2026-12-11

### Fixed
- **Nginx Ambassador (`nginx:latest`) Healthcheck:** Updated `nextcloud-amb` healthcheck to `curl -fsS ... || wget -qO- ... || exit 1` so Debian-based `nginx:latest` (`curl`) and `nginx:alpine` (`wget`) both report `healthy`.

---

## [1.0.2] - 2026-12-11

### Fixed
- **PostgreSQL 18+ (`postgres:latest`) Volume Mount:** Changed `nextcloud-db` volume target in `docker-compose.yml` from `/var/lib/postgresql/data` to `/var/lib/postgresql` to support official PostgreSQL 18+ `pg_ctlcluster` versioned layout while preserving 16/17 compatibility.

---

## [1.0.1] - 2026-12-11

### Changed
- **Default `:latest` Image Policy:** Updated `.env.example` and documentation (`README.md`, `CLAUDE.md`, `CONTRIBUTING.md`, `SECURITY.md`, `THIRD-PARTY-NOTICES.md`) so `NC_IMAGE_TAG`, `NGINX_IMAGE_TAG`, `PG_IMAGE_TAG`, and `VALKEY_IMAGE_TAG` default to `latest` (overridable per environment in `.env`), keeping the repository current without version-only updates.

---

## [1.0.0] - 2026-12-11

### Added
- **Dual Edition Architecture (`std` / `iso`):** Implemented `COMPOSE_PROFILES` (`std` for Standalone `APM-S` with local PostgreSQL + Valkey; `iso` for Isolated `APM-C` delegating to CDV via `required: false` dependencies).
- **L7 + L4 Nginx Ambassador (`<org>-nxc-<mode>-amb`):** Encapsulates Nextcloud HTTP/WebDAV/WebSocket (`/push/`) ingress on `DTZ_NETWORK` and TCP `stream {}` proxying (`:5432`, `:6379`) in `iso` mode.
- **Deterministic One-Shot Init (`<org>-nxc-<mode>-ini`):** Executes installation and `scripts/init-nextcloud.sh` via `NEXTCLOUD_UPDATE=1` and `service_completed_successfully`, removing hardcoded startup timeouts.
- **Rclone VFS (`--vfs-cache-mode full`) Readiness & Self-Healing:** Added parent-directory `:rslave` bind mounting (`/mnt/rclone`), `.ncdata`/`.ocdata` mount-sentinel watchdogs on `app` and `wrk`, `NC_MAX_BODY_SIZE` WebDAV PUT cap, and local SSD `tempdirectory` & `nextcloud.log`.
- **ICG Standards & Documentation Suite:** Added `README.md`, `docs/USER_MANUAL.md`, `CLAUDE.md`, `.cursorrules`, `SECURITY.md`, `THIRD-PARTY-NOTICES.md`, `LICENSE`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, and `.github/PULL_REQUEST_TEMPLATE.md`.
