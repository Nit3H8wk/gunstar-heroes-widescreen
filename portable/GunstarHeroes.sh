#!/usr/bin/env bash
# Same launcher as ./GunstarHeroes (see that file for the details).
exec "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/GunstarHeroes" "$@"
