# Star Wars Jedi Knight II: Jedi Outcast multiplayer dedicated server: JK2MV built from source.
# JK2MV accepts 1.02, 1.03 and 1.04 clients. No game data is included.
ARG JK2MV_REF=1.4.1

FROM debian:trixie-slim AS build
ARG JK2MV_REF
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git cmake make gcc g++ libc6-dev zlib1g-dev libjpeg-dev libpng-dev && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${JK2MV_REF}" https://github.com/mvdevs/jk2mv.git /src/jk2mv
WORKDIR /src/jk2mv/build/out
RUN cmake ../.. -DCMAKE_BUILD_TYPE=Release -DBuildMVMP=OFF -DBuildMVDED=ON -DBuildMVSDK=ON -DBuildPortableVersion=ON -DUseInternalMiniZip=ON && \
    make -j"$(nproc)" && mkdir -p /out && \
    find . -type f \( -name 'jk2mvded*' -o -name '*.so' -o -name '*.pk3' \) -exec cp {} /out/ \; && ls -la /out

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Jedi Outcast server (JK2MV)" \
      org.opencontainers.image.source="https://github.com/danpowell88/jk2mv-server"
RUN apt-get update && apt-get install -y --no-install-recommends zlib1g && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /home/jk2 -s /usr/sbin/nologin jk2 && mkdir -p /jk2 && chown jk2:jk2 /jk2
COPY --from=build /out /opt/jk2mv
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=28070 \
    HOSTNAME="Jedi Outcast" \
    GAMETYPE=0 \
    START_MAP=ffa_bespin \
    MAXCLIENTS=16 \
    EXTRA_ARGS=""
# /jk2: home path (configs, logs) - persisted. /gamedata/base: read-only retail GameData/base folder.
VOLUME ["/jk2"]
USER jk2
EXPOSE 28070/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
