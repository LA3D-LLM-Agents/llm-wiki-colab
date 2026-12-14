#!/usr/bin/env bash
# L3: .llm-wiki may be a symbolic link to a wiki checkout kept elsewhere. Git
# treats a link as a file, so a directory-only rule does not ignore it and a
# query with a trailing slash is refused outright. Both the session-start
# stage and the wiki-init helper must leave the host repository clean.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/lib/assert.sh"
require_env PLUGIN_ROOT

new_linked_host() {
    local host elsewhere
    host="$(mk_scratch)"
    elsewhere="$(mktemp -d)"
    elsewhere="$(cd "$elsewhere" && pwd -P)"
    git init -q "$elsewhere/wiki-checkout"
    if ! ln -s "$elsewhere/wiki-checkout" "$host/.llm-wiki" 2>/dev/null; then
        rm -rf "$host" "$elsewhere"
        return 1
    fi
    echo "$host"
}
run_hook() { (cd "$1" && python3 "$PLUGIN_ROOT/hooks/session-start.py" 2>&1 </dev/null); }
run_init_helper() { python3 "$PLUGIN_ROOT/skills/wiki-init/scripts/ensure-local-exclude.py" "$1" 2>&1; }
host_is_clean() { [ -z "$(git -C "$1" status --porcelain)" ]; }

if ! probe="$(new_linked_host)"; then
    echo "  skip  linked wiki (this filesystem cannot create symbolic links)"
    exit 0
fi
rm -rf "$probe"

# name | exclude file contents before the run | lines the run should add
check() {
    local label="$1" runner="$2" before="$3" added="$4" host out lines
    host="$(new_linked_host)"
    printf '%s' "$before" > "$host/.git/info/exclude"
    lines="$(wc -l < "$host/.git/info/exclude")"
    out="$("$runner" "$host")"
    assert_not_contains "$out" "could not ensure the local wiki ignore rule" \
        "$label: no exclude failure is reported"
    if host_is_clean "$host"; then
        _pass "$label: the link is not untracked in the host"
    else
        _fail "$label: the host shows $(git -C "$host" status --porcelain | tr '\n' ' ')"
    fi
    [ "$(wc -l < "$host/.git/info/exclude")" -eq $((lines + added)) ] \
        && _pass "$label: the exclude file gained $added line(s)" \
        || _fail "$label: the exclude file went from $lines to $(wc -l < "$host/.git/info/exclude") lines"
    # A second run finds the link ignored and writes nothing.
    lines="$(wc -l < "$host/.git/info/exclude")"
    out="$("$runner" "$host")"
    assert_not_contains "$out" "could not ensure the local wiki ignore rule" \
        "$label: a second run reports no exclude failure"
    [ "$(wc -l < "$host/.git/info/exclude")" -eq "$lines" ] \
        && _pass "$label: a second run adds nothing" \
        || _fail "$label: a second run changed the exclude file"
    rm -rf "$(readlink "$host/.llm-wiki")" "$host"
}

for runner in run_hook run_init_helper; do
    check "$runner, no rule" "$runner" '# personal excludes
' 1
    # An exclude file written by an earlier plugin version carries the
    # directory-only rule, which does not cover a link.
    check "$runner, directory-only rule" "$runner" '# personal excludes
/.llm-wiki/
' 1
    check "$runner, rule already covers a link" "$runner" '# personal excludes
/.llm-wiki
' 0
done
exit "$ASSERT_FAIL"
