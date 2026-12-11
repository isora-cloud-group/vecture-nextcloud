# Security Policy — `VECTURE-NEXTCLOUD`

- **Repository:** `VECTURE-NEXTCLOUD`
- **Security Operations:** `security@isora.com.co`
- **General Contact:** `contact@isora.com.co`
- **Revision:** `1.0.0`
- **Status:** Active

---

## 1. Supported Versions

| Version | Supported | Notes |
|---|---|---|
| `1.0.x` | :white_check_mark: | Current production baseline (defaults to `:latest` tags; overridable per environment in `.env`) |

---

## 2. Reporting a Vulnerability

Do **not** report security vulnerabilities through public GitHub issues or pull requests.

Send encrypted or detailed vulnerability reports to **`security@isora.com.co`** with:
- Component and version (`NC_MODE`, image tags, `.env.example` diff).
- Steps to reproduce and potential impact.

---

## 3. Response Timeline

The response targets below are **voluntary, non-binding operational goals** and do not constitute a commercial SLA:
- **Initial acknowledgment:** within 72 hours.
- **Triage & severity assessment:** within 7 business days.
- **Remediation / advisory:** coordinated with reporter prior to public disclosure.

---

## 4. Operational Security Guidelines

1. **Zero Public Ports:** Never bind `0.0.0.0` or `::`; keep `<org>-nxc-<mode>-amb` bound to `127.0.0.1` behind your edge gateway.
2. **Pre-Created Network Isolation:** Keep `NC_INTERNAL_NETWORK` strictly `--internal` (no WAN egress) and attach only `nextcloud-amb` to `DTZ_NETWORK`.
3. **Secret Hygiene:** Keep `.env` at `0600` (`chmod 600 .env`), never commit `.env` or `volumes/`, and never pass passwords in CLI arguments (`REDISCLI_AUTH` / `REDIS_URL` env vars only).
4. **Least Privilege:** Maintain `read_only: true`, `cap_drop: [ALL]`, `no-new-privileges: true`, and non-root execution (`33:33` on `nextcloud-push`).
