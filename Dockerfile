ARG base_image=node:lts

FROM ${base_image}
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    g++-multilib \
    && rm -rf /var/lib/apt/lists/*
