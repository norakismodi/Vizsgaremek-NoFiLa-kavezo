#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
D="$HOME/.local/share/cozy-cup-integration"
if [ -r "$D/spring.pid" ]; then
    pid=$(cat "$D/spring.pid")
    if [ -r "/proc/$pid/cmdline" ] && tr '\0' ' ' < "/proc/$pid/cmdline" | grep -q 'target/backend-0.0.1-SNAPSHOT.jar' && [ "$(readlink "/proc/$pid/cwd")" = "$PWD/backend/backend" ]; then
        kill "$pid"
        for i in $(seq 1 30); do if ! kill -0 "$pid" 2>/dev/null; then break; fi; sleep .2; done
    fi
fi
if mariadb-admin --no-defaults --socket="$D/mysql.sock" ping >/dev/null 2>&1; then
    mariadb-admin --no-defaults --socket="$D/mysql.sock" shutdown
fi
echo "A Cozy Cup helyi kiszolgálói leálltak; az adatbázis megmaradt."
