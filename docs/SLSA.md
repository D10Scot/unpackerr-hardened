# SLSA statement

- **Mode:** S (source build). Upstream is public MIT-licensed Go source with a committed lockfile; DHI has no unpackerr image (Mode W impossible) and upstream release artifacts are unsigned (Mode R strictly weaker).
- **SLSA claim:** Designed for L3, not observed: the published image's signature, provenance and SBOMs verify, but claiming L3 is the repository owner's decision, not yet made.
  What has been verified is listed below.
- **Verified on the first published image** (2026-12-25, `ghcr.io/d10scot/unpackerr@sha256:09f23dfce160f6076bb2a14ce570c292f13551e07c2d55072353d457bf88ac57`,
  build run [51837964641](https://github.com/D10Scot/unpackerr-hardened/actions/runs/51837964641)):
  - cosign signature on the index;
  - SLSA provenance on the index: signer `D10Scot/hardened-images/.github/workflows/publish-image.yml` at
    `d51fee34dd3a6a018070d9a54e611533af68d0ba`, source ref `refs/heads/main`, source digest
    `3dbe64c889e726293a38a6d3d4e86364bded62ed`, GitHub-hosted runner;
  - SPDX SBOM attestations on the amd64 and arm64 manifests;
  - anonymous pull.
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
