#!/bin/sh
# Syncs the git repo this script lives in (WoW's WTF/Account) with its remote while Wow.exe is not running.
# A systemd timer runs it every minute; failures go to the journal (journalctl --user -u wow-sync).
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

pgrep -x Wow.exe > /dev/null && exit 0

# A run still going (slow network): this one has nothing to add.
exec 9> .git/wow-sync.lock
flock -n 9 || exit 0

git add -A
if ! git diff --cached --quiet && ! git commit -qm "sync $(hostname)"; then
  echo "wow-sync: commit failed (git user.name / user.email set?)" >&2
  exit 1
fi
if ! git pull -q --rebase; then
  [ -d .git/rebase-merge ] && git rebase --abort
  echo "wow-sync: pull failed (network or conflict)" >&2
  exit 1
fi
if ! git push -q; then
  echo "wow-sync: push failed (network)" >&2
  exit 1
fi
