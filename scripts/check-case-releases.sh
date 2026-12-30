#!/usr/bin/env bash
# Runs check-real-case.sh against every crimpdeq-case release the platform
# fits, all at once. One failure doesn't stop the others.
set -euo pipefail

# The case releases crimpdeq_reference.scad snapshots.
releases=(v2.0.0 v3.1.0 v3.2.0 v4.0.0 v4.1.0)

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

clone_case() {
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$1" \
        https://github.com/crimpdeq/crimpdeq-case.git "$tmp_dir/$1"
}

check_release() {
    # Retry once: a network error would otherwise look like a clearance failure.
    clone_case "$1" || { sleep 5; clone_case "$1"; } || return 1
    CRIMPDEQ_CASE_DIR="$tmp_dir/$1/case" bash "$root/scripts/check-real-case.sh"
}

pids=()
for release in "${releases[@]}"; do
    check_release "$release" >"$tmp_dir/$release.log" 2>&1 &
    pids+=("$!")
done

summary="${GITHUB_STEP_SUMMARY:-/dev/null}"
printf '| crimpdeq-case | Clearance |\n| --- | --- |\n' >>"$summary"
failed=()
for i in "${!releases[@]}"; do
    release="${releases[$i]}"
    if wait "${pids[$i]}"; then
        echo "::group::crimpdeq-case $release: clear"
        cat "$tmp_dir/$release.log"
        echo "::endgroup::"
        echo "| $release | ✅ Clear |" >>"$summary"
    else
        # Left ungrouped so the log shows without expanding anything.
        echo "::error::Clearance check against crimpdeq-case $release failed"
        cat "$tmp_dir/$release.log"
        echo "| $release | ❌ Failed |" >>"$summary"
        failed+=("$release")
    fi
done

if (( ${#failed[@]} )); then
    echo "Failed against crimpdeq-case: ${failed[*]}" >&2
    exit 1
fi
echo "Clear against crimpdeq-case: ${releases[*]}"
