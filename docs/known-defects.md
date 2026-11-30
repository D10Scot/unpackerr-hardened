# Known defects

## Upstream defects carried

| ID | Defect | Evidence (file:line or run URL) | Impact | Status | Since |
| --- | --- | --- | --- | --- | --- |
| UD-001 | Upstream v1.0 serves the web UI on 0.0.0.0:5656 by default, and generates a UI password when none is set. Whether it logs the generated password and regenerates it on every start with a read-only config is inferred from code, not observed. | `research: unpackerr-research.md` (password.go:332-345, definitions.yml) | Unauthenticated-looking UI exposure risk on a LAN if the port is published. | open, mitigate with `UN_WEBSERVER_UI_PASSWORD` | 2026-11-30 |
| UD-002 | Upstream publishes no GitHub attestations for release tarballs and does not sign tags. | `gh api repos/Unpackerr/unpackerr/attestations/...` returned 404 (2026-11-30) | Source integrity is "pinned commit" only. | open (upstream) | 2026-11-30 |
| KD-001 | No `HEALTHCHECK`: STANDARD 9.1 says SHOULD use the app binary, but unpackerr has no probe mode (flags: --config, --prefix, --webhook, --version, --reset). | `research: start.go:450-454` | Orchestrators cannot see liveness from the image alone; the smoke test probes `GET /` on 5656. | accepted | 2026-11-30 |
| KD-002 | npm packages bundled into the embedded SPA are invisible to an image SBOM or scan of the Go binary (KD-006 in the central repo: OSV-Scanner on lockfiles not implemented). Mitigation: `frontend/package-lock.json` and every npm package's licence files are shipped under `/usr/share/doc/unpackerr/`. Whether Trivy/Grype/syft read that lockfile in an image is not yet observed. | `Dockerfile` (web stage) | Vulnerable bundled frontend code could pass the gate. | open | 2026-11-30 |
| KD-003 | Renovate preset reference and the caller `# vX.Y.Z` comment use `v0.0.0`: the central repo has no release tag yet and its PR is not merged. Workflows are pinned to central PR-branch head `95b140a1f87e5d61e8f87c9a2d9cecb8a5322592`, not a commit on central `main` (checker C03 online would flag this). | `.github/workflows/*.yml`, `renovate.json` | Renovate cannot resolve the preset, so patch automation is inactive until central is merged and tagged; repin then. | open, blocked on central PR | 2026-11-30 |
| KD-004 | `npm ci --ignore-scripts`: three upstream packages have install scripts (`es5-ext`, `svelte-i18n/esbuild`, optional `fsevents`); they are skipped. | `Dockerfile` | The build relies on the bundle not needing their postinstall output. The smoke test runs the built UI. | accepted | 2026-11-30 |

## Deviations from STANDARD.md

None. `hardening.yaml` `exceptions` is empty. The items above marked KD are known gaps and unobserved claims, not exceptions to a checked rule.

| ID | Defect | Evidence (file:line or run URL) | Impact | Status | Since |
| --- | --- | --- | --- | --- | --- |
