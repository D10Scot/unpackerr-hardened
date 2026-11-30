# unpackerr-hardened

- **Mode:** S (source build)
- **SLSA claim:** Designed for L3, not observed: no image has been published and verified yet.
- **Image:** `ghcr.io/d10scot/unpackerr`

Hardened, rebuilt-from-source packaging of [Unpackerr/unpackerr](https://github.com/Unpackerr/unpackerr), built by the
central pipeline in [D10Scot/hardened-images](https://github.com/D10Scot/hardened-images).
Runs as `99:100` on a read-only root filesystem with all capabilities dropped.

## Run

```bash
docker run -d --name unpackerr \
  --read-only \
  -v unpackerr-data:/downloads \
  -v unpackerr-data:/config \
  --tmpfs /tmp:size=16m,mode=1777 \
  --cap-drop ALL \
  --security-opt no-new-privileges=true \
  --user 99:100 \
  -p 127.0.0.1:5656:5656 \
  ghcr.io/d10scot/unpackerr:latest
```

Verify before running: [docs/VERIFY.md](docs/VERIFY.md).

## How patches arrive

Renovate (shared preset `renovate/image.json`) opens pull requests for base digests, the upstream
version and GitHub Actions after a 7-day minimum release age. Base digest and patch bumps automerge
once the required checks are green; minor, major and Action bumps wait for review. A weekly rebuild
and rescan covers the gaps between bumps.

## Differences from the upstream image

- No shell, no `curl`, `jq` or `openssl` in the image. **Command hooks that need a shell** (`UN_CMDHOOK_*_SHELL=true`, or
  any `.sh` hook script) cannot run. Hooks that exec a static binary at an absolute path on a mounted volume still can.
- Runs as `99:100` (Unraid `nobody:users`), read-only root filesystem, no capabilities.
- The web UI and API listen on `0.0.0.0:5656` by default in upstream v1.0. If no UI password is set, upstream generates one
  at start. Set `UN_WEBSERVER_UI_PASSWORD=filepath:/run/secrets/...`, or `UN_WEBSERVER_LISTEN_ADDR=` to disable the UI.
- No `HEALTHCHECK`: the app binary has no probe mode (see [docs/known-defects.md](docs/known-defects.md)).
- With a non-Docker runtime (no `/.dockerenv`) pass `UN_CONFIG_FILE=/config/unpackerr.conf` explicitly if you want a config file.

## Licence

The packaging in this repository is MIT licensed ([LICENSE](LICENSE)).

Upstream [Unpackerr/unpackerr](https://github.com/Unpackerr/unpackerr) is MIT licensed (Copyright (c) 2018-2022 David Newhall II,
Copyright (c) 2023-2026 Go Lift). MIT has no source-offer obligation; its one obligation is that the copyright and permission
notice travel with copies of the software, which this image satisfies by shipping upstream's `LICENSE` at
`/usr/share/doc/unpackerr/LICENSE`. The binary also statically links Go modules and the Go runtime, and embeds a bundled
frontend; their licence and NOTICE files are shipped in the image under `/usr/share/doc/unpackerr/third-party/` (Go modules and
runtime) and `/usr/share/doc/unpackerr/third-party-frontend/` (npm packages), alongside the frontend `package-lock.json`.
