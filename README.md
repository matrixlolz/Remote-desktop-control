# Remote Desktop Control (RDP)

Turn a Windows runner into a desktop you reach with **Windows Remote Desktop (`mstsc`)**.
AnyDesk is **not** used.

Two transport modes, picked automatically:

| mode | when | latency | exposure |
|---|---|---|---|
| **Tailscale** | `TS_AUTHKEY` secret set | low (peer-to-peer UDP) | private `100.x` IP |
| **bore** | no `TS_AUTHKEY` | higher (public TCP relay) | public port |

Tailscale is strongly recommended — it's the difference between "laggy" and "usable".

## What `rdp.ps1` does

1. Enables Remote Desktop (Terminal Server, firewall, NLA off).
2. Creates a dedicated local user `rdpuser`.
3. Sets a high-performance power plan, disables sleep.
4. **Tailscale mode:** installs Tailscale, `tailscale up --authkey …`, reads the `100.x` IP.
   **bore mode:** downloads `bore`, tries ports `48621–48625`, keeps the tunnel.
5. Prints `host / user / pass` to the workflow **step summary** and keeps the runner alive.

## Quick start

1. (Recommended) add repo secret **`TS_AUTHKEY`** with a Tailscale auth key (`tskey-…`).
2. **Actions → RDP → Run workflow.**
3. Open the run → **Summary** → read `host=…`, `user=…`, `pass=…`.
4. `Win+R` → `mstsc` → paste the host → enter `rdpuser` + password.

### Tailscale path
On your PC: install Tailscale, log in to the same tailnet, then `mstsc` to the printed `100.x:3389`. No public port.

### bore path
`mstsc` to `bore.pub:PORT` or the printed `IP:PORT`.
Some ISPs hijack `bore.pub` — always use the **IP:PORT** if the name times out.

## Low-latency `.rdp` (do this)

1080p/32-bit over a relay is the main reason it feels slow. Use a tuned file:

```ini
full address:s:IP:PORT
username:s:rdpuser
desktopwidth:i:1280
desktopheight:i:720
session bpp:i:16
compression:i:1
networkautodetect:i:1
bandwidthautodetect:i:0
connection type:i:2
disable wallpaper:i:1
disable full window drag:i:1
disable menu anims:i:1
disable themes:i:1
disable cursor setting:i:1
bitmapcachepersistenable:i:1
audiomode:i:2
redirectclipboard:i:0
```

- 1280×720 + 16-bit + no wallpaper/animations cuts pixels and paint work.
- **persistent bitmap cache** is the biggest single win on a weak link.

## Credentials

| field | value |
|---|---|
| user | `rdpuser` |
| password | `Rd-Whop!2026` (override with `RDP_PASS` / secret) |

## Security

- **bore mode exposes RDP on a public port.** Strong password, short-lived runs.
- **Tailscale mode is private** — no public port; only your tailnet can reach it.
- The runner is disposable; don't store anything sensitive.

## Limitations

- 6-hour cap; box and session die with it.
- Use `rdpuser`; logging in as `runneradmin` can displace the runner and kill the job.
- CPU-only hosted runner (no GPU).
- bore mode fails if all listed ports are busy — re-run.

## Files

| file | purpose |
|---|---|
| `rdp.ps1` | RDP enable + user + Tailscale/bore + keep-alive |
| `show.bat` | wrapper → `rdp.ps1` |
| `.github/workflows/rdp.yml` | **active** workflow |
| `yml/Remote-desktop-control.yml` | legacy copy (not executed) |
| `setup.py`, `Downloads.bat`, `loop.py`, `loop.bat` | legacy LiteManager/keep-alive, unused |

## Rollback

Previous AnyDesk version: tag **`backup-pre-rdp`**.

```
git checkout backup-pre-rdp
```
