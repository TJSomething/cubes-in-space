#!/bin/sh

set -e 

export GAMETIME_PathBase=/gametime
export GAMETIME_CacheSizeBytes=100000000

if [ -d /data/ ]; then
  export GAMETIME_sqliteConnectionString="Data Source=/data/gametime.db;Foreign Keys=True"
else
  export GAMETIME_sqliteConnectionString="Data Source=/gametime/gametime.db;Foreign Keys=True"
fi

export ASPNETCORE_URLS=http://127.0.0.1:8083/
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
export ASPNETCORE_CONTENTROOT=/gametime
export DOTNET_gcTrimCommitOnLowMemory=1
exec litestream replicate -exec /gametime/GameTime
