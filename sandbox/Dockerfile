# Base tools only. No CKB code is installed at build time, because build steps
# run without the locks. OffCKB is installed later, inside the locked container.
FROM node:22-bookworm-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git jq procps \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /work && chown node:node /work
USER node
ENV HOME=/work/home \
    NPM_CONFIG_PREFIX=/work/npm \
    PATH=/work/npm/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
WORKDIR /work
CMD ["sleep", "infinity"]
