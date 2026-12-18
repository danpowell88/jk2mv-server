#!/bin/sh
# Link the retail assets*.pk3 and the JK2MV files into a base path, keep configs in /jk2, run jk2mvded.
set -eu
BASE=/tmp/jk2-base
mkdir -p "$BASE/base" /jk2/base
for f in /gamedata/base/* /gamedata/Base/*; do
  [ -f "$f" ] || continue
  n=$(basename "$f")
  case "$(echo "$n" | tr 'A-Z' 'a-z')" in *.pk3) ln -sf "$f" "$BASE/base/$n" ;; esac
done
ls "$BASE"/base/*.pk3 >/dev/null 2>&1 || { echo "No .pk3 files under /gamedata/base (mount your Jedi Outcast GameData/base folder there)." >&2; exit 1; }
for f in /opt/jk2mv/*; do
  case "$f" in *.pk3|*.so) cp -f "$f" "$BASE/base/" ;; *) cp -f "$f" "$BASE/" ;; esac
done
BIN=$(ls "$BASE"/jk2mvded* | head -1)
[ -e /jk2/base/server.cfg ] || cp /opt/server.cfg /jk2/base/server.cfg
cd "$BASE"
exec "$BIN" +set fs_basepath "$BASE" +set fs_homepath /jk2 +set dedicated 2 +set net_port "$PORT" \
  +set sv_hostname "$HOSTNAME" +set sv_maxclients "$MAXCLIENTS" +set g_gametype "$GAMETYPE" \
  +exec server.cfg ${EXTRA_ARGS} +map "$START_MAP"
