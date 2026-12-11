# One image for both the node and the validator. It is built on your machine from the programs downloaded from the GitHub release.
FROM debian:bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl jq \
 && rm -rf /var/lib/apt/lists/*
COPY bin/ /usr/local/bin/
COPY entrypoint.sh /usr/local/bin/entrypoint
COPY health-check.sh /usr/local/bin/health-check
# Licenses and third-party notices (MIT, LGPL-3.0, GPL-3.0 and others, see NOTICE).
COPY licenses/ /usr/share/licenses/mindchain/
RUN chmod +x /usr/local/bin/* \
 && useradd --create-home --uid 10001 mindchain \
 && mkdir -p /data/shared /data/reth /data/node /data/challenger \
 && chown -R mindchain /data
USER mindchain
ENTRYPOINT ["/usr/local/bin/entrypoint"]
