#!/bin/sh
# level02 - extract the credential embedded in kourier's .rodata
# Usage: sh extract.sh [/opt/snowcrash/level02/kourier]
#
# The flag is a plain C string sitting among the daemon's literals.
# This script shows both the raw `strings` hit and the .rodata context.

BIN="${1:-/opt/snowcrash/level02/kourier}"

echo "[*] strings hit:"
strings -a "$BIN" | grep -E '^[a-z0-9]{26}$'

echo
echo "[*] .rodata context (literals around the credential):"
strings -a "$BIN" | grep -n -B2 -A2 -E '^[a-z0-9]{26}$'

echo
echo "[*] neighbouring paths referenced by the daemon:"
strings -a "$BIN" | grep -E '^/(tmp|etc|var)/'
