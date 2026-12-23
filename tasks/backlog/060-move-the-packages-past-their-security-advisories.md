---
id: 60
title: Move the packages past their security advisories
milestone: M15
record: -
depends_on: []
---

## Goal

No package Trackr restores has a known advisory, and the server runs on an ASP.NET Core that has the fixes too.

## Done when

- [ ] `dotnet list Trackr.slnx package --vulnerable --include-transitive` names no package
- [ ] the comments in `Directory.Packages.props` say what is true of the pins that stay
- [ ] `docker compose exec backend dotnet --list-runtimes` says 10.0.16 or later on the dev stack
- [ ] the same is true of the user's server. The deploy is theirs: `needs-user/`, with the command
- [ ] `just test` is green
- [ ] seen working at the tier the commit's `Verified:` trailer names
- [ ] the decision record and the wiki still match the code

## Notes

The user asked for this task (2026-12-23), after a restore's warnings. The board has no priorities, so
its place is in `depends_on`: 055, opening Trackr to the internet, now waits for it. One advisory below
is of code the running server calls before anybody is signed in, so it is worth doing ahead of its id.

What `dotnet list ... --vulnerable --include-transitive` said on 2026-12-23: 7 packages, 12 advisories.
All are at 10.0.10 but SSH.NET, at 2025.1.0. "Fixed in" is the first version that has the fix.

| Package | Project | Advisory | Severity | Fixed in |
| --- | --- | --- | --- | --- |
| Microsoft.Extensions.Identity.Core | Api.Tests, transitive | [GHSA-fq9x-gv3c-8fxr](https://github.com/advisories/GHSA-fq9x-gv3c-8fxr) | high | 10.0.16 |
| Microsoft.Extensions.Identity.Core | Api.Tests, transitive | [GHSA-47j5-f64q-w7xc](https://github.com/advisories/GHSA-47j5-f64q-w7xc) | moderate | 10.0.16 |
| Microsoft.AspNetCore.Identity.EntityFrameworkCore | Api, direct; Api.Tests, through Api | GHSA-47j5-f64q-w7xc, the same | moderate | 10.0.16 |
| Microsoft.Extensions.Validation | Web, transitive; Api.Tests, through Api | [GHSA-rqwp-67g9-2w53](https://github.com/advisories/GHSA-rqwp-67g9-2w53) | high | 10.0.16 |
| Microsoft.AspNetCore.Components.WebAssembly.Server | Api, direct, Debug only; Api.Tests, through Api | [GHSA-g27p-qf6j-c96c](https://github.com/advisories/GHSA-g27p-qf6j-c96c) | high | 10.0.14 |
| the same | the same | [GHSA-qjpx-jqm5-h2c4](https://github.com/advisories/GHSA-qjpx-jqm5-h2c4) | high | 10.0.13 |
| System.Security.Cryptography.Xml | Api.Tests, transitive | [GHSA-r955-8q5j-3h83](https://github.com/advisories/GHSA-r955-8q5j-3h83), [GHSA-7hqp-7c5m-4vq6](https://github.com/advisories/GHSA-7hqp-7c5m-4vq6), [GHSA-c399-9853-6jmj](https://github.com/advisories/GHSA-c399-9853-6jmj) | high, all three | 10.0.13 |
| System.Security.Cryptography.Pkcs | Api.Tests, transitive | [GHSA-846f-f764-76mx](https://github.com/advisories/GHSA-846f-f764-76mx) | high | 10.0.13 |
| the same | the same | [GHSA-2fmv-rv2c-59x7](https://github.com/advisories/GHSA-2fmv-rv2c-59x7) | moderate | 10.0.13 |
| SSH.NET | Api.Tests, transitive, from Testcontainers | [GHSA-mggc-4xg6-vcxf](https://github.com/advisories/GHSA-mggc-4xg6-vcxf), [GHSA-q939-rpr3-3284](https://github.com/advisories/GHSA-q939-rpr3-3284) | high, both | 2026.0.0 |

**Is the running app touched?** From the advisories and from reading the code; nothing was tried.

- **GHSA-fq9x: yes, and moving packages alone does not fix it.** Costly Unicode normalization in
  Identity: crafted input burns the processor, with no account needed. Signing in, asking for a token
  and "forgot password" all give the email they were sent to `FindByEmailAsync`, which normalizes it.
  The rate limits slow it down. The code is in ASP.NET Core's shared framework, which comes with the
  backend's base image, `aspnet:10.0-alpine`; that is why the list shows the package under the tests and
  not under `Trackr.Api`. The advisory covers that runtime too, up to 10.0.15. The tag is on 10.0.16
  now, but a build uses the copy the machine already has unless it is told to pull (`--pull`).
- **GHSA-47j5: no.** It is in passkeys, and Trackr has none. Task 036 would add them: do this first.
- **GHSA-rqwp: not that the code shows.** It is in the package behind `AddValidation`, which nothing here
  calls. In the web app it would be the visitor's own browser that is kept busy.
- **The two in WebAssembly.Server: no.** A Release build has no reference to it (`Trackr.Api.csproj`), so
  no image has it. They are about a developer's machine: the debugger's proxy, and a debug page that
  `dotnet watch` uses, which `just server::watch` runs.
- **Xml and Pkcs: not that the code shows.** The shared framework carries both, but nothing here reads
  signed XML or CMS, and the key ring is not encrypted with a certificate. GHSA-2fmv is Windows only.
- **SSH.NET: no.** Only the API tests have it, and both advisories are about copying files over SCP.

**What moves them**, tried as a restore in a copy outside the repository, with nothing built or tested:
every 10.0.10 in `Directory.Packages.props` but Sqlite's to 10.0.16, and `Testcontainers.PostgreSql` to
4.14.0, the first on SSH.NET 2026.0.0. The list then names no package.

- The `Microsoft.OpenApi` 2.7.6 pin has to go, or the restore stops at NU1109:
  `Microsoft.AspNetCore.OpenApi` 10.0.16 asks for 2.13.0. Its comment says to drop it at that point.
  `just docs::api` may then write `API-Reference.md` differently.
- `Microsoft.Data.Sqlite` was left at 10.0.10: that move, and its pin, are task 051.
