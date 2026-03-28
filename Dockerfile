FROM alpine:3.23.3

USER root

COPY haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg
COPY out/anime-app.com /anime-app.com
COPY out/root-app.com /root-app.com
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
  chmod +x /anime-app.com && \
  chmod +x /root-app.com && \
  sh /anime-app.com --assimilate && \
  sh /root-app.com --assimilate

CMD ["/usr/sbin/dinit"]

