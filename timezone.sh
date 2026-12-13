#!/bin/bash
# https://superuser.com/questions/309034/how-to-check-which-timezone-in-linux/1334239#1334239
set -euo pipefail

if filename=$(readlink /etc/localtime); then
    # /etc/localtime is a symlink as expected
    timezone=${filename#*zoneinfo/}
    if [[ $timezone = "$filename" || ! $timezone =~ ^[^/]+/[^/]+$ ]]; then
        # not pointing to expected location or not Region/City
        >&2 echo "$filename points to an unexpected location"
        exit 1
    fi
    echo "$timezone"
else  # compare files by contents
    # https://stackoverflow.com/questions/12521114/getting-the-canonical-time-zone-name-in-shell-script#comment88637393_12523283
    # trailing slash follows the symlink on macOS; -quit avoids SIGPIPE from head
    find /usr/share/zoneinfo/ -type f ! -regex ".*/Etc/.*" -exec \
        cmp -s {} /etc/localtime \; -print -quit | sed -e 's@.*/zoneinfo/@@'
fi
