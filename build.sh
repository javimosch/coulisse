#!/bin/sh
# ./build.sh  builds ./coulisse (a few seconds)
set -e
cd "$(dirname "$0")"
machin encode src/common.src src/config.src src/img.src src/shot.src src/time.src src/put.src src/guide.src src/scan.src src/show.src src/main.src > coulisse.mfl
machin build coulisse.mfl -o coulisse "$@"
