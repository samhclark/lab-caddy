FROM docker.io/library/caddy:2.11.9-builder@sha256:409a9e515de42fb07fda78ac23b0c37f75d6a039858c399cad3de5c1c97eeeeb AS builder

COPY internal/system-roots /src/system-roots

RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    xcaddy build \
        --replace golang.org/x/crypto/x509roots/fallback=/src/system-roots \
        --with github.com/caddy-dns/cloudflare@v0.2.4

FROM docker.io/library/caddy:2.11.9@sha256:ba5419d52b77fc3e52d78418342ed27f009d9d36dbae790d12a5dfbbde1b4ab7

# Remove the emSign hierarchy from Alpine's CA sources and regenerate its trust store.
# https://bugzilla.mozilla.org/show_bug.cgi?id=2083449
RUN sed -i '/^mozilla\/emSign_.*\.crt$/d' /etc/ca-certificates.conf \
    && rm -f /usr/share/ca-certificates/mozilla/emSign_*.crt \
    && update-ca-certificates --fresh

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
