# Remote Desktop Control (RDP)

Spin up a Windows runner and connect with **Windows Remote Desktop Connection (`mstsc`)**.

> AnyDesk is **no longer used**. This repo is RDP-only now.

## How it works

1. Enables Remote Desktop on the runner (Terminal Server, firewall rule, NLA off).
2. Creates a dedicated local user `rdpuser` with a password.
3. Tunnels TCP `3389` out through `bore.pub` (`rdp.ps1` tries a short list of ports and picks a free one).
4. Keeps the runner alive until the 6‑hour cap.
5. Prints the connection details into the workflow **step summary**.

## Quick start

1. **Actions** → **RDP** → **Run workflow**.
2. Open the run → **Summary** → read `host=…`, `user=…`, `pass=…`.
3. On Windows: `Win+R` → `mstsc` → **Computer:** `bore.pub:PORT` (or the printed `IP:PORT`) → enter `rdpuser` + password.

## Credentials

| field | value |
|---|---|
| user | `rdpuser` |
| password | `Rd-Whop!2026` (override with `RDP_PASS` env / repo secret) |
| host | `bore.pub:PORT` or `IP:PORT` from the run summary |

## DNS caveat (important)

Some ISPs/DNS resolvers hijack `bore.pub` to a dead IP. If `bore.pub:PORT` times out:

- use the **`IP:PORT` printed in the run summary** (that's the real `bore.pub` address), or
- resolve `bore.pub` via `1.1.1.1` / `8.8.8.8`, or
- add `159.223.110.159 bore.pub` to `C:\Windows\System32\drivers\etc\hosts`.

`mstsc` accepts `IP:PORT` directly, so the IP always works.

## Security

- RDP is exposed on a **public** `bore.pub` port. Use a strong password and short-lived runs.
- For a private setup, put **Tailscale** in front of RDP (private `100.x` IP, no public port).
- The runner is disposable; don't put anything sensitive on it.

## Limitations

- **Ephemeral:** dies at the 6‑hour cap.
- **Sessions:** use `rdpuser`. Logging in as `runneradmin` can displace the runner's own session and kill the job.
- **CPU only:** no GPU on GitHub-hosted runners.
- **One tunnel port per run:** if all ports in the list are busy, the job fails; re-run.

## Files

| file | purpose |
|---|---|
| `rdp.ps1` | enable RDP + create `rdpuser` + bore tunnel + keep-alive |
| `show.bat` | thin wrapper that runs `rdp.ps1` |
| `.github/workflows/rdp.yml` | **active** workflow |
| `yml/Remote-desktop-control.yml` | legacy copy (not executed) |
| `setup.py`, `Downloads.bat`, `loop.py`, `loop.bat` | legacy LiteManager / keep-alive, unused by the RDP workflow |

## Rollback

The previous AnyDesk version is preserved at tag **`backup-pre-rdp`**:

```
git checkout backup-pre-rdp
```

## License

MIT — see `LICENSE`.
