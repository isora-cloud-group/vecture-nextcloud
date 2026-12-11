## Description

<!-- Describe your changes and the problem they solve. -->

## Type of Change

- [ ] Bug fix
- [ ] New feature / hardening improvement
- [ ] Documentation update
- [ ] Configuration / `.env.example` update

## Checklist

- [ ] Preserves zero public ports (`127.0.0.1` loopback only, no `0.0.0.0` / `::`)
- [ ] Preserves 1:1 `.env.example` parity with `docker-compose.yml` (no blind `env_file:`)
- [ ] Validated `docker compose --env-file .env.example config --quiet` for both `std` and `iso` profiles
- [ ] `scripts/*.sh` use `LF` line endings and pass `shellcheck`
- [ ] Documentation (`README.md`, `docs/USER_MANUAL.md`, `CHANGELOG.md`) updated in English
- [ ] Zero secrets, `.env` files, keys, or `volumes/` included in the diff
