# syntax=docker/dockerfile:1.29@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
FROM --platform=$BUILDPLATFORM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
# renovate: datasource=github-releases depName=crowdsecurity/cs-cloudflare-worker-bouncer
ARG BOUNCER_VERSION=v0.0.18
ARG TARGETOS
ARG TARGETARCH
RUN apk add --no-cache git
RUN git clone --depth 1 --branch "$BOUNCER_VERSION" https://github.com/crowdsecurity/cs-cloudflare-worker-bouncer /src
WORKDIR /src
# The release pins library versions with known holes. These four are the ones
# scanners report, everything else stays as released.
RUN go get golang.org/x/crypto@latest golang.org/x/net@latest golang.org/x/text@latest \
        github.com/go-openapi/swag/yamlutils@latest \
    && go mod tidy \
    && go test ./pkg/...
RUN pkg=github.com/crowdsecurity/go-cs-lib/version \
    && CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -tags netgo \
        -ldflags "-s -X $pkg.Version=$BOUNCER_VERSION -X $pkg.Tag=$(git rev-parse HEAD) -X $pkg.BuildDate=$(git log -1 --format=%cd --date=format:%F_%T) -X $pkg.System=docker" \
        -o /out/crowdsec-cloudflare-worker-bouncer

FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

LABEL org.opencontainers.image.title="CrowdSec Cloudflare Worker Bouncer" \
      org.opencontainers.image.description="CrowdSec's Cloudflare Worker bouncer on current Go and Alpine, rebuilt every week" \
      org.opencontainers.image.source="https://github.com/junkerderprovinz/cloudflare-worker-bouncer" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="junkerderprovinz"

RUN apk upgrade --no-cache && apk add --no-cache tzdata

COPY --from=build /out/crowdsec-cloudflare-worker-bouncer /usr/local/bin/
COPY --from=build /src/config/crowdsec-cloudflare-worker-bouncer_docker.yaml /etc/crowdsec/bouncers/crowdsec-cloudflare-worker-bouncer.yaml
COPY --from=build /src/LICENSE /usr/share/licenses/crowdsec-cloudflare-worker-bouncer/LICENSE

ENTRYPOINT ["/usr/local/bin/crowdsec-cloudflare-worker-bouncer", "-c", "/etc/crowdsec/bouncers/crowdsec-cloudflare-worker-bouncer.yaml"]
