# Testing the Android App

Three tiers, and only the first two can be automated. It is worth being explicit about which
one a claim of "it works" rests on — *the APK builds* and *the app runs* are very different
statements, and the gap between them has already hidden two real bugs.

## 1. View-model tests

```bash
just mobile::test
```

Plain xUnit against `Trackr.Mobile.Core`. No device, no emulator, no Android SDK, no Docker —
they run in about a tenth of a second. Most logic should be covered here.

This is the entire reason `Trackr.Mobile.Core` is a separate project from `Trackr.Mobile`.

## 2. The emulator

`droidctl` runs it — see [Development Environment](Development-Environment.md). `.droidctl.toml` at the
repository root says which emulator, which app and which port, so no command here needs to:

```bash
droidctl up            # boot it, headless; safe to repeat
just mobile::run       # build, install, tunnel port 8000 and launch
droidctl down
```

It is a Galaxy S22+'s screen on Android 16, as the AVD `trackr-s22`, which the first `droidctl up`
makes. `droidctl up --window` boots it with a window on the desktop instead, and so does `just dev`.
`droidctl avd wipe` makes it a factory-fresh device and `droidctl avd delete` removes it, once it is
down. When it will not start, `droidctl doctor` says what this machine lacks.

### Driving it from the command line

```bash
droidctl ui --labels               # what the screen says, a line each, with where to tap
droidctl tap --text 'Sign in'
droidctl type 'owner@example.test'  # into the field with the focus: tap it first
droidctl key ESCAPE                # closes the on-screen keyboard, which covers what is under it
droidctl wait --text Home          # after a tap that changes the screen
droidctl screenshot --max-width 540  # prints the file's path
droidctl logcat --app              # the app's log, crashes included
```

The app's own `ILogger` output is the tag `DOTNET`: `droidctl logcat --tags DOTNET`.

**Prefer `droidctl ui` over screenshots for assertions.** It reads the view hierarchy, so it can
confirm a specific label's *text* instead of leaving pixels to be read back.

### Reaching the dev stack

On the emulator and on a phone alike, the server address to type in the app is:

```text
http://localhost:8000
```

`droidctl run`, which `just mobile::run` ends in, makes the device's own port 8000 this machine's,
over adb. The tunnel goes with a reboot or a dropped connection, and `droidctl reverse` sets it up
again. The emulator also reaches the stack without it, at `http://10.0.2.2:8000`, its fixed alias
for the host's loopback; a phone does not. Plain HTTP works only because Debug builds ship a narrow
cleartext exception for exactly these addresses — see [Building](Building.md).

### A full manual pass

Worth doing after any auth or navigation change:

1. `droidctl reset` — back to first-run setup.
2. Enter `http://localhost:8000`, connect.
3. Sign in. On an empty database, use *No account yet? Create one* and claim the server from
   the app itself; otherwise sign in with an existing account.
4. Confirm it lands on **Home** with the three tabs along the bottom, and that the launch did
   not flicker through another screen on the way.
5. Tap the avatar at the top right. Profile opens *with a back arrow*, and shows the email the
   server returned. Go back; you should return to the tab you came from.
6. *Change picture*, choose an image. The circle becomes the photo in **both** places — the
   profile and the title bar — without a relaunch. *Remove* puts the initials back, also in
   both.
7. `droidctl stop` then `droidctl launch` — it must land on **Home, not login**,
   with the picture still there.
8. Sign out; confirm it returns to login with the server address retained.

Steps 7 and 8 are the ones that matter, for different reasons. Step 7 exercises the secure
token store, the bearer handler and the API's token scheme together, and nothing below this
tier can. Step 8 is a privacy check as much as a navigation one: signing out must empty the
local database, not merely stop drawing it.

### Checking the offline path

The app keeps the account and the picture locally so it opens without a network. Worth a look
after anything touching `AuthSession` or the local store:

```bash
docker stop trackr-dev-backend-1
droidctl stop && droidctl launch
droidctl wait --text Home --timeout 60
```

It must open **signed in**, on Home, with the avatar drawn from disk — not on the login
screen. Signing someone out because their phone has no signal is the bug this prevents. Then:

```bash
docker start trackr-dev-backend-1
```

To look at what is actually stored, read the database off the device — this is also the check
that SQLite's native library really loaded, which a successful build does not prove:

```bash
droidctl shell -- run-as gg.matthewgreen.trackr cat files/trackr.db > /tmp/trackr.db
sqlite3 /tmp/trackr.db 'PRAGMA user_version; SELECT email FROM account;'
```

A rejected session is different from an unreachable one and must still sign you out. There is
no convenient way to force that from the emulator; changing the account's password on the web
app rolls the security stamp and does it.

### Testing the offline queue

**Stop a container; do not use airplane mode.** The emulator reaches the dev server over adb, or
through `10.0.2.2`, which is the host: neither is a network, and both stay reachable in airplane
mode while Android reports no connection at all. Stopping the container is the only way to make the
server genuinely unreachable from the app:

```bash
docker stop trackr-dev-frontend-1
```

Then, in the app: **Chat → `+` → Had it again**. The list is served from the phone, with a
sentence above it saying so — give it 10–15 seconds, since the HTTP client retries before it
gives up. Pick something, tap **Save**, and the card should read *Saved on this phone - waiting
to send* rather than *Saved to your log*. Home then carries a banner naming the meal and saying
it is not in today's total.

```bash
droidctl shell -- "run-as gg.matthewgreen.trackr sqlite3 files/trackr.db \
  'SELECT summary, attempts, rejected FROM outbox;'"
```

Start the container again and return to Home: the banner goes, the total moves, and the stored
entry carries the time the card was **approved**, not the time it was delivered.

```bash
docker start trackr-dev-frontend-1
```

Sending the same meal twice is not a duplicate — the server de-duplicates on the request's
client id — so a flush interrupted half-way is safe to repeat. `docs/decisions/18-offline.md`
has the reasoning.

## 3. A physical phone

Required for camera work, and the only real check of the reverse-proxy path.

```bash
droidctl phone setup                       # once: by cable or Wi-Fi, one short step at a time
DROIDCTL_TARGET=phone just mobile::run     # build, install, tunnel and launch there
droidctl --target phone ui --labels        # any command above, on the phone
```

`droidctl phone setup` is the whole of connecting one. Run it again whenever the phone does not
answer: it says the one thing that is in the way. No command reaches the phone unless it is named,
so the emulator can stay up beside it.

The dev stack is at `http://localhost:8000` there too, so there is no LAN address to work out and no
TLS to arrange. To check the **reverse-proxy path** instead, point the app at your deployed HTTPS
server; the cleartext exception does not cover your LAN.

**If you last installed a build from before the package was renamed** to
`gg.matthewgreen.trackr`, remove the old one first. Android treats a changed application ID as
a different app, so the two would otherwise sit side by side:

```bash
droidctl --target phone uninstall dev.trackr.app
```

The saved server address and stored token do not survive the change — they live in storage
keyed by package name — so the app starts again at first-run setup. A password manager entry
for the old ID needs repointing as well.
