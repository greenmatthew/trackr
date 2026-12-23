---
id: 58
title: The wiki is checked and published by wikictl
milestone: M4
record: docs/decisions/20-wikictl.md
depends_on: []
---

## Goal

`wikictl`, the user's own command line for wikis, checks `wiki/` and publishes it to the Gitea wiki from a workflow, in place of `just docs::publish` run by hand. Every page keeps its address, and an edit made in the wiki's web UI is no longer overwritten: the next publish stops and says so.

## Done when

- [x] every page the Gitea wiki has is published at the address it has today
- [x] `docs::publish`, `docs::lint` and the sync behind them are gone, and nothing in force names them
- [x] `just test` checks the wiki where `wikictl` is installed, and says that it skipped where it is not
- [x] `wikictl publish --dry-run` adopts the commits made by hand and deletes no page
- [x] `just docs::api` and wikictl's formatter do not undo each other
- [x] `just test` is green
- [x] the decision record and the wiki still match the code

## Notes

- The user (2026-12-23): move every project's wiki to `wikictl`, one by one (wikictl#111). Record 20
  says what changed and why.
- **The live wiki** was last published on 2026-08-02, and each of its commits is the user's. The newest,
  `8148abc`, holds byte for byte what `wiki/` held at `a11f97f` (milestone 6), so nothing typed into the
  web UI is lost: the one commit made there is the *Test page* the first publish deleted. The GitHub
  wiki's newest commit holds the same pages.
- **The first publish therefore carries everything written since milestone 6**, 18 commits of `wiki/`,
  not only this one's changes. The dry run changes the twelve pages and the sidebar, adds a footer, and
  deletes nothing.
- **The pages:** 54 links name their page by file now, three code fences say `text`, and the sidebar's
  two lists have a blank line above them. Home's note on where the pages live, and Development
  Environment's lines on publishing and on the scripts, say what is true now.
- **The generator** writes its one page link by file (`OpenApiMarkdown.cs`), and `just docs::api` was run:
  that link is the only change in `API-Reference.md`.
- **The docs tests** all stay. One assertion moved: `JustRecipeTests` proved that it reads the modules by
  finding `docs::publish`, and does by finding `docs::api`.
- `wikictl init` knows a board by its `.task-board.toml`, which this one has not, so `tasks/**` was added
  to the workflow's `paths-ignore` by hand.
- **Left for the user:** the GitHub wiki. The steps are in `.wikictl.toml`, beside its table.
- `just test` ran with `DOTNET_ROLL_FORWARD=Major`, as in task 056.
- Reported on wikictl's board: wikictl#121, a count in its table that is doubled with two hosts.
