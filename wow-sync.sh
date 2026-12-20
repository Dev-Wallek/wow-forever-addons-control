#!/bin/sh
# Syncs the git repo this script lives in (WoW's WTF/Account) with its remote while Wow.exe is not running.
# A systemd timer runs it every minute; failures go to the journal (journalctl --user -u wow-sync).
# Each run leaves .git/wow-sync.status (time, state ok / game / error, reason commit / network / conflict) for the Decky plugin.
# "install" sets up the timer for the current user.
cd "$(dirname "$(readlink -f "$0")")" || exit 1

if [ "$1" = install ]; then
  dir=~/.config/systemd/user
  mkdir -p "$dir"
  printf '[Service]\nType=oneshot\nExecStart="%s"\n' "$PWD/wow-sync.sh" > "$dir/wow-sync.service"
  printf '[Timer]\nOnBootSec=30s\nOnUnitActiveSec=1min\n\n[Install]\nWantedBy=timers.target\n' > "$dir/wow-sync.timer"
  systemctl --user daemon-reload && systemctl --user enable --now wow-sync.timer
  exit
fi

status() { printf '%s\n%s\n%s\n' "$(date +%s)" "$1" "$2" > .git/wow-sync.status; }
fail() { status error "$1"; echo "wow-sync: $2" >&2; exit 1; }

if pgrep -x Wow.exe > /dev/null; then status game ""; exit 0; fi

# A run still going (slow network): this one has nothing to add.
exec 9> .git/wow-sync.lock
flock -n 9 || exit 0

git add -A
if ! git diff --cached --quiet && ! git commit -qm "sync $(hostname)"; then
  fail commit "commit failed (git user.name / user.email set?)"
fi
git fetch -q || fail network "fetch failed (network)"
if ! git rebase -q '@{u}'; then
  git rebase --abort
  fail conflict "both devices changed the same files: decide in git which state stays"
fi
git push -q || fail network "push failed (network)"
status ok ""
