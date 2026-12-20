FROM debian:bookworm-slim
ARG EDIDSMITH_VERSION=0.2.3
ARG EDIDSMITH_LINUX_SHA256=f10170a9eeedf7f6bf971c53cbe3ae8a8b2cd3f0a39f88353f66e2bc8c9898b9
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/edidsmith/releases/download/v${EDIDSMITH_VERSION}/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64.tar.gz" -o /tmp/edidsmith.tar.gz \
    && echo "${EDIDSMITH_LINUX_SHA256}  /tmp/edidsmith.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/edidsmith.tar.gz -C /tmp \
    && install -m 0755 "/tmp/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64/edidsmith" /usr/local/bin/edidsmith \
    && rm -rf /tmp/edidsmith.tar.gz "/tmp/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["edidsmith", "mcp"]
