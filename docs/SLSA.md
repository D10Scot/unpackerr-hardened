# SLSA statement

- **Mode:** S (source build). Upstream is public MIT-licensed Go source with a committed lockfile; DHI has no unpackerr image (Mode W impossible) and upstream release artifacts are unsigned (Mode R strictly weaker).
- **SLSA claim:** Designed for L3, not observed: no image has been published and verified yet.
  Publishing runs only from `main`, so nothing is observable until the first pull request merges, and the scan gate currently
  blocks that (see [known-defects.md](known-defects.md), UD-003 and UD-004).
- **Upstream assurance:** DHI base images are checked on every build against their SLSA Build L3
  provenance and verification summary (see the `verify-bases` job summary). The upstream project
  is pinned by commit (`APP_COMMIT`; the build fails if tag `APP_VERSION` stops resolving to it). Upstream does not sign
  tags (v1.1.1 is a lightweight tag), and publishes no GitHub attestations for its release artifacts: upstream source integrity is "pinned commit"
  only, and upstream makes no SLSA claim. Frontend npm dependencies install frozen from upstream's `package-lock.json`
  (integrity hashes). Go modules are verified against upstream's `go.sum`, which `APP_COMMIT` fixes; the checksum database is
  not contacted, and a missing entry fails the build. Both are build-time trust, not SLSA claims.
- **Why not a higher mode:** Mode S is the highest. Mode W is impossible (no DHI image of unpackerr); Mode R would
  trust unsigned upstream binaries.
- **Deviations:** see [known-defects.md](known-defects.md).

Signing and attestation happen only inside `D10Scot/hardened-images/.github/workflows/publish-image.yml`,
on GitHub-hosted runners, keyless via GitHub OIDC. This repository can influence the build only
through the declared inputs of that workflow.
