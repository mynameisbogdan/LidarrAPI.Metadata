# syntax=docker/dockerfile:1

FROM mirror.gcr.io/python:3.13-alpine3.24@sha256:9ef1a599f863231c3d91e941389bfdc4a2d6070557243d54df1a4e57015b960e

ARG COMMIT_HASH=''
ARG GIT_BRANCH=''

ENV COMMIT_HASH=$COMMIT_HASH \
    GIT_BRANCH=$GIT_BRANCH

USER root
WORKDIR /app

COPY --chown=0:0 --chmod=755 . /app

RUN --mount=type=bind,from=ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af,source=/uv,target=/usr/local/bin/uv \
    set -eux; \
    apk add --no-cache --upgrade \
        ca-certificates; \
    uv build --no-cache --wheel; \
    uv pip install --system dist/*.whl; \
    chown -R root:root /app; \
    chmod -R 755 /app; \
    rm -rf /root/.cache /var/log/* /tmp/*;

USER nobody:nogroup

ENTRYPOINT ["lidarr-metadata-server"]
