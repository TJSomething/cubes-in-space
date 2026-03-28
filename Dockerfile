FROM haproxy:2.7.5-alpine

USER root

COPY haproxy.cfg /usr/local/etc/haproxy/haproxy.cfg
COPY out/anime-app.com /anime-app.com
COPY out/root-app.com /root-app.com
COPY out/gametime/ /gametime/
COPY start-haproxy.sh /start-haproxy.sh
RUN apk add --upgrade --no-cache \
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
  chmod +x /start-haproxy.sh && \
  sh /anime-app.com --assimilate && \
  sh /root-app.com --assimilate

CMD ["sh", "/start-haproxy.sh"]

