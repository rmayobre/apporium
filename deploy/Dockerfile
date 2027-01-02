# The Apporium server and web client. Build from the repository root:
#   docker build -f deploy/Dockerfile -t apporium-server .

ARG WEB_PLATFORM=linux/amd64

# The web client is the same on every processor, so it is built where the
# Flutter SDK is published.
FROM --platform=$WEB_PLATFORM debian:bookworm-slim AS web
ARG FLUTTER_VERSION=3.50.4
RUN apt-get update -qq \
    && apt-get install -qq -y --no-install-recommends ca-certificates curl git unzip xz-utils >/dev/null \
    && curl -sSfL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
       | tar -xJ -C /opt \
    && git config --global --add safe.directory /opt/flutter
ENV PATH="/opt/flutter/bin:${PATH}"
WORKDIR /src
COPY pubspec.yaml pubspec.lock ./
COPY packages/shared packages/shared
COPY client client
# The server is not needed to build the client.
RUN sed -i '/^  - server$/d' pubspec.yaml && flutter pub get
# Everything the page needs is served by Apporium itself, not by another site.
RUN cd client && flutter build web --release --no-web-resources-cdn

FROM dart:3.14.4 AS build
WORKDIR /src
COPY pubspec.yaml pubspec.lock ./
COPY packages/shared packages/shared
COPY server server
# The client needs the Flutter SDK, so it is left out of the workspace here.
RUN sed -i '/^  - client$/d' pubspec.yaml && dart pub get
# `dart build` rather than `dart compile`: sqlite3 ships its library through a
# build hook.
RUN cd server && dart build cli --target bin/server.dart --output /out

FROM debian:bookworm-slim
# ca-certificates: without it, every HTTPS request to a git provider fails. To
# trust a private authority, extend this image: add its .crt file to
# /usr/local/share/ca-certificates/ and run update-ca-certificates as root.
RUN apt-get update -qq \
    && apt-get install -qq -y --no-install-recommends ca-certificates >/dev/null \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home apporium \
    && install -d -o apporium -g apporium /data
COPY --from=build /out/bundle /app
COPY --from=web /src/client/build/web /app/web
ENV APPORIUM_DATA_DIR=/data APPORIUM_WEB_DIR=/app/web
USER apporium
VOLUME /data
EXPOSE 8080
ENTRYPOINT ["/app/bin/server"]
