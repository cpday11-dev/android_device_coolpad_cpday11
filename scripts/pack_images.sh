#!/usr/bin/env bash
# Reproducibly gate-check and pack boot_custom.img, init_boot_pixelos.img,
# system_dlkm_custom.img, vendor_boot_pixelos.img, and super_pixelos.simg
# for Coolpad CPDAY11 (MT6789, KMI_GENERATION=6).
set -euo pipefail

ROM_ROOT="${ROM_ROOT:?Set ROM_ROOT to your PixelOS tree root}"
STOCK_SUPER="${STOCK_SUPER:?Set STOCK_SUPER to read-only stock super.img}"
REF_VENDOR_BOOT="${REF_VENDOR_BOOT:?Set REF_VENDOR_BOOT to 120Hz vendor_boot image}"
KERNEL_OUT="${KERNEL_OUT:-}"
OUT_DIR="${OUT_DIR:-$(pwd)/out_cpday11}"

PROD="${ROM_ROOT}/out/target/product/cpday11"
HOST_BIN="${ROM_ROOT}/out/host/linux-x86/bin"
SECILC="${HOST_BIN}/secilc"
MKBOOTIMG="${HOST_BIN}/mkbootimg"
UNPACK="${HOST_BIN}/unpack_bootimg"
MKFS_EROFS="${HOST_BIN}/mkfs.erofs"
LPMAKE="${LPMAKE:-/usr/bin/lpmake}"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT_DIR" "$TMP"/{stock_parts,vendor_sel,src_vb,src_r0,new_r0,new_r1,ib_stage}

echo "==> Extracting read-only stock vendor_a, vendor_dlkm_a, odm_dlkm_a from ${STOCK_SUPER}"
python3 - "$STOCK_SUPER" "$TMP/stock_parts" <<'PY'
import os, subprocess, sys
super_path, out_dir = sys.argv[1], sys.argv[2]
lp = subprocess.check_output(["lpdump", super_path], text=True)
extents = {}
for line in lp.splitlines():
    parts = line.split()
    if len(parts) >= 5 and parts[0] == "super:" and parts[4].rstrip(":") in ("vendor_a", "vendor_dlkm_a", "odm_dlkm_a"):
        start = int(parts[1])
        end = int(parts[3])
        extents[parts[4].rstrip(":")] = (start, end - start)
with open(super_path, "rb") as src:
    for name in ("vendor_a", "vendor_dlkm_a", "odm_dlkm_a"):
        sec, cnt = extents[name]
        src.seek(sec * 512)
        with open(os.path.join(out_dir, f"{name}.img"), "wb") as dst:
            rem = cnt * 512
            while rem > 0:
                chunk = src.read(min(rem, 4 * 1024 * 1024))
                dst.write(chunk)
                rem -= len(chunk)
        print(f"  {name}.img: {cnt * 512} bytes")
PY

echo "==> Running mandatory host secilc gate checks (system + merged recovery)"
fsck.erofs --extract="$TMP/vendor_sel" "$TMP/stock_parts/vendor_a.img" >/dev/null 2>&1
VSEL="$TMP/vendor_sel/etc/selinux"
"$SECILC" -m -M true -G -N -c 30 \
  "$PROD/system/etc/selinux/plat_sepolicy.cil" \
  "$PROD/system_ext/etc/selinux/mapping/202504.cil" \
  "$PROD/system_ext/etc/selinux/system_ext_sepolicy.cil" \
  "$PROD/product/etc/selinux/product_sepolicy.cil" \
  "$PROD/system/etc/selinux/mapping/202504.cil" \
  "$VSEL/vendor_sepolicy.cil" \
  "$VSEL/plat_pub_versioned.cil" \
  -o "$TMP/sys_sepolicy.bin" -f /dev/null
echo "  System SELinux: PASS"

REC_CIL=$(find "${ROM_ROOT}/out/soong/.intermediates/system/sepolicy/recovery_sepolicy.cil" -type f -name "recovery_sepolicy.cil" | head -n 1)
"$SECILC" -m -M true -G -N -c 30 \
  "$REC_CIL" \
  "$PROD/system_ext/etc/selinux/mapping/202504.cil" \
  "$PROD/system/etc/selinux/mapping/202504.cil" \
  "$VSEL/vendor_sepolicy.cil" \
  "$VSEL/plat_pub_versioned.cil" \
  -o "$TMP/rec_sepolicy.bin" -f /dev/null
echo "  Merged Recovery SELinux: PASS"

