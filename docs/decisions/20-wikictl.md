# The wiki through wikictl

Task 058, 2026-12-23. `wiki/` was copied to the wikis by hand, with a recipe of our own, and last on
2026-08-02: nothing written after milestone 6 was on either. The user wrote `wikictl`, one command line
that checks a repository's wiki and publishes it from CI, and is moving all their projects to it. This
supersedes how [05-documentation.md](05-documentation.md) publishes. That the pages live here and change
with the code stands.

## Decided

- **CI publishes, never a person or an agent**, but for the GitHub wiki (below).
  `.gitea/workflows/wikictl.yml`, which `wikictl init` wrote, checks the pushed commit's pages on every
  push to `master` and, once that has passed, publishes them to the Gitea wiki. A push of the board or
  `.claude/` alone starts no run. The old recipe published the working tree, so a page not yet
  committed could go live.
- **An edit made in either wiki's web UI is no longer overwritten.** The next publish to that wiki
  stops at it, exit status 4, until it is carried into `wiki/` and that remote's `adopt` in
  `.wikictl.toml` names the wiki's newest commit. No agent runs `wikictl publish` without `--dry-run`,
  nor `--adopt`.
- **The targets are listed, in `.wikictl.toml`.** 05 took them from the `all` remote, so that no second
  list had to be kept in step. CI's checkout has no such remote, and each wiki needs settings of its own.
- **The GitHub wiki is published by hand, until CI has a token for it.** Amended by task 059, the same
  day: it was at first only checked, and left at milestone 6's pages. The GitHub repository is public,
  and so is its wiki, and the user wants it published again. CI holds a token for Gitea alone, and
  `wikictl publish --all` with either token unset publishes to neither, so the workflow stays as it is
  until there is one; `.wikictl.toml` has the command and the steps. The accepted cost: the GitHub wiki
  is behind from a push that changes `wiki/` until the user runs that command.
- **A page links another by its file**, `[Configuration](Configuration.md)`: that works while reading
  the repository, where a bare page name did not, and wikictl makes each host's own link of it.
- **No recipe wraps `wikictl`**, as none wraps `droidctl` ([19](19-droidctl.md)). `docs::publish`,
  `docs::lint` and the sync behind them are gone. `docs::check` is a new thing under an old name: the
  check CI runs, so `just test` finds a broken link before a push does. It says that it skipped where
  wikictl is not installed, and that one branch is why `scripts/wiki.sh` exists.
- **The workflow runs the newest `wikictl`**, not a pinned version. Nothing Trackr is built or deployed
  from comes out of it, so there is nothing for a pin to protect and one more version to move. The
  accepted cost: a newer wikictl may fail a page nobody touched, and the wiki then waits at the last
  good commit until that is put right.

## What stays ours

wikictl cannot know the code. `tests/Trackr.Docs.Tests` still holds the pages to the deployment's
variables, the `just` recipes and the scripts; none of it ever checked a link, so none of it is
repeated. `API-Reference.md` is still written by a test, and `generated` in `.wikictl.toml` keeps
wikictl's formatter off it, so neither undoes the other.
