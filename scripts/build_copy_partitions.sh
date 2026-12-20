#!/usr/bin/env bash
set -euo pipefail

# Build and sign copy-partitions-cpday11.zip to mirror the 11 non-Android A/B
# firmware partitions from the active slot to the inactive slot before the
# first A/B OTA sideload on Coolpad CPDAY11 (stock slot _b is zeroed!).

ROM_ROOT="${1:-$PWD}"
OUT_ZIP="${2:-$ROM_ROOT/../work/copy-partitions-cpday11.zip}"

SIGNAPK="$ROM_ROOT/out/host/linux-x86/framework/signapk.jar"
CERT="$ROM_ROOT/build/make/target/product/security/testkey.x509.pem"
KEY="$ROM_ROOT/build/make/target/product/security/testkey.pk8"

for f in "$SIGNAPK" "$CERT" "$KEY"; do
  if [ ! -f "$f" ]; then
    echo "ERROR: Missing required file: $f" >&2
    exit 1
  fi
done

# Pick java from ROM prebuilts if available, else PATH
JAVA_BIN="java"
for j in "$ROM_ROOT"/prebuilts/jdk/jdk21/linux-x86/bin/java "$ROM_ROOT"/prebuilts/jdk/jdk17/linux-x86/bin/java; do
  if [ -x "$j" ]; then
    JAVA_BIN="$j"
    break
  fi
done

TMP="$(mktemp -d -t cpday11_copyparts_XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/META-INF/com/google/android"

cat > "$TMP/META-INF/com/google/android/update-binary" <<'EOS'
#!/system/bin/sh
# Signed recovery update-binary: copy non-Android A/B firmware partitions
# from active slot to inactive slot on Coolpad CPDAY11 (MT6789).

export PATH=/system/bin:/bin
OUTFD="$2"

ui_print() {
  echo "ui_print $*" > "/proc/self/fd/$OUTFD"
}

abort() {
  ui_print "ERROR: $*"
  exit 1
}

get_sha256() {
  _out="$(sha256sum "$1")" || abort "sha256sum failed for $1"
  set -- $_out
  echo "$1"
}

ui_print "Starting Coolpad CPDAY11 copy-partitions..."

SRC="$(getprop ro.boot.slot_suffix)"
if [ "$SRC" = "_a" ]; then
  DST="_b"
elif [ "$SRC" = "_b" ]; then
  DST="_a"
else
  abort "Cannot determine active slot (ro.boot.slot_suffix='$SRC')"
fi

ui_print "Copying firmware from slot ${SRC} -> ${DST}"

PARTS="dpm gz lk logo mcupm modem pi_img scp spmfw sspm tee"

for p in $PARTS; do
  SRC_DEV="/dev/block/by-name/${p}${SRC}"
  DST_DEV="/dev/block/by-name/${p}${DST}"

  if [ ! -e "$SRC_DEV" ] || [ ! -e "$DST_DEV" ]; then
    abort "Missing block device for ${p} (${SRC_DEV} or ${DST_DEV})"
  fi

  SRC_SHA="$(get_sha256 "$SRC_DEV")"
  DST_SHA="$(get_sha256 "$DST_DEV")"

  if [ "$SRC_SHA" = "$DST_SHA" ]; then
    ui_print "Skipping ${p}${DST} (already matches ${p}${SRC})"
    continue
  fi

  ui_print "Copying ${p}${SRC} -> ${p}${DST}..."
  dd if="$SRC_DEV" of="$DST_DEV" bs=4194304 || abort "dd failed for ${p}"
  sync

  NEW_SHA="$(get_sha256 "$DST_DEV")"
  if [ "$NEW_SHA" != "$SRC_SHA" ]; then
    abort "SHA-256 mismatch on ${p}${DST} after copy!"
  fi
  ui_print "Verified ${p}${DST} OK"
done

sync
ui_print "All 11 firmware partitions synced to slot ${DST}!"
exit 0
EOS

chmod 0755 "$TMP/META-INF/com/google/android/update-binary"
echo "# Dummy updater-script (update-binary is a standalone shell script)" > "$TMP/META-INF/com/google/android/updater-script"

# Syntax check the embedded script (POSIX sh / bash)
sh -n "$TMP/META-INF/com/google/android/update-binary"

# Create unsigned ZIP
(cd "$TMP" && zip -r -9 "$TMP/unsigned.zip" META-INF >/dev/null)

# Sign with whole-file signature (-w) so Recovery verifies it cleanly
mkdir -p "$(dirname "$OUT_ZIP")"
"$JAVA_BIN" -Xmx512m -Djava.library.path="$ROM_ROOT/out/host/linux-x86/lib64" -jar "$SIGNAPK" -w "$CERT" "$KEY" "$TMP/unsigned.zip" "$OUT_ZIP"

echo "Built signed copy-partitions ZIP: $OUT_ZIP ($(stat -c%s "$OUT_ZIP") bytes)"
unzip -l "$OUT_ZIP"