echo "==> Packing init_boot_pixelos.img (header v4)"
cp -a "$PROD/ramdisk/." "$TMP/ib_stage/"
mkdir -p "$TMP/ib_stage/system/bin" "$TMP/ib_stage/system/etc/init" "$TMP/ib_stage/system/etc/ramdisk"
cp -a "$PROD/system/bin/snapuserd" "$TMP/ib_stage/system/bin/snapuserd_ramdisk"
ln -sf snapuserd_ramdisk "$TMP/ib_stage/system/bin/snapuserd"
cp -a "$PROD/system/etc/init/snapuserd.rc" "$TMP/ib_stage/system/etc/init/snapuserd.rc"
cat > "$TMP/ib_stage/system/etc/ramdisk/build.prop" <<'PROP'
ro.product.bootimage.brand=Coolpad
ro.product.bootimage.device=cpday11
ro.product.bootimage.manufacturer=Coolpad
ro.product.bootimage.model=CPDAY11
ro.product.bootimage.name=custom_cpday11
ro.bootimage.build.fingerprint=coolpad/CPDAY11/CPDAY11:16/BP2A.250605.031.A3/1793781667:user/release-keys
ro.bootimage.build.tags=release-keys
ro.bootimage.build.type=user
ro.bootimage.build.version.release=17
ro.bootimage.build.version.sdk=37
PROP
(cd "$TMP/ib_stage" && find . | LC_ALL=C sort | cpio -o -H newc --owner=0:0 2>/dev/null) | lz4 -l -12 --favor-decSpeed - "$TMP/ib_rd.lz4"
"$MKBOOTIMG" --header_version 4 --ramdisk "$TMP/ib_rd.lz4" --os_version 17.0.0 --os_patch_level 2026-12 --output "$OUT_DIR/init_boot_pixelos.img"

echo "==> Packing vendor_boot_pixelos.img (120Hz modules + PixelOS 17 Recovery)"
"$UNPACK" --boot_img "$REF_VENDOR_BOOT" --out "$TMP/src_vb" >/dev/null
lz4 -dc "$TMP/src_vb/vendor_ramdisk00" | (cd "$TMP/src_r0" && cpio -idmu --quiet 2>/dev/null)
R0="$TMP/new_r0"
R1="$TMP/new_r1"
for d in apex bootstrap-apex config data debug_ramdisk dev linkerconfig mnt odm odm_dlkm postinstall proc product second_stage_resources storage sys system system_dlkm system_ext tmp vendor vendor_dlkm; do
  mkdir -p "$R0/$d"
done
mkdir -p "$R0/lib" "$R0/first_stage_ramdisk" "$R0/system/bin/hw" "$R0/system/lib64/hw" "$R0/system/etc/init" "$R0/system/etc/vintf/manifest"
cp -a "$TMP/src_r0/lib/modules" "$R0/lib/modules"
cp -a "${ROM_ROOT}/device/coolpad/cpday11/rootdir/etc/fstab.mt6789" "$R0/first_stage_ramdisk/fstab.mt6789"
for f in vendor_file_contexts vendor_property_contexts vendor_service_contexts odm_file_contexts odm_property_contexts; do
  [ -e "$TMP/src_r0/$f" ] && cp -a "$TMP/src_r0/$f" "$R0/$f"
done
cp -a "$TMP/src_r0/system/bin/hw/android.hardware.boot-service.mtk_recovery" "$R0/system/bin/hw/"
cp -a "$TMP/src_r0/system/bin/mtk_plpath_utils" "$R0/system/bin/"
cp -a "$TMP/src_r0/system/lib64/libmtk_bsg.so" "$R0/system/lib64/"
cp -a "$TMP/src_r0/system/lib64/hw/android.hardware.fastboot@1.0-impl-mtk.so" "$R0/system/lib64/hw/"
cp -a "$TMP/src_r0/system/etc/init/android.hardware.boot-service.mtk_recovery.rc" "$R0/system/etc/init/"
cp -a "$TMP/src_r0/system/etc/init/mtk-plpath-utils.rc" "$R0/system/etc/init/"
cp -a "$TMP/src_r0/system/etc/vintf/manifest/android.hardware.boot-service.mtk.xml" "$R0/system/etc/vintf/manifest/"

cp -a "$PROD/recovery/root/." "$R1/"
cp -a "$TMP/rec_sepolicy.bin" "$R1/sepolicy"
for f in vendor_file_contexts vendor_property_contexts vendor_service_contexts odm_file_contexts odm_property_contexts; do
  [ -e "$R0/$f" ] && rm -f "$R1/$f"
done
(cd "$R0" && find . | LC_ALL=C sort | cpio -o -H newc --owner=0:0 2>/dev/null) | lz4 -l -12 --favor-decSpeed - "$TMP/r0.lz4"
(cd "$R1" && find . | LC_ALL=C sort | cpio -o -H newc --owner=0:0 2>/dev/null) | lz4 -l -12 --favor-decSpeed - "$TMP/r1.lz4"
"$MKBOOTIMG" --header_version 4 --pagesize 0x00001000 --base 0x40000000 \
  --kernel_offset 0x00000000 --ramdisk_offset 0x26f00000 --tags_offset 0x07c80000 --dtb_offset 0x07c80000 \
  --vendor_cmdline "bootopt=64S3,32N2,64N2 bootconfig" --dtb "$TMP/src_vb/dtb" --vendor_bootconfig "$TMP/src_vb/bootconfig" \
  --ramdisk_type platform --ramdisk_name "" --vendor_ramdisk_fragment "$TMP/r0.lz4" \
  --ramdisk_type recovery --ramdisk_name "recovery" --vendor_ramdisk_fragment "$TMP/r1.lz4" \
  --vendor_boot "$OUT_DIR/vendor_boot_pixelos.img"

