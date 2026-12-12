#!/bin/sh
set -eu
cd "$(dirname "$0")"
./stop.sh
mkdir -p runtime
nohup ./start.sh >> runtime/manager.log 2>&1 < /dev/null &
child=$!
i=0
while [ "$i" -lt 100 ]; do
  if [ -f runtime/manager.pid ] && [ "$(cat runtime/manager.pid)" = "$child" ] && kill -0 "$child" 2>/dev/null; then
    echo "Manager started (PID $child)."
    exit 0
  fi
  if ! kill -0 "$child" 2>/dev/null; then
    echo "Manager failed to start. See runtime/manager.log." >&2
    exit 1
  fi
  sleep 0.1
  i=$((i + 1))
done
echo "Manager did not become ready. See runtime/manager.log." >&2
exit 1
