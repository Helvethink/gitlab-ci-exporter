FROM --platform=$BUILDPLATFORM golang:1.27-alpine3.23@sha256:f70850ef6ce341e8b6427f677049145d63c0b7ce002d4d7e3d464828b1b96dcd AS builder

ARG PROJECT_NAME=gitlab-ci-exporter
ARG TARGETOS
ARG TARGETARCH
ARG VERSION
ENV CGO_ENABLED=0

WORKDIR /src

RUN apk add --no-cache ca-certificates

FROM scratch

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY gitlab-ci-exporter /gitlab-ci-exporter

USER 33092
EXPOSE 8080

ENTRYPOINT ["/gitlab-ci-exporter"]
CMD ["run"]