SD_IMG="${SYSTEM_DLKM_IMG:-}"
if [[ -n "$KERNEL_OUT" ]]; then
  echo "==> Packing boot_custom.img & system_dlkm_custom.img from KERNEL_OUT=${KERNEL_OUT}"
  "$UNPACK" --boot_img "${KERNEL_OUT}/boot-lz4.img" --out "$TMP/kb" >/dev/null
  "$MKBOOTIMG" --header_version 4 --kernel "$TMP/kb/kernel" --os_version 16.0.0 --os_patch_level 2026-08 --output "$OUT_DIR/boot_custom.img"
  mkdir -p "$TMP/sd_raw" "$TMP/sd_stage/lib/modules"
  fsck.erofs --extract="$TMP/sd_raw" "${KERNEL_OUT}/system_dlkm.erofs.img" >/dev/null 2>&1 || tar -xzf "${KERNEL_OUT}/system_dlkm_staging_archive.tar.gz" -C "$TMP/sd_raw"
  find "$TMP/sd_raw" -name "*.ko" -exec cp -a {} "$TMP/sd_stage/lib/modules/" \;
  for m in modules.load modules.dep modules.alias modules.softdep modules.devname modules.symbols modules.builtin modules.builtin.modinfo modules.order; do
    mf=$(find "$TMP/sd_raw" -name "$m" | head -n 1 || true)
    [ -n "$mf" ] && cp -a "$mf" "$TMP/sd_stage/lib/modules/$m"
  done
  python3 - "$TMP/sd_stage/lib/modules" <<'PY'
import os, sys
d = sys.argv[1]
dep = os.path.join(d, "modules.dep")
if os.path.exists(dep):
    out = []
    for l in open(dep):
        l = l.strip()
        if ":" not in l: continue
        a, b = l.split(":", 1)
        out.append(f"/system_dlkm/lib/modules/{os.path.basename(a.strip())}: " + " ".join(f"/system_dlkm/lib/modules/{os.path.basename(x)}" for x in b.split() if x))
    open(dep, "w").write("\n".join(x.rstrip() for x in out) + "\n")
for fn in ("modules.load", "modules.order"):
    p = os.path.join(d, fn)
    if os.path.exists(p):
        open(p, "w").write("\n".join(os.path.basename(l.strip()) for l in open(p) if l.strip()) + "\n")
PY
  echo "/system_dlkm(/.*)?  u:object_r:system_dlkm_file:s0" > "$TMP/sd_fc"
  "$MKFS_EROFS" -z lz4hc,9 -T 1230768000 --mount-point=/system_dlkm --file-contexts="$TMP/sd_fc" "$OUT_DIR/system_dlkm_custom.img" "$TMP/sd_stage"
  SD_IMG="$OUT_DIR/system_dlkm_custom.img"
fi

if [[ -n "$SD_IMG" && -f "$SD_IMG" ]]; then
  echo "==> Packing sparse super_pixelos.simg via ${LPMAKE} --sparse"
  sz() { stat -c%s "$1"; }
  "$LPMAKE" --metadata-size 65536 --super-name super --metadata-slots 3 --virtual-ab --sparse \
    --device super:9663676416 --group main_a:9661579264 --group main_b:9661579264 \
    --partition odm_dlkm_a:readonly:$(sz "$TMP/stock_parts/odm_dlkm_a.img"):main_a --image odm_dlkm_a="$TMP/stock_parts/odm_dlkm_a.img" \
    --partition odm_dlkm_b:readonly:0:main_b \
    --partition product_a:readonly:$(sz "$PROD/product.img"):main_a --image product_a="$PROD/product.img" \
    --partition product_b:readonly:0:main_b \
    --partition system_a:readonly:$(sz "$PROD/system.img"):main_a --image system_a="$PROD/system.img" \
    --partition system_b:readonly:0:main_b \
    --partition system_dlkm_a:readonly:$(sz "$SD_IMG"):main_a --image system_dlkm_a="$SD_IMG" \
    --partition system_dlkm_b:readonly:0:main_b \
    --partition system_ext_a:readonly:$(sz "$PROD/system_ext.img"):main_a --image system_ext_a="$PROD/system_ext.img" \
    --partition system_ext_b:readonly:0:main_b \
    --partition vendor_a:readonly:$(sz "$TMP/stock_parts/vendor_a.img"):main_a --image vendor_a="$TMP/stock_parts/vendor_a.img" \
    --partition vendor_b:readonly:0:main_b \
    --partition vendor_dlkm_a:readonly:$(sz "$TMP/stock_parts/vendor_dlkm_a.img"):main_a --image vendor_dlkm_a="$TMP/stock_parts/vendor_dlkm_a.img" \
    --partition vendor_dlkm_b:readonly:0:main_b \
    --output "$OUT_DIR/super_pixelos.simg"
fi
echo "Done. Outputs in ${OUT_DIR}:"
ls -lh "$OUT_DIR"
