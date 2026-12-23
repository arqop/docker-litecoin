FROM debian:bookworm-slim AS builder
ARG LITECOIN_REF=v0.21.5.8
ARG LITECOIN_COMMIT=ec1b6489a900d09cf5991e220dce089c77a232a2
ARG BUILD_JOBS=4
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf automake build-essential cmake ca-certificates curl git libboost-chrono-dev \
    libboost-filesystem-dev libboost-program-options-dev libboost-system-dev \
    libboost-thread-dev libevent-dev libtool pkg-config && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${LITECOIN_REF}" https://github.com/arqop/litecoin.git /src && \
    test "$(git -C /src rev-parse HEAD)" = "${LITECOIN_COMMIT}"
WORKDIR /src
RUN make -C depends -j"${BUILD_JOBS}" packages="bdb openssl libevent libfmt sqlite" NO_QT=1 NO_UPNP=1
RUN ./autogen.sh && \
    CONFIG_SITE="$(pwd)/depends/x86_64-pc-linux-gnu/share/config.site" ./configure \
      --prefix=/usr/local --without-gui --disable-tests --disable-bench \
      --with-incompatible-bdb --with-boost=/usr --with-boost-libdir=/usr/lib/x86_64-linux-gnu && \
    make -j"${BUILD_JOBS}" && make install DESTDIR=/out && \
    strip /out/usr/local/bin/litecoind /out/usr/local/bin/litecoin-cli

FROM debian:bookworm-slim
ARG LITECOIN_REF=v0.21.5.8
ARG LITECOIN_COMMIT=ec1b6489a900d09cf5991e220dce089c77a232a2
LABEL org.opencontainers.image.title="Litecoin Core" \
      org.opencontainers.image.version="${LITECOIN_REF}" \
      org.opencontainers.image.revision="${LITECOIN_COMMIT}" \
      org.opencontainers.image.source="https://github.com/arqop/litecoin"
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates libboost-chrono1.74.0 libboost-filesystem1.74.0 \
    libboost-program-options1.74.0 libboost-system1.74.0 libboost-thread1.74.0 \
    libevent-2.1-7 && rm -rf /var/lib/apt/lists/* && \
    groupadd --gid 10001 litecoin && \
    useradd --uid 10001 --gid 10001 --home-dir /home/litecoin --create-home \
      --shell /usr/sbin/nologin litecoin && \
    install -d -o 10001 -g 10001 /var/lib/litecoin /run/litecoin
COPY --from=builder /out/usr/local/bin/litecoind /usr/local/bin/litecoind
COPY --from=builder /out/usr/local/bin/litecoin-cli /usr/local/bin/litecoin-cli
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
EXPOSE 9333/tcp
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
