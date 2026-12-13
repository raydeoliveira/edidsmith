FROM debian:bookworm-slim
ARG EDIDSMITH_VERSION=0.2.2
ARG EDIDSMITH_LINUX_SHA256=484f054a162c8ef9ef36e485fea3f7e7c5d84002ed9657ed2470c633c602f1e1
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/edidsmith/releases/download/v${EDIDSMITH_VERSION}/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64.tar.gz" -o /tmp/edidsmith.tar.gz \
    && echo "${EDIDSMITH_LINUX_SHA256}  /tmp/edidsmith.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/edidsmith.tar.gz -C /tmp \
    && install -m 0755 "/tmp/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64/edidsmith" /usr/local/bin/edidsmith \
    && rm -rf /tmp/edidsmith.tar.gz "/tmp/edidsmith-${EDIDSMITH_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["edidsmith", "mcp"]
