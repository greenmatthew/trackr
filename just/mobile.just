# The Android app: building it, testing it, running it.
#
# Everything about a device is `droidctl`, which reads .droidctl.toml at the repository root: the
# emulator (`droidctl up`, `down`), the installed app (`launch`, `stop`, `reset`, `logcat`), and
# what is on its screen (`ui`, `tap`, `screenshot`). `droidctl --help` lists it all. Nothing here
# wraps those, and nothing here calls adb.
#
# `just` shows the LAST comment line above a recipe as its `--list` description, and echoes any
# comment left inside a recipe body when it runs. So longer explanations sit above the recipe,
# separated from the one-line description by a blank line.

# Recipes in a module run from the module FILE's directory (just/), not the repository
# root - so every relative path below would be wrong without this.
set working-directory := '..'

# Named after ApplicationId in Trackr.Mobile.csproj, as `app` in .droidctl.toml is.
APK := "src/Trackr.Mobile/bin/Debug/net10.0-android/gg.matthewgreen.trackr-Signed.apk"

_default:
    @just --list mobile

# The emulator must be running: `droidctl up`. `droidctl run` installs, tunnels port 8000 to the
# dev stack, launches, and fails if the app crashes. DROIDCTL_TARGET=phone means the phone instead.

# Build the Debug APK, then install and launch it on the emulator.
run: build
    droidctl run {{ APK }}
    @echo "In the app, the server address is  http://localhost:8000"

# -p:AndroidPackageFormat=apk rather than the default .aab: an APK is what a device installs, and
# a bundle would need bundletool in between for no benefit on a sideload. `droidctl env` is where
# the Android SDK and JDK 17 are; .NET for Android accepts no newer JDK.

# Build the APK, self-contained so it can just be installed. `just mobile::build Release` too.
build configuration="Debug":
    eval "$(droidctl env)" && dotnet build src/Trackr.Mobile -c {{ configuration }} -p:AndroidPackageFormat=apk

# Run the view-model tests. No emulator, no Android SDK, no Docker.
test:
    dotnet test tests/Trackr.Mobile.Tests

# Leaves obj/ alone, which is where nearly all of the MAUI project's bulk lives - see
# `clean-all` for the one that reclaims it.

# Remove the last build's output from the mobile projects.
clean:
    dotnet clean src/Trackr.Mobile
    dotnet clean src/Trackr.Mobile.Core
    dotnet clean tests/Trackr.Mobile.Tests

# Delete the mobile projects' build output entirely - about 865MB.
clean-all:
    @rm -rf src/Trackr.Mobile/bin src/Trackr.Mobile/obj \
            src/Trackr.Mobile.Core/bin src/Trackr.Mobile.Core/obj \
            tests/Trackr.Mobile.Tests/bin tests/Trackr.Mobile.Tests/obj
    @echo "Removed mobile build output."
