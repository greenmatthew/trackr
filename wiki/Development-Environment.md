# Development Environment

## Prerequisites

| For | You need |
| --- | --- |
| Backend and web app | .NET 10 SDK, the ASP.NET Core 10 runtime, Docker |
| Building the Android app | ...plus the `maui-android` workload, the Android SDK, and **JDK 17** |
| Running it | ...plus `droidctl`, and `/dev/kvm` readable and writable for the emulator |

`just doctor` checks the Android side and says what is missing.

### droidctl

The author's own command line for Android emulators and phones, and what every command here about a
device goes through. It installs the Android SDK, and its emulator is described by `.droidctl.toml`:

```bash
droidctl setup      # the SDK, the emulator and its system image; it shows the licences first
droidctl doctor     # what this machine still lacks, each with its fix
```

Without it, `just server::up`, the tests and [building the APK by hand](Building.md) all still work.

### The maui-android workload

```bash
sudo dotnet workload install maui-android
```

A workload belongs to one SDK version band. When the system's .NET SDK moves to another, builds
stop at `NETSDK1147` until it is installed again — see [Troubleshooting](Troubleshooting.md).

### JDK 17 specifically

.NET for Android does not accept newer JDKs, and fails with errors that never mention the
version — a machine with only JDK 21 or 25 will produce something baffling. Install 17
alongside whatever else you have; nothing needs to be uninstalled.

### Environment variables

The Android toolchain is not on the ambient `PATH`. The `just` recipes find it themselves; to run
its tools by hand:

```bash
eval "$(droidctl env)"     # ANDROID_HOME, JAVA_HOME and PATH
```

## Task runner

Everything is wrapped in [`just`](https://just.systems). Most sessions need three recipes:

```bash
just dev        # dev stack + emulator with a window + app built, installed, launched
just stop       # stop both, keeping data, images and build output
just clean-all  # also delete the dev database, this project's images and ~1.4GB of bin/obj
```

`just dev` is safe to re-run — `docker compose up -d` is a no-op on a healthy stack and
`droidctl up` starts nothing when the emulator is already running.

Everything else lives in modules. Bare `just` lists the top level and names them; `just
mobile` lists that one.

```bash
just server::watch          # hot-reload loop on http://localhost:5277
./scripts/server.sh logs backend
just server::reset          # drop the dev database only
./scripts/server.sh migration add AddFoodItems
droidctl up                 # the emulator, headless
just mobile::run            # build the app, install and launch it there
wikictl fix --format human  # after an edit to wiki/, which CI publishes on a push
just test                   # every suite
```

### Where the logic lives

`just` holds verbs — build, run, test, clean, up, down. Every individual step behind them is a
subcommand of a script in `scripts/`:

| Script | Covers |
| --- | --- |
| `scripts/server.sh` | The dev stack — up, down, reset, logs, ps, health, images, and EF migrations |
| `scripts/board.py` | The task board |
| `scripts/wiki.sh` | The wiki's check, with the author's own `wikictl` — skipped where that is not installed |

Run any of them with no arguments for its own help. `just help` lists every recipe and names the
scripts. The emulator, a phone and the installed app are `droidctl`'s: see
[Testing the Android App](Testing-the-Android-App.md).

The split is deliberate: `just` is for naming commands, and a shebang recipe is written to a
temporary file before it runs — so `$1` inside one is not what the caller passed to `just`,
which makes recipes a poor place for anything that branches or takes input.

## The development stack

```bash
just server::up
```

| URL | What |
| --- | --- |
| <http://localhost:8000> | the web app, via nginx — static files plus the `/api/` proxy |
| <http://localhost:8080> | the API directly, bypassing nginx |
| `localhost:5433` | Postgres — user/password/db `trackr` / `trackr_dev` / `trackr` |

Port 5433 rather than 5432 so it does not collide with a local Postgres. The credentials are
throwaway by design; never point this stack at real data.

`/openapi/v1.json` is served in Development only.

### Hot reload

For web and backend work, run only Postgres in a container and the app from the SDK:

```bash
just server::watch
```

In `Debug` the API also serves the Blazor app, so you get the same single origin as
production on one port — <http://localhost:5277>.

## Disk usage

Two things worth knowing before wondering where the space went:

- **Most of it is not in Docker.** Host-side build output is around 1.4 GB — `Trackr.Mobile`
  alone is ~865 MB — against ~230 MB of images. Removing images does not touch it.
  `just clean-all` takes both, along with the dev database. (`just clean` is the cheap tier —
  a plain `dotnet clean`, which leaves `obj/` and so reclaims almost none of this.)
- **Empty `obj/` directories reappear seconds after a clean** if VS Code is open. The C# Dev
  Kit watches the workspace and re-runs a design-time restore. That is a few MB of
  `project.assets.json`, not build output, and nothing has gone wrong.
