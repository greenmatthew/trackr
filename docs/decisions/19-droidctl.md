# Android through droidctl

Task 056, 2026-12-23. The user's projects each had their own copy of the same Android scripts, and
they wrote `droidctl`, one command line for emulators and phones, to replace them all. Trackr's were
written for WSL — `usbipd`, WSLg, Debian's older `adb` — which this machine no longer runs.

## Decided

- **`droidctl` for everything about a device, and nothing here wraps it.** `scripts/emulator.sh`,
  `device.sh`, `app.sh`, `lib.sh` and the `just emulator` module are gone, about 750 lines. An alias
  such as `just emulator::up` for `droidctl up` would be one more name to keep in step, and hide the
  flags and `--help` of the real one.
- **`just` keeps what spans more than the device.** `mobile::build` is `dotnet build` with
  `droidctl env`'s SDK and JDK 17; `mobile::run` is that, then `droidctl run`; `dev` and `stop` add
  the dev stack. `dev` boots the emulator with `--window`, because it is the user's own command.
- **The emulator is the default target and the phone never is.** A command that names no target
  cannot reach the user's real phone. The old `ensure` took whatever single device was attached.
- **One server address, `http://localhost:8000`, on the emulator and the phone.** `droidctl run` makes
  the device's port this machine's (`reverse` in `.droidctl.toml`), and the Debug cleartext exception
  already covered it. `10.0.2.2` still works on the emulator, and only there.
- **No `grant`.** The camera is the app's only run-time permission, and asking for it when a photo is
  taken is part of the flow; a permission given in advance would hide it.
- **The emulator is a Galaxy S22+'s screen**, `droidctl`'s own profile, where it was a Pixel 6's: it is
  the phone the app is for. It also shows the on-screen keyboard, which the old one hid (task 048).
- **The build names no .NET SDK.** A `global.json` pinning .NET 10 was tried and left out: it makes no
  build work that did not. The `maui-android` workload is the machine's, one per SDK version band, and
  no file in a repository supplies it ([Troubleshooting](../../wiki/Troubleshooting.md)).

## Kept honest by

`tests/Trackr.Docs.Tests` fails when a page, `CLAUDE.md`, the manager's file or a skill names a
script under `scripts/` or a `just` recipe that does not exist. The deletion above touched some
sixty mentions, and the old test read neither the scripts' names nor the files under `.claude/`.

## Left open

- **The dev stack's model.** `just server::up` pulls Ollama and a 2.4 GB model. Sign-in, Home and
  everything but reading a meal work without them.
