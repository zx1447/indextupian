# Binary direct-run deployment (CargoForge / Crane)
# Runs the official nezha-agent binary directly (no Node wrapper),
# plus a tiny busybox httpd serving the 绿叶公益 disguise page.

FROM alpine:3.20

RUN apk add --no-cache curl unzip ca-certificates busybox-extras

WORKDIR /app

# Download the official nezha-agent binary at build time (mirror fallbacks).
# Baked into the image so runtime downloads (ephemeral fs / blocked networks)
# are never needed.
ARG NEZHA_ARCH=amd64
RUN set -e; \
    MIRRORS=" \
      https://gh-proxy.com/https://github.com/nezhahq/agent/releases/latest/download/nezha-agent_linux_${NEZHA_ARCH}.zip \
      https://mirror.ghproxy.com/https://github.com/nezhahq/agent/releases/latest/download/nezha-agent_linux_${NEZHA_ARCH}.zip \
      https://ghproxy.net/https://github.com/nezhahq/agent/releases/latest/download/nezha-agent_linux_${NEZHA_ARCH}.zip \
      https://github.com/nezhahq/agent/releases/latest/download/nezha-agent_linux_${NEZHA_ARCH}.zip \
    "; \
    DOWNLOADED=0; \
    for URL in $MIRRORS; do \
      echo "Trying: $URL"; \
      if curl -fsSL --max-time 180 -o /tmp/agent.zip "$URL"; then \
        SIZE=$(stat -c%s /tmp/agent.zip 2>/dev/null || echo 0); \
        echo "Downloaded $SIZE bytes"; \
        if [ "$SIZE" -gt 1000000 ]; then DOWNLOADED=1; break; fi; \
      fi; \
    done; \
    if [ "$DOWNLOADED" = "0" ]; then echo "ERROR: all mirrors failed"; exit 1; fi; \
    unzip -o /tmp/agent.zip -d /app/; \
    chmod 755 /app/nezha-agent; \
    rm -f /tmp/agent.zip; \
    ls -la /app/

COPY index.html /app/index.html
COPY start.sh /app/start.sh
RUN chmod 755 /app/start.sh

ENV PORT=4567
EXPOSE 4567

CMD ["/app/start.sh"]
