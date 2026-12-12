#!/bin/sh
set -eu
cd "$(dirname "$0")"
root=$(pwd -P)
pidfile="$root/runtime/manager.pid"
if [ ! -f "$pidfile" ]; then
  echo "No manager PID file found; nothing was stopped."
  exit 0
fi
pid=$(cat "$pidfile")
case "$pid" in ''|*[!0-9]*) echo "Invalid manager PID file." >&2; exit 1;; esac
if ! kill -0 "$pid" 2>/dev/null; then
  rm -f -- "$pidfile"
  echo "Manager is not running (stale PID file removed)."
  exit 0
fi
cwd=$(readlink -f "/proc/$pid/cwd" 2>/dev/null || true)
exe=$(readlink -f "/proc/$pid/exe" 2>/dev/null || true)
if [ "$cwd" != "$root" ] || { [ "${exe##*/}" != node ] && [ "${exe##*/}" != nodejs ]; } || ! tr '\000' '\n' < "/proc/$pid/cmdline" | grep -Fxq server.js; then
  echo "PID does not match this directory's manager; no process was stopped." >&2
  exit 1
fi
kill -TERM "$pid"
i=0
while [ "$i" -lt 100 ]; do
  if [ ! -f "$pidfile" ] || ! kill -0 "$pid" 2>/dev/null; then
    echo "Manager stopped."
    exit 0
  fi
  sleep 0.1
  i=$((i + 1))
done
echo "Manager did not stop within 10 seconds." >&2
exit 1
