FROM alpine:3.22 AS tools
RUN apk add --no-cache su-exec

FROM ghcr.io/ipmn/probe@sha256:76247d177de8b18392bb5dc12798a4c3e7eb4d7e272f19e1b77d311ffb6730d1

COPY --from=tools /bin/busybox /bin/busybox
COPY --from=tools /lib/ld-musl-*.so.1 /lib/
COPY --from=tools /sbin/su-exec /sbin/su-exec

# Supervisor recreates options.json as root:root 0600. Drop privileges before starting Probe.
USER root
ENTRYPOINT ["/bin/busybox", "sh", "-ec", "/bin/busybox chown -h 10001:10001 /data/options.json && exec /sbin/su-exec 10001:10001 /go/bin/probe"]

ARG BUILD_ARCH
ARG BUILD_DATE
ARG BUILD_REF

# Labels
LABEL \
    io.hass.name="ad/ha-probe" \
    io.hass.description="Probe" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    maintainer="ad <github@apatin.ru>" \
    org.label-schema.description="Probe" \
    org.label-schema.build-date=${BUILD_DATE} \
    org.label-schema.name="ghcr.io/ipmn/probe" \
    org.label-schema.schema-version="1.0" \
    org.label-schema.usage="https://gitlab.com/ad/ha-probe/-/blob/master/README.md" \
    org.label-schema.vcs-ref=${BUILD_REF} \
    org.label-schema.vcs-url="https://github.com/ad/ha-probe/" \
    org.label-schema.vendor="HomeAssistant add-ons by ad"
