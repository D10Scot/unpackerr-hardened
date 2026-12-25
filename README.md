# unpackerr-hardened

- **Mode:** S (source build)
- **SLSA claim:** Designed for L3, not observed: the published image's signature, provenance and SBOMs verify, but claiming L3 is the repository owner's decision, not yet made.
- **Image:** `ghcr.io/d10scot/unpackerr`

Hardened, rebuilt-from-source packaging of [Unpackerr/unpackerr](https://github.com/Unpackerr/unpackerr), built by the
central pipeline in [D10Scot/hardened-images](https://github.com/D10Scot/hardened-images).
Runs as `99:100` on a read-only root filesystem with all capabilities dropped.

## Status

The first image was published from `main` at `3dbe64c` (build run [51837964641](https://github.com/D10Scot/unpackerr-hardened/actions/runs/51837964641), amd64 and arm64):

`ghcr.io/d10scot/unpackerr@sha256:09f23dfce160f6076bb2a14ce570c292f13551e07c2d55072353d457bf88ac57`

It was tagged `latest`, `1.1.1` and `1.1.1-3dbe64c`. On 2026-12-25 its signature, provenance and per-platform SPDX SBOMs
verified, and it could be pulled anonymously. A later build moves the `latest` and version tags, so pin and verify by digest.

## Run

```bash
docker run -d --name unpackerr \
  --read-only \
  -v unpackerr-downloads:/downloads \
  -v unpackerr-config:/config \
  --tmpfs /tmp:size=16m,mode=1777 \
  --cap-drop ALL \
  --security-opt no-new-privileges=true \
  --user 99:100 \
  --memory 1g \
  -p 127.0.0.1:5656:5656 \
  ghcr.io/d10scot/unpackerr:latest
```

`/downloads` must be the same path as in your Sonarr, Radarr, Lidarr or Readarr containers, so mount your download share there
in place of the named volume.

The memory limit (`--memory 1g`, `mem_limit` in Compose) limits what an unusual archive can use.

Verify before running: [docs/VERIFY.md](docs/VERIFY.md).

## Compose

```yaml
services:
  unpackerr:
    image: ghcr.io/d10scot/unpackerr:latest
    read_only: true
    user: "99:100"
    cap_drop: [ALL]
    mem_limit: "1g"
    security_opt:
      - "no-new-privileges:true"
    tmpfs:
      - "/tmp:size=16m,mode=1777"
    volumes:
      - "unpackerr-downloads:/downloads"
      - "unpackerr-config:/config"
    ports:
      - "127.0.0.1:5656:5656"
volumes:
  "unpackerr-downloads":
  "unpackerr-config":
```

## How patches arrive

The central self-hosted Renovate in [D10Scot/hardened-images](https://github.com/D10Scot/hardened-images) is set to make
real changes, but no pull request or dashboard from it has been observed here yet (2026-12-25).

The shared preset (`renovate/image.json` at `v0.3.0`) is set to open pull requests after a 7-day minimum release age
(Docker Hardened Image digests and security updates have no wait). Base digest and app patch bumps automerge when the required
checks are green; app minor and major versions, security updates and Action bumps wait for review.

The workflows schedule a rebuild (Mondays 03:00 UTC) and a rescan (Mondays 05:00 UTC) each week to cover the gaps between
bumps; neither has run on schedule yet. The rebuild picks up whatever the pinned digests contain; it does not move a pin.

## Differences from the upstream image

- No shell, no `curl`, `jq` or `openssl` in the image. **Command hooks that need a shell** (`UN_CMDHOOK_*_SHELL=true`, or
  any `.sh` hook script, including `gate = true` hooks) cannot run. Hooks that exec a static binary at an absolute path on a
  mounted volume still can.
- Runs as `99:100` (Unraid `nobody:users`), read-only root filesystem, no capabilities.
- The web UI and API listen on `0.0.0.0:5656` by default. If no UI password is set, upstream generates one at start and
  **writes it to the log**. Set `UN_WEBSERVER_UI_PASSWORD=filepath:/run/secrets/...`, or `UN_WEBSERVER_LISTEN_ADDR=` to
  disable the UI.
- No `HEALTHCHECK`: the app binary has no probe mode (see [docs/known-defects.md](docs/known-defects.md)).
- With a non-Docker runtime (no `/.dockerenv`) pass `UN_CONFIG_FILE=/config/unpackerr.conf` explicitly if you want a config file.

## Upgrading from upstream 1.0.x or earlier

Upstream v1.1.0 removed `UN_DELETE_DELAY` and the top-level `delete_delay`. A Sonarr, Radarr, Lidarr or Readarr instance
without its own `delete_delay` now waits 5 minutes and does not inherit a general value. Set it per instance
(`UN_SONARR_0_DELETE_DELAY`, and so on) before upgrading. See the
[upstream v1.1.0 release notes](https://github.com/Unpackerr/unpackerr/releases/tag/v1.1.0).

## Scan exception

The vulnerability scan ignores one finding until 2027-02-08: CVE-2026-97044 (GO-2026-7051) in `golang.org/x/net` v0.63.0, which
upstream v1.1.1 locks. The affected package, `idna`, is not linked into the binary. It is removed with the first upstream
release that has x/net 0.64.0 or later. Details: [docs/known-defects.md](docs/known-defects.md).

## Licence

The packaging in this repository is MIT licensed ([LICENSE](LICENSE)).

Upstream [Unpackerr/unpackerr](https://github.com/Unpackerr/unpackerr) is MIT licensed (Copyright (c) 2018-2022 David Newhall II,
Copyright (c) 2023-2026 Go Lift). MIT has no source-offer obligation; its one obligation is that the copyright and permission
notice travel with copies of the software, which this image satisfies by shipping upstream's `LICENSE` at
`/usr/share/doc/unpackerr/LICENSE`. The binary also statically links Go modules and the Go runtime, and embeds a bundled
frontend; their licence and NOTICE files are shipped in the image under `/usr/share/doc/unpackerr/third-party/` (Go modules and
runtime) and `/usr/share/doc/unpackerr/third-party-frontend/` (npm packages), alongside the frontend `package-lock.json`.
