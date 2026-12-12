#!/bin/sh
set -eu
cd "$(dirname "$0")"
exec ./bin/node server.js
