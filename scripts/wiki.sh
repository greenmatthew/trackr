#!/usr/bin/env bash
# The wiki's check, as `just test` runs it.
#
#   ./scripts/wiki.sh check     what CI runs before it publishes wiki/: links and their headings,
#                               every page in the sidebar, format, spelling, a scan for secrets
#
# Only the check, because of its one branch: `wikictl` is installed per machine, and without it this
# says that it skipped and passes, since CI checks the wiki too. Everything else is `wikictl` itself
# (docs/decisions/20-wikictl.md):
#
#   wikictl fix --format human                  after an edit: links and format, and what is left
#   wikictl publish --dry-run --format human    what the next publish would change
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

usage() {
    awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "${BASH_SOURCE[0]}"
}

# --offline: no page is worth failing the gate over because another site is down.
cmd_check() {
    if ! command -v wikictl >/dev/null 2>&1; then
        echo "The wiki was not checked: no wikictl here. CI checks it before it publishes."
        return
    fi

    wikictl check --offline --format human
}

case "${1:-}" in
    check) cmd_check ;;
    *)     usage; exit 1 ;;
esac
