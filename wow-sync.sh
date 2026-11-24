#!/bin/sh
# Syncs the git repo this script lives in (WoW's WTF/Account) with its remote while Wow.exe is not running.
# Without arguments it syncs once (systemd timer); with arguments it syncs, then runs them (Steam: wow-sync.sh %command%).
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

sync() {
  pgrep -x Wow.exe > /dev/null && return
  git add -A
  if ! git diff --cached --quiet && ! git commit -qm "sync $(hostname)"; then
    echo "wow-sync: commit failed (git user.name / user.email set?)" >&2
    return 1
  fi
  if ! git pull -q --rebase; then
    [ -d .git/rebase-merge ] && git rebase --abort
    echo "wow-sync: pull failed (network or conflict)" >&2
    return 1
  fi
  git push -q
}

# Timer and launcher can fire together; the lock is released before the game starts.
exec 9> .git/wow-sync.lock
flock -w 60 9 || exit 1
if ! sync; then
  [ $# -gt 0 ] && notify-send "WoW-Sync" "Abgleich fehlgeschlagen, Spiel nicht gestartet. Grund: ./wow-sync.sh in WTF/Account in einer Konsole"
  exit 1
fi
exec 9>&-

[ $# -eq 0 ] || exec "$@"
