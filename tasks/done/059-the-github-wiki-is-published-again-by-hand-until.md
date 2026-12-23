---
id: 59
title: The GitHub wiki is published again, by hand until CI has a token
milestone: M4
record: docs/decisions/20-wikictl.md
depends_on: []
---

## Goal

The GitHub wiki gets the same pages as the Gitea one again, through `wikictl`, published by hand until CI holds a token for it. CI's publish to Gitea does not change.

## Done when

- [x] nothing made in the GitHub wiki's web UI is lost by publishing over it
- [x] `[remotes.github]` publishes, with that wiki's newest commit as its `adopt`
- [x] `wikictl publish --remote github --dry-run` adopts the commits made by hand and deletes no page
- [x] `wikictl publish --dry-run`, what CI runs but for the push, changes nothing on Gitea but the footer's commit
- [x] `.wikictl.toml` says how it is published by hand, and what is left for CI
- [x] the parts of `just test` this can break are green: the board, the wiki's check, the docs tests
- [x] the decision record and the wiki still match the code

## Notes

- The user (2026-12-23): the repository stays public on GitHub, and its wiki there is published again
  (wikictl#123). Record 20 says what changed and why.
- **The GitHub wiki's history** is 7 commits. The two oldest, of 2026-08-01, were made in the web UI to
  create the wiki, and hold one line each, GitHub's own "Welcome to the trackr wiki!": as `Test-Page.md`,
  then as `Home.md`. The first publish by hand, 5 minutes later, deleted the one and replaced the other.
  The five after them are publishes by hand. The newest, `4223cd4`, holds byte for byte what `wiki/` held
  at `a11f97f` (milestone 6), which is what the Gitea wiki held before task 058. So nothing typed there
  is lost.
- **The dry run** changes the twelve pages and the sidebar, adds the footer, and deletes nothing. The
  pages are those CI published to Gitea from `06d5042`, but for the host in the link each ends with and
  in the footer.
- `wiki/` itself does not change: what it says of publishing is true of both wikis.
- **Left for the user:** a token for CI. The steps are in `.wikictl.toml`, beside the GitHub table.
- `just test` was not run whole: nothing here reaches the API or the app.
