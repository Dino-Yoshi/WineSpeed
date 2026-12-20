#!/bin/sh
# Launch a command on a private display without taking desktop focus.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
runtime=$(mktemp -d "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/winespeed.XXXXXXXX")
if [ "${PACKRUN_STRACE:-1}" = 1 ]; then
  sway_bin="strace -f -o /dev/null sway"
else
  sway_bin=sway
fi

# setsid puts sway, strace and Xwayland in a new process group, so the whole group can be killed.
# shellcheck disable=SC2086
setsid env -i PATH="$PATH" HOME="$HOME" XDG_RUNTIME_DIR="$runtime" WLR_BACKENDS=headless \
  WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=gles2 \
  $sway_bin --unsupported-gpu -c "$here/headless-sway.conf" >"$runtime/sway.log" 2>&1 &
sway_pid=$!
cleanup() {
  kill -TERM -- "-$sway_pid" 2>/dev/null || true
  sleep 1
  kill -KILL -- "-$sway_pid" 2>/dev/null || true
  rm -rf "$runtime"
}
trap cleanup EXIT
trap 'exit 1' INT TERM

tries=0
while [ ! -s "$runtime/display" ]; do
  tries=$((tries + 1))
  if [ "$tries" -gt 40 ] || ! kill -0 "$sway_pid" 2>/dev/null; then
    cat "$runtime/sway.log" >&2
    exit 1
  fi
  sleep 0.5
done

env -u HYPRLAND_INSTANCE_SIGNATURE -u WAYLAND_DISPLAY -u XDG_SESSION_TYPE \
  DISPLAY="$(cat "$runtime/display")" "$@" </dev/null
