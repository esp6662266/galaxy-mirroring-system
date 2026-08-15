#!/bin/zsh

set -u

INSTALL_ROOT="/Library/Application Support/Galaxy Mirror"
RUNTIME="$INSTALL_ROOT/runtime/$(/usr/bin/uname -m)"
ADB="$RUNTIME/adb"
SCRCPY="$RUNTIME/scrcpy"
SUPPORT_DIR="$HOME/Library/Application Support/scrcpy-auto"
MODE_FILE="$SUPPORT_DIR/mode"
SERIAL_FILE="$SUPPORT_DIR/device-serial"
LOG_FILE="$HOME/Library/Logs/scrcpy-auto.log"

/bin/mkdir -p "$SUPPORT_DIR" "$HOME/Library/Logs"

load_mode_args() {
  local mode="balanced"

  if [[ -r "$MODE_FILE" ]]; then
    mode="$(<"$MODE_FILE")"
  fi

  case "$mode" in
    quality)
      MODE_ARGS=(--max-fps=60 --max-size=2400 --video-codec=h264 --video-encoder=c2.qti.avc.encoder --video-bit-rate=20M --video-buffer=20)
      ;;
    latency)
      MODE_ARGS=(--max-fps=60 --max-size=1600 --video-codec=h264 --video-encoder=c2.qti.avc.encoder --video-bit-rate=10M --video-buffer=0)
      ;;
    performance)
      MODE_ARGS=(--max-fps=120 --max-size=1600 --video-codec=h264 --video-encoder=c2.qti.avc.encoder --video-bit-rate=12M --video-buffer=10)
      ;;
    economy)
      MODE_ARGS=(--max-fps=45 --max-size=1280 --video-codec=h264 --video-encoder=c2.qti.avc.encoder --video-bit-rate=6M --video-buffer=30)
      ;;
    *)
      MODE_ARGS=(--max-fps=60 --max-size=1920 --video-codec=h264 --video-encoder=c2.qti.avc.encoder --video-bit-rate=12M --video-buffer=20)
      ;;
  esac
}

find_device() {
  local saved=""
  local detected=""

  if [[ -r "$SERIAL_FILE" ]]; then
    saved="$(<"$SERIAL_FILE")"
    if [[ -n "$saved" ]] && "$ADB" -s "$saved" get-state 2>/dev/null | /usr/bin/grep -qx "device"; then
      SERIAL="$saved"
      return 0
    fi
  fi

  detected=$("$ADB" devices -l 2>/dev/null | /usr/bin/awk '$2 == "device" && /usb:/ {print $1; exit}')
  if [[ -z "$detected" ]]; then
    detected=$("$ADB" devices 2>/dev/null | /usr/bin/awk 'NR > 1 && $2 == "device" {print $1; exit}')
  fi

  if [[ -n "$detected" ]]; then
    SERIAL="$detected"
    /usr/bin/printf '%s\n' "$SERIAL" > "$SERIAL_FILE"
    return 0
  fi

  SERIAL=""
  return 1
}

start_device_wake_watcher() {
  local server_pid=""

  for _ in {1..20}; do
    server_pid=$("$ADB" -s "$SERIAL" shell \
      "ps -A -o PID,NAME,ARGS | awk '\$2 == \"app_process\" && /com.genymobile.scrcpy.Server/ {print \$1; exit}'" \
      2>/dev/null | /usr/bin/tr -d '\r')

    if [[ "$server_pid" == <-> ]]; then
      break
    fi

    /bin/sleep 0.25
  done

  if [[ "$server_pid" == <-> ]]; then
    "$ADB" -s "$SERIAL" shell \
      "setsid sh -c 'while kill -0 $server_pid 2>/dev/null; do sleep 1; done; sleep 1; input keyevent 224' >/dev/null 2>&1 </dev/null &" \
      >/dev/null 2>&1
  fi
}

if [[ ! -x "$ADB" || ! -x "$SCRCPY" ]]; then
  /usr/bin/printf 'Galaxy Mirror runtime is missing for architecture: %s\n' "$(/usr/bin/uname -m)" >> "$LOG_FILE"
  exit 1
fi

while true; do
  if find_device; then
    if ! /usr/bin/pgrep -f "scrcpy --serial $SERIAL" >/dev/null 2>&1; then
      load_mode_args

      "$SCRCPY" \
        --serial "$SERIAL" \
        --keyboard=uhid \
        "${MODE_ARGS[@]}" \
        --audio-codec=raw \
        --render-driver=metal \
        --shortcut-mod=lalt,lsuper \
        --turn-screen-off \
        --stay-awake \
        >>"$LOG_FILE" 2>&1 &

      start_device_wake_watcher
    fi
  fi

  /bin/sleep 2
done
