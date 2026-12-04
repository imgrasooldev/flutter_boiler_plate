# Security policy

## Reporting a vulnerability

Please **do not open a public issue** for security problems.

Report privately through GitHub: **Security → Report a vulnerability** on this
repository (private vulnerability reporting). Include the affected version or
commit, steps to reproduce, and the impact you expect.

You should get an answer within 5 working days. Fixes are released as a patch
version and noted in `CHANGELOG.md` once users have had time to update.

> Apps built from this kit: replace this file with your own contact and
> response times.

## Supported versions

Only the latest release on `main` receives security fixes.

## What the kit already does

See [docs/security.md](docs/security.md): tokens in the platform keychain,
silent token refresh, opt-in database encryption, obfuscated release builds,
screenshot blocking for sensitive pages, secret scanning (gitleaks) in CI and
dependency updates (Dependabot).
