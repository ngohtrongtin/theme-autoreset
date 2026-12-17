#!/system/bin/sh
# Theme Auto-Reset - clears the failed-boot counter once Android finishes booting.

COUNT_FILE=/data/adb/theme_autoreset.count
LOG_FILE=/data/adb/theme_autoreset.log

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG_FILE"; }

i=0
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 15
  i=$((i + 1))
  [ "$i" -ge 60 ] && exit 0
done

if [ -f "$COUNT_FILE" ]; then
  old=$(cat "$COUNT_FILE" 2>/dev/null)
  echo 0 > "$COUNT_FILE"
  case "$old" in
    ''|0|*[!0-9]*) ;;
    *) log "boot completed (was #$old), counter reset" ;;
  esac
fi
