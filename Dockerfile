# Keep both FROM lines on the same version: the first one builds Caddy, the second one runs it
FROM caddy:2.11.9-builder AS builder
# renovate: datasource=github-tags depName=caddy-dns/infomaniak
ARG INFOMANIAK_VERSION=v1.0.2
RUN xcaddy build --with github.com/caddy-dns/infomaniak@${INFOMANIAK_VERSION}

FROM caddy:2.11.9
# These replace the labels of the official image; its version label stays.
# The source label links the image to this repository on GitHub.
LABEL org.opencontainers.image.title="caddy-infomaniak" \
      org.opencontainers.image.description="Caddy with the Infomaniak DNS plugin, for certificates through the DNS challenge" \
      org.opencontainers.image.source="https://github.com/jurwie/caddy-infomaniak" \
      org.opencontainers.image.url="https://github.com/jurwie/caddy-infomaniak" \
      org.opencontainers.image.documentation="https://github.com/jurwie/caddy-infomaniak#readme" \
      org.opencontainers.image.vendor="jurwie"
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
