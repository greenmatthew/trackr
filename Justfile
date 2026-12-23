# Trackr — task runner.
#
#   just              list everything
#   just server::up   run a recipe from the server module
#   just mobile::run  ... or the mobile one
#
# Split into modules because the halves have genuinely different toolchains and inner loops:
# the server is Docker and `dotnet watch`, the app is the Android SDK. Recipes that span
# everything stay here. The emulator and the phone have no recipes: they are `droidctl`'s.
#
# Module files live in `just/`. They are not in src/Trackr.Api or src/Trackr.Mobile because
# neither module maps to a single project - `server` covers the API, the web app and the
# compose stacks, and `mobile` covers the MAUI app plus its Core library and tests.
#
# Anything with control flow in it lives in scripts/, not in a recipe. `just` is a place to
# name commands, not a language to write them in, and a shebang recipe is written to a
# temporary file before it runs - so `$1` inside one is not what the caller passed to `just`.
#
# Two things to know before editing these files:
#   - `just` shows the LAST comment line above a recipe as its `--list` description, and
#     echoes any comment left INSIDE a recipe body at run time. So explanations go above the
#     recipe, separated from the one-line description by a blank line.
#   - Recipe lines go to the shell. Never put backticks in an echo: they are command
#     substitution, and an innocent-looking message will run the command it mentions.

mod server 'just/server.just'
mod mobile 'just/mobile.just'
mod docs 'just/docs.just'

# The full listing is short enough to be useful because the modules hold verbs only. The
# individual steps behind them are subcommands of the scripts named below, each of which
# prints its own help when run with no arguments.

_default: help

# Every recipe, in every module.
help:
    @just --list --list-submodules
    @echo ""
    @echo "Lower-level steps live in scripts/, which the recipes above wrap."
    @echo "Run one with no arguments for its own help:"
    @echo ""
    @echo "    scripts/server.sh     the dev stack, its logs and database, and EF migrations"
    @echo "    scripts/board.py      the task board: validate, list, ready, next, new, move, show"
    @echo "    scripts/wiki.sh       the wiki's check, skipped where wikictl is not installed"
    @echo ""
    @echo "The emulator, the phone and the installed app are droidctl's: droidctl --help"
    @echo "The wiki is wikictl's, and CI publishes it: wikictl --help"

# --- everyday workflow ----------------------------------------------------------------------
# The three recipes below are all most sessions need. Everything else is in the modules.

# Every step is safe to re-run: `docker compose up -d` is a no-op when the stack is already
# healthy, and `droidctl up` starts nothing when the emulator is already running.

# Start a working session: dev stack, emulator with a window, app built and launched.
dev:
    just server::up
    droidctl up --window
    just mobile::run
    @echo ""
    @echo "  Web      http://localhost:8000"
    @echo "  API      http://localhost:8080"

# Stop the dev stack and the emulator, keeping the database, images and build output.
stop:
    -just server::down
    -droidctl down
    @echo "Stopped. Data, images and build output are untouched - 'just clean-all' removes those."

# --- whole solution -------------------------------------------------------------------------

# For backend and web only, which needs no Android tooling, use `just server::build`.

# Build every project. Needs the maui-android workload.
build:
    dotnet build Trackr.slnx

# The board, then the wiki and docs: they are the fastest checks and need no Docker, so a broken task
# file or a stale wiki page is reported in seconds rather than after Postgres has been pulled and
# started. The wiki's check is skipped, out loud, where wikictl is not installed.

# The board, the wiki and every test suite. The API tests need Docker; the rest need nothing.
test:
    just board
    just docs::check
    just docs::test
    just mobile::test
    just server::test

# --- the task board -------------------------------------------------------------------------
# The work is tasks/, one file per task, and the directory is its status. The rules are in
# tasks/README.md and the workflow in skill task-board; these recipes name the questions people
# actually ask of it.

# `positional-arguments` so a quoted title reaches the script as one argument: without it,
# `just board new "Two words" ...` would split the title at the space.

# Validate the task board, or run a subcommand: list, new, move, show.
[positional-arguments]
board *ARGS="validate":
    @python3 scripts/board.py "$@"

# The backlog tasks nothing is blocking, lowest id first.
ready:
    @python3 scripts/board.py ready

# The one task to pick up now, and what is already in progress.
next:
    @python3 scripts/board.py next

# What is waiting on you, with each ask spelled out.
waiting:
    @python3 scripts/board.py waiting

# What is done and what is left under one milestone label, e.g. 14 or M7a.
milestone label:
    @python3 scripts/board.py milestone {{ label }}

# Two tiers: `clean` for a stale build, `clean-all` to put the machine back the way it was
# found. The modules have the same pair scoped to themselves - `just server::clean-all` leaves
# the app's build output alone.

# Remove the last build's output. Keeps obj/, so the next build is still incremental.
clean:
    dotnet clean Trackr.slnx

# `dotnet clean` only removes what the last build produced and leaves most of obj/ behind -
# the difference between reclaiming a few hundred MB and reclaiming all 1.4GB. The MAUI
# project alone accounts for about 865MB of it, which is why this is `rm -rf`.
#
# Order matters: the emulator first so nothing holds a port, then Docker, then the host-side
# build output - which is the big one, and is NOT inside any image.
#
# If VS Code is open on the project, empty obj/ directories reappear within seconds: the C#
# Dev Kit watches the workspace and re-runs a design-time restore. That is a few MB of
# project.assets.json, not build output, and nothing has gone wrong. Close the editor first
# if you want the directories to stay gone.

# Remove everything this project put on the machine: containers, volumes, images, build output.
[confirm("This deletes the dev database, this project's Docker images and ~1.4GB of build output. Continue? (y/N)")]
clean-all:
    -droidctl down
    -just server::reset
    -./scripts/server.sh images
    @find . -type d \( -name bin -o -name obj \) -prune -exec rm -rf {} + 2>/dev/null || true
    @echo ""
    @echo "Gone: containers, the dev database, trackr images, and all bin/obj."
    @echo "Kept: the postgres base image (slow to re-pull), the Android SDK, and the"
    @echo "      trackr-s22 AVD. Remove the AVD with: droidctl avd delete"

restore:
    dotnet restore Trackr.slnx

# The Android side is only named, not done: someone working on the backend alone needs none of it.
# `droidctl up` makes the emulator's AVD itself, the first time.

# Everything a fresh checkout needs before anything else will work.
setup:
    dotnet tool restore
    dotnet restore Trackr.slnx
    @echo ""
    @echo "For the Android app you also need droidctl, the Android SDK (droidctl setup installs"
    @echo "it), JDK 17 and the maui-android workload. Check what is present with: just doctor"

# `droidctl doctor` covers the emulator, the SDK and the JDK; the .NET workload is the one part of
# the Android toolchain it does not know. An empty list there is what NETSDK1147 means.

# What is installed and what is running.
doctor:
    -@droidctl doctor
    @echo ""
    -@dotnet workload list
    -@./scripts/server.sh ps
