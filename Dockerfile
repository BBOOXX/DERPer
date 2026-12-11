ARG GO_VERSION=1.27
ARG GO_IMAGE=golang:${GO_VERSION}-alpine
ARG CA_IMAGE=alpine:3
ARG DERP_VERSION=v1.106.4

FROM ${CA_IMAGE} AS certificates
RUN apk add --no-cache --upgrade ca-certificates

FROM ${GO_IMAGE} AS build
ARG DERP_VERSION
ENV CGO_ENABLED=0 GOTOOLCHAIN=local

RUN go install -trimpath \
    -ldflags="-s -w -X tailscale.com/version.shortStamp=${DERP_VERSION#v} -X tailscale.com/version.longStamp=${DERP_VERSION#v}" \
    tailscale.com/cmd/derper@${DERP_VERSION}

FROM scratch AS runtime
ARG DERP_VERSION
LABEL org.opencontainers.image.title="DERPer" \
    org.opencontainers.image.description="Tailscale DERP server" \
    org.opencontainers.image.source="https://github.com/BBOOXX/DERPer" \
    org.opencontainers.image.version="${DERP_VERSION}"

COPY --from=certificates /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build /go/bin/derper /derper
COPY --from=build /go/pkg/mod/tailscale.com@${DERP_VERSION}/LICENSE /licenses/tailscale.LICENSE
EXPOSE 443/tcp 80/tcp 3478/udp
ENTRYPOINT ["/derper"]
CMD ["--help"]
