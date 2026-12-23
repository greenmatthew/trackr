# The project wiki.
#
# The pages in wiki/ are ordinary tracked files in THIS repository, so a change to a flag and
# a change to the page documenting it land in one commit. The `<repo>.wiki.git` repositories
# are publishing targets, not sources of truth.
#
# No recipe publishes them. CI does, with `wikictl`, to Gitea on every push to master
# (.gitea/workflows/wikictl.yml, .wikictl.toml, docs/decisions/20-wikictl.md); to GitHub it is one
# command by hand, in .wikictl.toml, until CI has a token. By hand, after an edit to a page:
#
#   wikictl fix --format human                  links and format, and what is left to put right
#   wikictl publish --dry-run --format human    what the next publish would change, writing nothing
#
# `just` shows the LAST comment line above a recipe as its `--list` description, and echoes
# any comment left inside a recipe body when it runs. So longer explanations sit above the
# recipe, separated from the one-line description by a blank line.

# Recipes in a module run from the module FILE's directory (just/), not the repository root.
set working-directory := '..'

_default:
    @just --list docs

# Needs wikictl, and without it says that it skipped: CI checks the wiki too.

# Check the wiki as CI does before it publishes: links, sidebar, format, spelling, secrets.
check:
    @./scripts/wiki.sh check

# Needs neither Docker nor the Android SDK - it only reads tracked files.

# Check the wiki against the code: env vars, just recipes, scripts.
test:
    dotnet test tests/Trackr.Docs.Tests

# Needs Docker: the generator boots the real application through WebApplicationFactory, and
# startup applies migrations against a throwaway Postgres. Without the variable the same test
# asserts instead of writing, which is what makes a stale page fail `just test`.

# Regenerate wiki/API-Reference.md from the API's own OpenAPI document.
api:
    TRACKR_UPDATE_DOCS=1 dotnet test tests/Trackr.Api.Tests --filter FullyQualifiedName~ApiReference
