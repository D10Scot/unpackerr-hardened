# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# renovate: datasource=github-tags depName=Unpackerr/unpackerr versioning=semver
ARG APP_VERSION=v1.1.1
ARG APP_COMMIT=77da14d66913943f74a25cc5a6d48f9ca5ea6651

# Stage 1: fetch the pinned upstream source and fail unless the tag still resolves to APP_COMMIT.
FROM dhi.io/golang:1.27-dev@sha256:96d806c2db501bfef331362e2e63e046978fe86702beae0024cf0b243eb03bbd AS src
ARG APP_VERSION
ARG APP_COMMIT
WORKDIR /src
RUN git clone --depth 1 --branch "${APP_VERSION}" https://github.com/Unpackerr/unpackerr.git . \
 && test "$(git rev-parse HEAD)" = "${APP_COMMIT}" \
 && git show -s --format=%cI HEAD > /commit-date \
 && git show -s --format=%ct HEAD > /commit-epoch

# Stage 2: the embedded SPA (upstream does not commit frontend/dist). Lockfile install is frozen
# (npm ci verifies every package-lock integrity hash); install scripts are not run.
FROM dhi.io/node:26-dev@sha256:ccd41e196d97e7240b33b7c1cb99ffa239da64172c71170637927d558893725f AS web
WORKDIR /src/frontend
COPY --from=src /src/frontend/ ./
# Only the dependency installs (npm ci, go mod download) have network access; every step that runs afterwards is offline.
RUN npm ci --ignore-scripts --no-audit --no-fund
RUN --network=none npm run build \
 && mkdir -p /out/licenses \
 && find node_modules -type f \( -iname 'LICENSE*' -o -iname 'LICENCE*' -o -iname 'NOTICE*' -o -iname 'COPYING*' \) > /tmp/lics \
 && while read -r f; do install -D -m 0444 "${f}" "/out/licenses/${f}"; done < /tmp/lics \
 && test -f dist/index.html

# Stage 3: the static Go binary with the SPA embedded.
# GOPROXY falls back to `direct` on any proxy error (the pipe): the proxy redirects some module zips to a shared
# storage host that the build egress does not allow, and Go then fetches those modules from github.com. go.sum
# verifies the content either way.
FROM src AS build
ARG APP_VERSION
ARG APP_COMMIT
ENV CGO_ENABLED=0 GOFLAGS=-mod=readonly GOTOOLCHAIN=local GOPROXY="https://proxy.golang.org|direct" GONOSUMDB=
COPY --from=web /src/frontend/dist/ /src/frontend/dist/
RUN go mod download
RUN --network=none date="$(cat /commit-date)" \
 && git ls-remote https://github.com/Unpackerr/unpackerr HEAD \
 && short="$(git rev-parse --short HEAD)" \
 && go build -trimpath -tags osusergo,netgo \
    -ldflags "-s -w \
    -X golift.io/version.Version=${APP_VERSION#v} \
    -X golift.io/version.Revision=0 \
    -X \"golift.io/version.Branch=${APP_VERSION} (${short})\" \
    -X golift.io/version.BuildDate=${date} \
    -X golift.io/version.BuildUser=hardened-images" \
    -o /out/unpackerr . \
 && test -s /out/unpackerr
# Licence notices of everything linked into the binary (STANDARD 9.1): each Go module's licence files, the Go runtime's
# BSD-3 text (the DHI toolchain image ships no GOROOT/LICENSE; its vendored golang.org/x/sys carries the same Go Authors text),
# and (from the web stage) each npm package's licence files.
RUN --network=none mkdir -p /out/licenses \
 && go list -deps -f '{{with .Module}}{{if not .Main}}{{.Path}} {{.Dir}}{{end}}{{end}}' . > /tmp/mods \
 && sort -u -o /tmp/mods /tmp/mods \
 && while read -r path dir; do \
      for f in "${dir}"/LICENSE* "${dir}"/COPYING* "${dir}"/NOTICE*; do \
        if [ -f "${f}" ]; then install -D -m 0444 "${f}" "/out/licenses/${path}/$(basename "${f}")"; fi; \
      done; \
    done < /tmp/mods \
 && install -D -m 0444 "$(go env GOROOT)/src/cmd/vendor/golang.org/x/sys/LICENSE" /out/licenses/golang-go/LICENSE \
 && mkdir -p /out/rootfs/downloads /out/rootfs/config

FROM dhi.io/static:20250419@sha256:a8b4393a4c9022a9cd165ccb713bb5bb9cd6c847e5e93015c9b37c82cd6ef83c
ARG APP_VERSION
ARG APP_COMMIT
LABEL org.opencontainers.image.source="https://github.com/D10Scot/unpackerr-hardened" \
      org.opencontainers.image.title="unpackerr" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.revision="${APP_COMMIT}"
COPY --from=build --chown=99:100 --chmod=0555 /out/unpackerr /unpackerr
COPY --from=build --chown=99:100 /out/rootfs/ /
COPY --from=build --chown=99:100 /src/LICENSE /usr/share/doc/unpackerr/LICENSE
COPY --from=build --chown=99:100 /out/licenses/ /usr/share/doc/unpackerr/third-party/
COPY --from=web --chown=99:100 /out/licenses/ /usr/share/doc/unpackerr/third-party-frontend/
COPY --from=web --chown=99:100 /src/frontend/package-lock.json /usr/share/doc/unpackerr/frontend/package-lock.json
USER 99:100
ENV TZ=UTC
EXPOSE 5656
ENTRYPOINT ["/unpackerr"]
