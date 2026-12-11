<div align="center">

# VECTURE-NEXTCLOUD · Hardened Multi-Tenant Nextcloud APM
### Standalone (`APM-S`) & Isolated (`APM-C`) Editions with L7/L4 Nginx Ambassador (`v1.0.1`)

[![Umbrella Organization](https://img.shields.io/badge/Umbrella%20Org-Isora%20Cloud%20Group-0ea5e9?style=for-the-badge&logo=cloud&logoColor=white)](https://isora.com.co)
[![Architect & Designer](https://img.shields.io/badge/Architect%20%26%20Designer-Sandra%20Gabriela%20Puerto%20Torres%20(SGPT)-f59e0b?style=for-the-badge&logo=shield&logoColor=white)](https://www.linkedin.com/in/sandra-puerto/)
[![Implementation](https://img.shields.io/badge/Implementation-Google%20Antigravity%20AI-6366f1?style=for-the-badge&logo=google&logoColor=white)](#attribution--license)
[![Security](https://img.shields.io/badge/Security-Hardened%20Baseline-10b981?style=for-the-badge)](SECURITY.md)
[![License](https://img.shields.io/badge/License-Apache--2.0-blue.svg?style=for-the-badge)](LICENSE)

> **«Isolation by design, not by discipline»**
>
> 📖 **[User Manual & Step-by-Step Deployment](docs/USER_MANUAL.md)** · 🔒 **[Security Policy](SECURITY.md)** · 📜 **[Third-Party Notices](THIRD-PARTY-NOTICES.md)**

</div>

---

## 1. Overview

`VECTURE-NEXTCLOUD` is a production-hardened **Application Packaged Module (APM)** for **Nextcloud** (`nxc`) in the **Vecture** architecture under **Isora Cloud Group (ICG)**, designed for multi-tenant deployments with strict network namespace isolation, **Valkey** in-memory locking, **L7 + L4 Nginx Ambassador** encapsulation, and **Rclone VFS (`--vfs-cache-mode full`)** storage tiering.

### Core Architectural Principles
- **Zero Public Ports:** Only the Nginx Ambassador (`<org>-nxc-<mode>-amb`) binds to loopback `127.0.0.1:${NC_APP_PORT}` (never `0.0.0.0` or `::`).
- **Pre-Created External Networks:** `NC_INTERNAL_NETWORK` (`--internal`, zero WAN egress), `DTZ_NETWORK` (Domain Trust Zone, ambassador only), and `UOB_NETWORK` (Unified Outbound Bus with `enable_icc=false`, `ini` & `app` only) are declared `external: true` and must be pre-created manually by the operator.
- **L7 + L4 Ambassador Encapsulation:** Only `<org>-nxc-<mode>-amb` attaches to `DTZ_NETWORK`. In `iso` mode, `stream {}` proxies TCP `:5432` and `:6379` to the external Core Data Vault (CDV) so internal workloads never touch `DTZ_NETWORK`.
- **Deterministic One-Shot Initialization:** `<org>-nxc-<mode>-ini` (`NEXTCLOUD_UPDATE=1`, `restart: "no"`) completes installation and `scripts/init-nextcloud.sh` before `app`, `wrk`, and `push` start (`condition: service_completed_successfully`), eliminating hardcoded healthcheck timeouts.
- **Rclone FUSE Self-Healing:** Parent-directory bind mounting (`/mnt/rclone` + `:rslave` propagation), local SSD `tempdirectory` & `nextcloud.log`, Valkey transactional file locking, and `.ncdata`/`.ocdata` sentinel watchdogs prevent empty-directory corruption and recover automatically from FUSE disconnects.
- **1:1 `.env.example` Parity (`:latest` Default):** Every `${VAR}` interpolated in `docker-compose.yml` exists in `.env.example`, with both Compose placeholders (`:${VAR:-latest}`) and `.env.example` defaulting to `latest` (overridable per environment) so the repository stays current without version-only updates.

---

## 2. Architecture

```mermaid
flowchart TB
    DTZ["DTZ_NETWORK (External, Pre-Created)"]
    AMB["<org>-nxc-<mode>-amb (Nginx L7 + L4 Stream)<br/>127.0.0.1:NC_APP_PORT -> :80"]
    INT["NC_INTERNAL_NETWORK (--internal, No WAN)"]
    INI["<org>-nxc-<mode>-ini (One-Shot Init)"]
    APP["<org>-nxc-<mode>-app (Nextcloud Apache)"]
    WRK["<org>-nxc-<mode>-wrk (Cron Sidecar)"]
    PSH["<org>-nxc-<mode>-push (Notify Push :7867)"]
    DBS["<org>-nxc-std-dbs-pgs (PostgreSQL, std only)"]
    VLK["<org>-nxc-std-vlk (Valkey, std only)"]
    CDV["External CDV (iso mode via L4 Stream)"]

    DTZ -->|"L7 HTTP/WS"| AMB
    AMB -->|"L4 :5432 / :6379"| CDV
    AMB --- INT
    INT --- INI
    INT --- APP
    INT --- WRK
    INT --- PSH
    INT --- DBS
    INT --- VLK
```

---

## 3. Edition Matrix (`NC_MODE` / `COMPOSE_PROFILES`)

| Edition | `NC_MODE` & `COMPOSE_PROFILES` | Containers Deployed | Persistence & Cache Target |
|---|---|---|---|
| **Standalone (`APM-S`)** | `std` | `amb`, `dbs-pgs`, `vlk`, `ini`, `app`, `wrk`, `push` | Local PostgreSQL + Valkey inside `NC_INTERNAL_NETWORK` |
| **Isolated (`APM-C`)** | `iso` | `amb`, `ini`, `app`, `wrk`, `push` | Delegated to CDV (`NC_EXT_DB_HOST` / `NC_EXT_VALKEY_HOST`) via Nginx L4 `stream {}` |

---

## 4. Quick Start

> [!IMPORTANT]
> **Mandatory Precondition:** Both `NC_INTERNAL_NETWORK` and `DTZ_NETWORK` are `external: true` and must be created manually before running `docker compose up -d`.

```bash
# 1. Pre-create isolated internal network and DTZ network
docker network create --internal --subnet 10.20.1.0/24 acme-nxc-std-int
docker network create --subnet 10.10.0.0/24 acme-dtz
docker network create --opt com.docker.network.bridge.enable_icc=false icg-uob

# 2. Configure environment (1:1 parity with .env.example)
cp .env.example .env && chmod 600 .env
# Populate ORG_NAME, NC_MODE, NC_INTERNAL_NETWORK, DTZ_NETWORK, NC_DOMAIN, and passwords
# Generate safe passwords (no +, /, =): openssl rand -base64 48 | tr -d '+/=\n' | cut -c1-48

# 3. Prepare init script and deploy
chmod +x scripts/init-nextcloud.sh
docker compose up -d
```

For full Rclone VFS configuration (`20G` cache / `10G` max upload), Isolated Edition (`iso`) setup, and troubleshooting, see [docs/USER_MANUAL.md](docs/USER_MANUAL.md).

---

## 5. Attribution & License

- **Umbrella Organization:** [Isora Cloud Group](https://isora.com.co)
- **Architect & Designer:** **Sandra Gabriela Puerto Torres (SGPT)** — [Website](https://sandrapuerto.com) · [GitHub](https://github.com/sandra-puerto) · [LinkedIn](https://www.linkedin.com/in/sandra-puerto/)
- **AI Engineering:** **Google Antigravity AI**
- **Contact:** `contact@isora.com.co` · **Security:** `security@isora.com.co`
- **License:** [Apache License, Version 2.0](LICENSE) (`Apache-2.0`) · See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) for upstream notices (`AGPL-3.0` on Nextcloud).
