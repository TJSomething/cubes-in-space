FROM alpine:3.23.5

USER root

COPY haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg
COPY out/root-app/x86_64-unknown-linux-musl/release/cubes-in-space /root-app
COPY out/gametime/ /gametime/
COPY dinit.d/ /etc/dinit.d/
RUN apk add --upgrade --no-cache \
        dinit \
        haproxy \
        ca-certificates \
        # backups
        sqlite \
        \
        # .NET dependencies
        krb5-libs \
        libgcc \
        libintl \
        libssl3 \
        libstdc++ \
        zlib && \
  chmod +x /root-app

CMD ["/usr/sbin/dinit", "--container"]
#CMD ["/bin/sh"]

