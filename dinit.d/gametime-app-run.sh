#!/bin/sh

set -e 

export GAMETIME_PathBase=/gametime
export GAMETIME_CacheSizeBytes=100000000
export GAMETIME_BggRequestDelay=2000
export GAMETIME_KeysPath=/data/gametime-keys

if [ -d /data/ ]; then
  export GAMETIME_sqliteConnectionString="Data Source=/data/gametime.db;Foreign Keys=True"
else
  export GAMETIME_sqliteConnectionString="Data Source=/gametime/gametime.db;Foreign Keys=True"
fi

export ASPNETCORE_URLS=http://127.0.0.1:8083/
export DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
export ASPNETCORE_CONTENTROOT=/gametime
export DOTNET_gcTrimCommitOnLowMemory=1

# Restore the DB if needed
litestream restore -if-db-not-exists /data/gametime.db

# Start server in read-only mode
GAMETIME_ReadOnly=true /gametime/GameTime &
READONLY_SERVER_PID=$!

# Safety net: if Litestream fails (with set -e) or the script is interrupted
# before reaching `exec`, ensure command 1 is still cleaned up.
cleanup() {
    if [ -n "$READONLY_SERVER_PID" ] && kill -0 "$READONLY_SERVER_PID" 2>/dev/null; then
        kill -HUP "$READONLY_SERVER_PID" 2>/dev/null || true
        wait "$READONLY_SERVER_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

# Restore the replication log.
litestream replicate -once

# Shut down the read-only server and clean up the trap
cleanup
trap - EXIT INT TERM  # Clear the trap before exec replaces the shell

# Start the server properly
exec litestream replicate -exec /gametime/GameTime
