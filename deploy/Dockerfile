# The Apporium server. Build from the repository root:
#   docker build -f deploy/Dockerfile -t apporium-server .
# The web client is not in the image yet (build step 9).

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
RUN useradd --system --uid 10001 --no-create-home apporium \
    && install -d -o apporium -g apporium /data
COPY --from=build /out/bundle /app
ENV APPORIUM_DATA_DIR=/data
USER apporium
VOLUME /data
EXPOSE 8080
ENTRYPOINT ["/app/bin/server"]
