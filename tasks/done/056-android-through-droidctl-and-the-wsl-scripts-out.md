---
id: 56
title: Android through droidctl, and the WSL scripts out
milestone: M14
record: docs/decisions/19-droidctl.md
depends_on: []
---

## Goal

The app is driven on an emulator with `droidctl`, the user's own command line for Android devices, from a `.droidctl.toml` in this repository. The emulator, device and app scripts it replaces are deleted, with the WSL, usbipd and Windows parts that this machine no longer has.

## Done when

- [x] `.droidctl.toml` names the emulator, the app and the port reverse, and its default is the
      emulator; the grants are none, on purpose (record 19)
- [x] `scripts/emulator.sh`, `device.sh`, `app.sh`, `lib.sh` and `just/emulator.just` are gone, and
      nothing names them; a docs test fails when a page or a justfile names a script that is not there
- [x] the way to the real phone is `droidctl phone setup`, in one place
      (`wiki/Testing-the-Android-App.md`, section 3)
- [x] `just test` is green
- [x] seen working at the tier the commit's `Verified:` trailer names
- [x] the decision record and the wiki still match the code

## Notes

Asked for by the user on 2026-12-23; droidctl's own side of it is droidctl#32.

**Seen on the emulator** (droidctl 0.62.0, `trackr-s22`, headless, a Debug APK, the stack's db, backend
and frontend), each screen read with `droidctl ui --labels` and most opened as a screenshot:
- First run: *Trackr runs on your own server*. `http://localhost:8000` connected over the port reverse,
  and *Create an account* said the server had none. The new account landed on Home: *Wednesday 23
  December*, *Nothing logged yet*, the three tabs, an *O* avatar.
- Chat: *two eggs and toast*, sent, came back *The local model could not be reached, so this could not
  be read. Check that the ollama service is running.* True: Ollama and its model were not started
  (they are a download of several gigabytes), so no meal was logged and no card seen.
- Trends: *Nothing to summarise yet*. Profile: the email, *localhost*, two-factor off. Signed out to
  the login screen, then signed in again through `http://10.0.2.2:8000`.
- After `droidctl reset`, `just mobile::run` and a sign-in, no crash in the crash buffer.
- Signed in with the backend stopped, the app came back on Home, but after 33 s of a spinner: task 057.

**Not run:** `just dev` whole, since it opens a window on the user's desktop. Its three steps were run
apart, `droidctl up` without `--window`. Nothing was run on a phone.

**This machine's .NET stops two things, and no file here can fix either.** The system's SDK is
11.0.100 with 10.0.116 beside it.
- `just mobile::build` stops at `NETSDK1147`: the `maui-android` workload was installed for the
  10.0.4xx SDK that was here in November. Pinning 10.0.116 with a `global.json` does not help: that SDK
  wants runtime packs 10.0.16 where 10.0.15 are installed, and installing needs root ("Inadequate
  permissions"). The builds here ran with `DOTNETSDK_WORKLOAD_MANIFEST_ROOTS` at a scratch directory
  whose `11.0.100/` links `microsoft.net.sdk.android` and `microsoft.net.sdk.maui` from
  `/usr/share/dotnet/sdk-manifests/10.0.100`. The fix is `sudo dotnet workload install maui-android`.
- The API tests need the ASP.NET Core 10 runtime, which is not installed (`aspnet-runtime-10.0`), so
  `just test` ran with `DOTNET_ROLL_FORWARD=Major`, on ASP.NET Core 11.

**Follow-ups:** 057, the slow offline launch. 048 has the on-screen keyboard it was waiting for, and a
first look. 054's APK name was fixed here.
