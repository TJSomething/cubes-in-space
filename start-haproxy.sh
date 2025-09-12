#!/usr/bin/sh

set -e

echo "nameserver 1.1.1.2" >> /etc/resolv.conf

export GAMETIME_PathBase=/gametime
export GAMETIME_sqliteConnectionString="Data Source=/gametime/gametime.db"
export ASPNETCORE_URLS=http://127.0.0.1:8083/
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
export ASPNETCORE_CONTENTROOT=/gametime

exec haproxy -f /usr/local/etc/haproxy/haproxy.cfg
