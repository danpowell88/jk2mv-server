# jk2mv-server

Docker image for a Star Wars Jedi Knight: Jedi Outcast multiplayer server: [JK2MV](https://github.com/mvdevs/jk2mv) 1.4.1 (`jk2mvded`), built from source. Retail 1.02, 1.03 and 1.04 clients (and JK2MV clients) can join.

**No game data is included.** Mount your Jedi Outcast `GameData/base` folder (with `assets0.pk3`, `assets1.pk3`, `assets2.pk3`, `assets5.pk3`) read-only at `/gamedata/base`. The pk3s are linked into a temporary base path at start, so the container works with a read-only root filesystem plus an exec-enabled `/tmp` tmpfs (`--tmpfs /tmp:exec`; the server binary runs from there).

- Runs as an unprivileged user and needs no capabilities.
- `/jk2` is the home path (configs, logs). `base/server.cfg` is created only if missing; it sets voting on and an FFA map rotation.
- GitHub Actions builds `ghcr.io/danpowell88/jk2mv-server:latest` on every push and weekly.

## Run

```sh
docker run -d --name jk2 -p 28070:28070/udp \
  -v /path/to/JediOutcast/GameData/base:/gamedata/base:ro -v /path/to/jk2-data:/jk2 \
  --read-only --tmpfs /tmp:exec --cap-drop=ALL --security-opt=no-new-privileges:true \
  -e HOSTNAME="My JK2 server" ghcr.io/danpowell88/jk2mv-server:latest
```

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `28070` | UDP port |
| `HOSTNAME` | `Jedi Outcast` | Server name |
| `GAMETYPE` | `0` | 0 FFA, 3 duel, 5 team FFA, 7 CTF |
| `START_MAP` | `ffa_bespin` | First map |
| `MAXCLIENTS` | `16` | Player slots |
| `EXTRA_ARGS` | | Extra `+set`/`+exec` arguments |
Server version advertised to retail clients is set by `mv_serverversion` in `server.cfg` (default `1.04`, the GOG/Steam version).

## Server-side mods (e.g. SaberMod)

Put the mod folder in the home path (`/jk2/<Mod>/`, e.g. the contents of [SaberMod](https://github.com/aufau/SaberMod/releases)'s release zip as `/jk2/SaberMod/`) and set `EXTRA_ARGS="+set fs_game <Mod>"`. The mod's own `server.cfg` in that folder is then executed instead of `base/server.cfg`. SaberMod needs `mv_serverversion "1.04"`; set `mv_httpdownloads 0` unless you also forward JK2MV's HTTP download port.

