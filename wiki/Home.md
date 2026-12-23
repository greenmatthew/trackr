# Trackr

A self-hosted personal nutrition tracker. You log meals by typing what you ate — and
optionally attaching a photo — into a chat on your phone; the server works out the nutrition
and asks you to confirm before saving anything.

Everything runs on your own hardware. Food photos are never sent to a third party: barcodes
are decoded locally, and images go only to an AI model running in a container on your server.
The only thing that ever leaves the machine is a barcode number, looked up against
[Open Food Facts](https://world.openfoodfacts.org/).

> **Status:** meal logging works end to end — the chat, photos, the confirmation card, the
> day's totals, trends, daily targets and logging with no connection — verified on the
> emulator, not yet on a physical phone. What is left is on the task board, in the repository's
> `tasks/` directory.

## Running your own instance

| Page | What it covers |
| --- | --- |
| [Self-Hosting](Self-Hosting.md) | Deploying the stack with Docker Compose or Portainer, behind your reverse proxy |
| [Configuration](Configuration.md) | Every environment variable |
| [Accounts and 2FA](Accounts-and-2FA.md) | The first account, invites, authenticator apps, recovery codes |
| [Backup and Restore](Backup-and-Restore.md) | What to back up, and what breaks if you miss part of it |
| [Troubleshooting](Troubleshooting.md) | Symptoms and their usual causes |

## Working on Trackr

| Page | What it covers |
| --- | --- |
| [Development Environment](Development-Environment.md) | Toolchain, the `just` recipes, the dev stack |
| [Building](Building.md) | Backend, web app, and the Android APK |
| [Testing the Android App](Testing-the-Android-App.md) | Emulator and physical device |
| [API Reference](API-Reference.md) | Every route, generated from the API itself |
| [Nutrient Reference](Nutrient-Reference.md) | The tracked nutrient set, keys and units |
| [Ollama Setup](Ollama-Setup.md) | Choosing the vision model, and keeping it out of RAM when idle |

---

*These pages are `wiki/` in the [main repository](https://github.com/greenmatthew/trackr), and are
published from it. Change the files there: an edit made here in the web UI stops the next publish
until it is carried into the repository.*

*Trackr is free software: copyright © 2026 Matthew Green, licensed under
[AGPL-3.0-or-later](https://github.com/greenmatthew/trackr/blob/master/LICENSE). Run, modify
and self-host it freely. If you modify it and offer it to other people over a network, they
are entitled to your changes.*
