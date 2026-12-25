# Security Policy

## Reporting a vulnerability

Do not open a public issue. Use GitHub private vulnerability reporting:
<https://github.com/D10Scot/unpackerr-hardened/security/advisories/new>

## Supported tags

| Tag | Meaning |
| --- | --- |
| `latest` | Newest build of the newest packaged upstream version. |
| `<version>` | Rolling for that upstream version, rebuilt weekly. |
| `<version>-<shortsha>` | One per published commit of this repository; not moved once written. |

Pin by digest. Tags are conveniences. The workflows schedule a weekly rebuild (Mondays 03:00 UTC) and a weekly rescan
(Mondays 05:00 UTC), in which a fixable HIGH or CRITICAL finding opens an issue labelled `cve`. Neither has run on
schedule yet.

A rebuild does not move a pin. The central Renovate is set to make real changes, but no automated pin bump has been observed here yet.

How to verify an image: see [docs/VERIFY.md](docs/VERIFY.md).
