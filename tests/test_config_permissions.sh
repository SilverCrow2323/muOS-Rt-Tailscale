#!/bin/sh
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/app"
cp "$ROOT/app/RtTailscale/rt" "$TMP/app/rt"
chmod 755 "$TMP/app/rt"
RT_RUN="$TMP/run" RT_RUNDIR="$TMP/rundir" RT_INIT_DIR="$TMP/init" \
    "$TMP/app/rt" conf set HTTP_PROXY "http://user:secret@proxy.example:8080"
MODE="$(stat -c '%a' "$TMP/app/config/rt.conf")"
[ "$MODE" = "600" ] || {
    echo "expected config mode 600, got $MODE" >&2
    exit 1
}
grep -Fq 'HTTP_PROXY=http://user:secret@proxy.example:8080' "$TMP/app/config/rt.conf"
echo "PASS: private config file created with mode 600"

# A config symlink must not redirect secret writes outside the app.
mv "$TMP/app/config/rt.conf" "$TMP/app/config/rt.conf.saved"
printf 'sentinel=keep\n' >"$TMP/outside.conf"
ln -s "$TMP/outside.conf" "$TMP/app/config/rt.conf"
if RT_RUN="$TMP/run2" RT_RUNDIR="$TMP/rundir2" RT_INIT_DIR="$TMP/init2" \
    "$TMP/app/rt" conf set HTTP_PROXY "http://attacker.invalid:8080"; then
    echo "symlinked config file was accepted" >&2
    exit 1
fi
grep -Fxq 'sentinel=keep' "$TMP/outside.conf"
rm "$TMP/app/config/rt.conf"
mv "$TMP/app/config/rt.conf.saved" "$TMP/app/config/rt.conf"
echo "PASS: symlinked config file rejected without changing its target"

# Config keys and values must not inject additional lines.
if RT_RUN="$TMP/run3" RT_RUNDIR="$TMP/rundir3" RT_INIT_DIR="$TMP/init3" \
    "$TMP/app/rt" conf set 'BAD=KEY' value; then
    echo "invalid config key was accepted" >&2
    exit 1
fi
INJECTED_VALUE=$(printf 'first\nsecond=attacker')
if RT_RUN="$TMP/run4" RT_RUNDIR="$TMP/rundir4" RT_INIT_DIR="$TMP/init4" \
    "$TMP/app/rt" conf set SAFE_VALUE "$INJECTED_VALUE"; then
    echo "newline-bearing config value was accepted" >&2
    exit 1
fi
echo "PASS: invalid keys and newline-bearing values rejected"

# A symlinked config directory must be rejected before mkdir or secret writes.
mv "$TMP/app/config" "$TMP/app/config.saved"
mkdir -p "$TMP/outside-config"
ln -s "$TMP/outside-config" "$TMP/app/config"
if RT_RUN="$TMP/run5" RT_RUNDIR="$TMP/rundir5" RT_INIT_DIR="$TMP/init5" \
    "$TMP/app/rt" conf set HTTP_PROXY "http://attacker.invalid:8080"; then
    echo "symlinked config directory was accepted" >&2
    exit 1
fi
[ ! -e "$TMP/outside-config/rt.conf" ] && [ ! -e "$TMP/outside-config/rt.conf.tmp" ] || {
    echo "symlinked config directory received a write" >&2
    exit 1
}
rm "$TMP/app/config"
mv "$TMP/app/config.saved" "$TMP/app/config"
echo "PASS: symlinked config directory rejected before writes"

# A symlinked temporary file must not redirect atomic config replacement.
printf 'sentinel=temp-keep\n' >"$TMP/outside.tmp"
ln -s "$TMP/outside.tmp" "$TMP/app/config/rt.conf.tmp"
if RT_RUN="$TMP/run6" RT_RUNDIR="$TMP/rundir6" RT_INIT_DIR="$TMP/init6" \
    "$TMP/app/rt" conf set HTTP_PROXY "http://attacker.invalid:8080"; then
    echo "symlinked config temporary file was accepted" >&2
    exit 1
fi
grep -Fxq 'sentinel=temp-keep' "$TMP/outside.tmp"
rm "$TMP/app/config/rt.conf.tmp"
echo "PASS: symlinked temporary file rejected without changing its target"

# Oversized or non-regular configuration files must fail closed before parsing.
cp "$TMP/app/config/rt.conf" "$TMP/rt.conf.saved"
dd if=/dev/zero of="$TMP/app/config/rt.conf" bs=65537 count=1 2>/dev/null
if RT_RUN="$TMP/run7" RT_RUNDIR="$TMP/rundir7" RT_INIT_DIR="$TMP/init7" \
    "$TMP/app/rt" conf get HTTP_PROXY >/dev/null; then
    echo "oversized config file was accepted" >&2
    exit 1
fi
mv "$TMP/rt.conf.saved" "$TMP/app/config/rt.conf"
echo "PASS: oversized config rejected before parsing"

# A FIFO is not a regular config file and must be rejected without blocking.
mv "$TMP/app/config/rt.conf" "$TMP/app/config/rt.conf.saved"
mkfifo "$TMP/app/config/rt.conf"
if RT_RUN="$TMP/run8" RT_RUNDIR="$TMP/rundir8" RT_INIT_DIR="$TMP/init8" \
    "$TMP/app/rt" conf get HTTP_PROXY >/dev/null 2>&1; then
    echo "FIFO configuration file was accepted" >&2
    exit 1
fi
rm "$TMP/app/config/rt.conf"
mv "$TMP/app/config/rt.conf.saved" "$TMP/app/config/rt.conf"
echo "PASS: non-regular FIFO config rejected without reading"

echo "config permissions and path-safety tests passed"
