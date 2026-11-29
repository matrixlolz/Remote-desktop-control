<div align="center">

# Remote Desktop Control

**Boot a Windows desktop inside a GitHub Actions runner and connect to it from
anywhere with AnyDesk or LiteManager.**

[![GitHub Actions](https://img.shields.io/badge/Powered%20by-GitHub%20Actions-2088FF?style=for-the-badge&logo=github-actions&logoColor=white)](https://github.com/features/actions)
[![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/matrixlolz/Remote-desktop-control)
[![Python](https://img.shields.io/badge/Python-3.x-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://python.org)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

</div>

---

> ### ⚠️ Read before using
>
> This runs a general-purpose Windows desktop on GitHub Actions runners, which
> GitHub provides for CI/CD. That is a violation of the GitHub Terms of Service
> and can get an account suspended, plus it consumes your included Actions
> minutes. The runner also gets a **known, static password** and is exposed to the
> internet through a third-party remote-access tool.
>
> It is published as a learning/automation exercise. Do not run it on an account
> you depend on.

---

## What this is

A set of batch scripts and two Python helpers that, together with a GitHub
Actions workflow, do the following on a fresh `windows-latest` runner:

1. Install the prerequisites and a pile of desktop extras.
2. Install **LiteManager Pro** and drive its GUI installer with PyAutoGUI.
3. Read the LiteManager ID off the clipboard and append it to `show.bat`.
4. In `show.bat`, install and start **AnyDesk**, read its ID, set a full-access
   password, and print the ID to the job log.
5. Keep the job alive with `loop.py`.

AnyDesk is the path that `show.bat` actually reports, so that is what you connect
with. The LiteManager setup runs first and is left installed as a fallback.

---

## Requirements

| | |
|---|---|
| Account | GitHub account with Actions enabled |
| Local client | [AnyDesk](https://anydesk.com/) (or LiteManager Pro if you use the fallback) |
| Everything else | installed on the runner by the scripts |

`choco` (Chocolatey) is pre-installed on GitHub's Windows runners, which is why
`show.bat` can call `choco install anydesk` directly.

---

## Usage

### 1. Move the workflow into place

The workflow ships at `yml/Remote-desktop-control.yml`. GitHub only executes
workflows from `.github/workflows/`, so in your fork:

```bash
mkdir -p .github/workflows
git mv yml/Remote-desktop-control.yml .github/workflows/Remote-desktop-control.yml
git commit -m "enable workflow"
git push
```

### 2. Trigger it

GitHub → **Actions** → **Windows - Matrix** → **Run workflow**.

The job runs three steps:

| Step | Runs | What happens |
|---|---|---|
| Downloading & Installing Essentials | `Downloads.bat` | installs LiteManager + extras, then runs `setup.py` |
| Connect to LiteManager | `show.bat` | installs AnyDesk, prints its ID and password |
| Time Counter | `loop.bat` | fetches and runs `loop.py` (blocking) |

### 3. Connect

Read the **Connect to LiteManager** step's log. It ends with:

```text
Windows Cloud PC ID is: <anydesk-id>
Windows Cloud Password: iblamematrix
You can login now!
```

Open AnyDesk, enter that ID, and use `iblamematrix` as the password.

### Credentials used

| What | Value | Where it is set |
|---|---|---|
| Windows user | `runneradmin` | GitHub runner default |
| Windows password | `iblamematrix` | `net user runneradmin iblamematrix` in `Downloads.bat` |
| AnyDesk full-access password | `iblamematrix` | `echo iblamematrix \| anydesk.exe --set-password _full_access` in `show.bat` |
| LiteManager password (typed into the installer) | `IblameM4trix` | `password = "IblameM4trix"` in `setup.py` |
| LiteManager password (echoed to `show.bat`) | `iblamematrix` | `password_echo` in `setup.py` |

---

## Project structure

```
Remote-desktop-control/
├── yml/
│   └── Remote-desktop-control.yml   # workflow (inactive until moved to .github/workflows/)
├── Downloads.bat                    # installs LiteManager, vcredist, Telegram, WinRAR, VM-QuickConfig
├── setup.py                         # PyAutoGUI: clicks through the LiteManager installer, saves the ID
├── show.bat                         # installs AnyDesk, prints its ID + password
├── loop.bat                         # installs psutil, fetches and runs loop.py
├── loop.py                          # keep-alive loop + CPU logger
├── .gitignore
├── LICENSE                          # MIT
└── README.md
```

### `setup.py`

A fixed list of screen coordinates clicked in order, with three special cases:

- the two "type password" clicks also `typewrite()` the LiteManager password,
- the "select all" click is a right-click,
- every click at `(610, 531)` additionally starts `ROMServer.exe /start`.

Afterwards it reads `pyperclip.paste()` and appends `LiteManager ID: ...` to
`show.bat`.

### `loop.py`

Every 10 seconds it kills any process named in `included_processes`
(`['CTFarm.exe']`) and appends the names of processes above 50 % CPU to
`<hostname>.txt`. It does not extend GitHub's job timeout — it just keeps the
step busy and logs noisy processes.

---

## Notes & limitations

- **Fixed pixel coordinates.** `setup.py` and `show.bat` both click absolute
  positions (`249,203`, `397,437`, `143,487`, …). They only work at the runner's
  default resolution with the installer UI in its original layout. If the vendor
  changes a dialog, the automation silently clicks the wrong thing.
- **AnyDesk path may not match the installed package.** `show.bat` installs the
  `anydesk` Chocolatey package but reads the ID from
  `C:\ProgramData\chocolatey\lib\anydesk.portable\tools\AnyDesk.exe`, which is
  the `anydesk.portable` package. If the ID loops on `START_ANYDESK`, that path
  is the reason.
- **LiteManager password mismatch.** `setup.py` types `IblameM4trix` into the
  installer but reports `iblamematrix` to `show.bat`. Try both.
- **`timeout-minutes: 9999`** is above GitHub's 6-hour job cap, so the real limit
  is 6 hours regardless.
- **Everything is ephemeral.** When the job ends, the machine and anything on it
  are gone.
- **Static credentials.** Every value in the table above is in the repository.
  The only thing protecting the desktop is the AnyDesk ID, which is random.
- **Documentation-only changes.** Code, config and workflow files are unchanged;
  this README was rewritten to match what the scripts actually do.

---

## Contributing

PRs welcome — particularly replacing the coordinate-based automation with
UI Automation / element lookup, which would make this survive installer updates.

## License

MIT — see [LICENSE](LICENSE).

---

<div align="center">

**Built by [matrixlolz](https://github.com/matrixlolz)**

</div>
