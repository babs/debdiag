FROM debian:trixie-slim

ARG BUILD_TIMESTAMP="1970-01-01T00:00:00+00:00"
ARG COMMIT_HASH="00000000-dirty"
ARG PROJECT_URL="https://github.com/babs/debdiag"
ARG VERSION="v0.0.0"

ENV VERSION=${VERSION}
ENV COMMIT_HASH=${COMMIT_HASH}
ENV BUILD_TIMESTAMP=${BUILD_TIMESTAMP}
ENV PROJECT_URL=${PROJECT_URL}

LABEL org.opencontainers.image.source=${PROJECT_URL}
LABEL org.opencontainers.image.created=${BUILD_TIMESTAMP}
LABEL org.opencontainers.image.version=${VERSION}
LABEL org.opencontainers.image.revision=${COMMIT_HASH}

RUN set -xe \
    && export DEBIAN_FRONTEND=noninteractive \
    && apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        nginx-light \
        libnginx-mod-http-lua \
        iproute2 \
        traceroute \
        iputils-ping \
        curl \
        less \
        ca-certificates \
        bind9-dnsutils \
        nmap \
        telnet \
        netcat-openbsd \
        tcptraceroute \
        ngrep \
    && rm -f /etc/nginx/sites-enabled/* \
    && ln -s /etc/nginx/sites-available/debdiag /etc/nginx/sites-enabled/ \
    && sed -i '/^user/d' /etc/nginx/nginx.conf \
    && chown --recursive www-data /var/lib/nginx /run \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* \
    && ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log

COPY debdiag /etc/nginx/sites-available/debdiag

STOPSIGNAL SIGTERM

# USER www-data

CMD ["nginx", "-g", "daemon off;"]
