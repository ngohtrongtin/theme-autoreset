#!/system/bin/sh
# Theme Auto-Reset - resets the MIUI theme after repeated failed boots.
# Runs at post-fs-data, before the system server starts.

COUNT_FILE=/data/adb/theme_autoreset.count
LOG_FILE=/data/adb/theme_autoreset.log
THRESHOLD=3   # failed boots in a row before resetting
BACKUP=0      # 1 = keep a rolling backup in /data/media/0/theme_autoreset_backup

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG_FILE"; }

count=$(cat "$COUNT_FILE" 2>/dev/null)
case "$count" in ''|*[!0-9]*) count=0 ;; esac
count=$((count + 1))
echo "$count" > "$COUNT_FILE"

if [ "$count" -lt "$THRESHOLD" ]; then
  exit 0
fi

log "boot #$count without success -> resetting theme"

if [ "$BACKUP" = "1" ]; then
  rm -rf /data/media/0/theme_autoreset_backup
  mkdir -p /data/media/0/theme_autoreset_backup
  cp -a /data/system/theme /data/media/0/theme_autoreset_backup/ 2>/dev/null
  cp -a /data/system/theme_magic /data/media/0/theme_autoreset_backup/ 2>/dev/null
fi

rm -rf /data/system/theme/* /data/system/theme/.[!.]* 2>/dev/null
rm -rf /data/system/theme_magic/* /data/system/theme_magic/.[!.]* 2>/dev/null
[ -d /data/data/com.android.thememanager ] && \
  rm -rf /data/data/com.android.thememanager/* /data/data/com.android.thememanager/.[!.]* 2>/dev/null

echo 0 > "$COUNT_FILE"
log "theme reset to default"
