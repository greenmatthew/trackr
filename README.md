# Trackr

A self-hosted personal nutrition tracker with a chat-first interface. You log meals by typing
what you ate — and optionally attaching a photo — into a chat on your phone; the server works
out the nutrition and asks you to confirm before saving anything.

The product is an **Android app**. The website is account and administration only.

Food photos never leave your server: barcodes are decoded locally and images go only to an AI
model running in a container of your own. The only thing that goes out to the internet is a
barcode number, looked up against [Open Food Facts](https://world.openfoodfacts.org/).

> **Status:** meal logging works end to end — the chat, photos, the confirmation card, the day's
> totals, trends, daily targets and logging with no connection — verified on the emulator, not yet
> on a physical phone. What is left is on the [task board](tasks/README.md).

## Layout

```
src/Trackr.Api/            ASP.NET Core Web API          + Dockerfile
src/Trackr.Web/            Blazor WebAssembly, accounts  + Dockerfile + nginx.conf
src/Trackr.Mobile/         .NET MAUI Android app          (the product)
src/Trackr.Mobile.Core/    Its view models and API client (testable without Android)
src/Trackr.Shared/         DTOs referenced by all of the above
tests/                     API integration, view-model and documentation-drift tests
docker/                    Compose stacks and .env.example
just/                      Task-runner recipes
wiki/                      The project wiki — edited here, published from here
docs/decisions/            Why each milestone was built the way it was
tasks/                     The task board: one file per task, the directory is the status
```

One repository on purpose: `Trackr.Shared` is a project reference rather than a published
package or a generated client, so a contract change is one commit rather than three. The wiki
is here for the same reason — a flag and the page documenting it change together.

## Getting started

Requires the .NET 10 SDK and Docker. The Android app also needs the `maui-android` workload,
the Android SDK and **JDK 17** to build, and `droidctl` to run. `just doctor` says what is missing,
and [Development Environment](wiki/Development-Environment.md) how to get it.

```bash
just dev        # dev stack + emulator + the app, built and launched
just stop       # stop both, keeping data and build output
just clean-all  # also delete the dev database, images and build output
```

`just dev` is safe to re-run, so it doubles as "make sure everything is up". Then:

1. **Create an account.** On an empty database the first account claims the server, and
   registration closes permanently afterwards. Do it either at <http://localhost:8000> or
   from the app's own sign-in screen — *No account yet? Create one*. Skipping this step is
   the usual reason a first login fails.
2. **In the app, enter the server address `http://localhost:8000`.** `just dev` has tunnelled
   that port from the emulator to your machine.
3. **Sign in.**

`just` on its own lists the top-level recipes and names the modules; `just mobile` lists one
of them.

## Documentation

| | |
| --- | --- |
| [Self-Hosting](wiki/Self-Hosting.md) | Deploying behind your reverse proxy |
| [Configuration](wiki/Configuration.md) | Every environment variable |
| [Accounts and 2FA](wiki/Accounts-and-2FA.md) | Invites, authenticator apps, recovery codes |
| [Backup and Restore](wiki/Backup-and-Restore.md) | What to back up, and what breaks if you miss part |
| [Troubleshooting](wiki/Troubleshooting.md) | Symptoms and their usual causes |
| [Development Environment](wiki/Development-Environment.md) | Toolchain and the dev stack |
| [Building](wiki/Building.md) | Backend, web app and the Android APK |
| [Testing the Android App](wiki/Testing-the-Android-App.md) | Emulator and physical device |

CI publishes these pages to the project's wiki on Gitea, and the author to the one on GitHub, by
hand. Edit them here — a change made in either wiki's web UI stops the next publish to it until it is
carried into `wiki/`.

[CLAUDE.md](CLAUDE.md) is the project brief: what is being built, what is locked in, and why.
[docs/decisions/](docs/decisions/) records the reasoning behind each milestone.

## License

Free software. Copyright © 2026 Matthew Green, licensed under
[AGPL-3.0-or-later](LICENSE).

**Run it, modify it, self-host it** — for yourself, your household or your company. Nothing
to ask and nothing to pay.

The AGPL adds one obligation that an ordinary GPL does not: if you modify Trackr and let
other people use it **over a network**, those users are entitled to your modified source.
Running an unmodified copy, or a modified one only you use, carries no such duty.

The same licence as [Immich](https://immich.app), [Nextcloud](https://nextcloud.com) and
[Mastodon](https://joinmastodon.org) — self-hosted software with the same concerns.
