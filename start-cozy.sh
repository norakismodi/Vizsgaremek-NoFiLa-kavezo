#!/usr/bin/env bash
# Local development/demo only; creates a separate DB, never modifies an existing project database.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"
D="$HOME/.local/share/cozy-cup-integration"
mkdir -p "$D"; chmod 700 "$D"
if [ -z "${JAVA_HOME:-}" ]; then
    export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
fi
export PATH="$JAVA_HOME/bin:$PATH"
for cmd in java mariadbd mariadb mariadb-admin mariadb-install-db python3 curl; do
    command -v "$cmd" >/dev/null || { echo "Hiányzó program: $cmd"; exit 1; }
done
java -version 2>&1 | head -1 | grep -q '"21\.' || { echo "Java 21 szükséges (JAVA_HOME)."; exit 1; }
if [ ! -d "$D/data" ]; then
    mkdir "$D/data"
    mariadb-install-db --no-defaults --datadir="$D/data" --auth-root-authentication-method=socket --auth-root-socket-user="$(id -un)" --skip-test-db >"$D/init.log" 2>&1
fi
if ! mariadb-admin --no-defaults --socket="$D/mysql.sock" ping >/dev/null 2>&1; then
    nohup mariadbd --no-defaults --datadir="$D/data" --socket="$D/mysql.sock" --pid-file="$D/mysql.pid" --port=3307 --bind-address=127.0.0.1 --log-error="$D/mysql.log" </dev/null >/dev/null 2>&1 &
    for i in $(seq 1 40); do
        if mariadb-admin --no-defaults --socket="$D/mysql.sock" ping >/dev/null 2>&1; then break; fi
        sleep .25
    done
    mariadb-admin --no-defaults --socket="$D/mysql.sock" ping >/dev/null || { echo "MariaDB nem indult el: $D/mysql.log"; exit 1; }
fi
if [ ! -f "$D/app.env" ]; then
    mariadb --no-defaults --socket="$D/mysql.sock" < database/cozy_cup_integration.sql
    python3 - <<'PY'
import os,secrets,pathlib,subprocess
d=pathlib.Path.home()/'.local/share/cozy-cup-integration'
pw=secrets.token_hex(24)
sql=f"CREATE USER 'cozy_app'@'127.0.0.1' IDENTIFIED BY '{pw}'; GRANT SELECT, INSERT, UPDATE, DELETE ON cozy_cup_integration.* TO 'cozy_app'@'127.0.0.1';"
subprocess.run(['mariadb','--no-defaults','--socket='+str(d/'mysql.sock')],input=sql,text=True,check=True)
fd=os.open(d/'app.env',os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600)
with os.fdopen(fd,'w') as f:f.write('COZY_DB_PASSWORD='+pw+'\n')
PY
fi
if [ -r "$D/spring.pid" ]; then
    pid=$(cat "$D/spring.pid")
    if [ -r "/proc/$pid/cmdline" ] && tr '\0' ' ' < "/proc/$pid/cmdline" | grep -q 'target/backend-0.0.1-SNAPSHOT.jar' && [ "$(readlink "/proc/$pid/cwd")" = "$ROOT/backend/backend" ]; then
        if curl -fsS http://127.0.0.1:8080/api/auth/me >/dev/null; then
            echo "Cozy Cup már fut: http://127.0.0.1:8080"; exit 0
        fi
        echo "A Cozy Cup folyamat még fut, de nem válaszol: $D/spring.log"; exit 1
    fi
fi
cd backend/backend
bash mvnw -DskipTests package
set -a; . "$D/app.env"; set +a
nohup java -jar target/backend-0.0.1-SNAPSHOT.jar > "$D/spring.log" 2>&1 </dev/null & echo $! > "$D/spring.pid"
for i in $(seq 1 60); do
    if curl -fsS http://127.0.0.1:8080/api/auth/me >/dev/null 2>&1; then
        echo "Cozy Cup: http://127.0.0.1:8080"; exit 0
    fi
    sleep .5
done
echo "A Spring Boot nem indult el: $D/spring.log"; exit 1
