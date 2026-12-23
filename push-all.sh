#!/usr/bin/env bash
# Pushes the checked-out branch of this repo and of every repo directly below it.
# New subrepos are found by their .git, there is no list to maintain.
# Never commits and never forces; a failed push does not stop the others.
# "./push-all.sh -n" only shows what would be pushed (arguments go to git push).
set -u
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

failed=()
for repo in . */; do
  repo=${repo%/}
  # Links lead out of this folder; wow_wtf_sync is pushed by wow-sync.sh.
  [ -e "$repo/.git" ] && [ ! -L "$repo" ] || continue
  name=$repo
  [ "$repo" = . ] && name=$(basename "$PWD")
  echo "== $name ($(git -C "$repo" branch --show-current))"

  if [ -z "$(git -C "$repo" remote)" ]; then
    echo "skipped: no remote"
    continue
  fi
  [ -z "$(git -C "$repo" status --porcelain)" ] || echo "note: uncommitted changes, not pushed"
  git -C "$repo" push "$@" || failed+=("$name")
done

if [ ${#failed[@]} -gt 0 ]; then
  echo "FAILED: ${failed[*]}" >&2
  exit 1
fi
