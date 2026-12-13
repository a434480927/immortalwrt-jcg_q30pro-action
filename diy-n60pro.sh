#!/bin/bash
#
# Netcore N60 Pro (MT7986A, 512MB DDR4, 128MB SPI-NAND, AX6000)
#
# 固件配置固定在仓库根目录：mt7986-ax6000-n60pro.config
# （chasey-dev 的 mt7986-ax6000 档裁剪为单设备，并补 LuCI / ksmbd / honk 依赖）
# workflow 会把该文件移到 openwrt/.config，本脚本只做 defconfig 与断言。
# build trigger: 2026-11-28 release asset fix
#
set -e

[ -f .config ] || { echo "ERROR: .config not found (repo config not moved)"; exit 1; }

echo "=== config lines before defconfig: $(grep -c '' .config) ==="

make defconfig

grep -q '^CONFIG_TARGET_DEVICE_mediatek_filogic_DEVICE_netcore_n60-pro=y$' .config || {
	echo "ERROR: netcore_n60-pro device was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_KERNEL_DEBUG_INFO_BTF=y$' .config || {
	echo "ERROR: KERNEL_DEBUG_INFO_BTF was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_PACKAGE_ip-full=y$' .config || {
	echo "ERROR: ip-full was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_PACKAGE_kmod-fs-ksmbd=y$' .config || {
	echo "ERROR: ksmbd kernel module was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_PACKAGE_ksmbd-server=y$' .config || {
	echo "ERROR: ksmbd-server was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_PACKAGE_kmod-nft-fib=y$' .config || {
	echo "ERROR: kmod-nft-fib was dropped by Kconfig"; exit 1; }
grep -q '^CONFIG_PACKAGE_tc-bpf=y$' .config || {
	echo "ERROR: tc-bpf was dropped by Kconfig"; exit 1; }

for cfg in \
	CONFIG_PACKAGE_kmod-fs-ext4=y \
	CONFIG_PACKAGE_block-mount=y \
	CONFIG_PACKAGE_kmod-usb-storage=y \
	CONFIG_PACKAGE_kmod-usb-storage-uas=y \
	CONFIG_PACKAGE_kmod-usb3=y \
	CONFIG_PACKAGE_wsdd2=y \
	CONFIG_PACKAGE_luci-app-diskman=m \
	CONFIG_PACKAGE_luci-i18n-diskman-zh-cn=m \
	CONFIG_PACKAGE_luci-compat=m \
	CONFIG_PACKAGE_blkid=m \
	CONFIG_PACKAGE_e2fsprogs=m \
	CONFIG_PACKAGE_parted=m \
	CONFIG_PACKAGE_smartmontools=m \
	CONFIG_PACKAGE_dosfstools=m \
	CONFIG_PACKAGE_lsblk=m \
	CONFIG_PACKAGE_kmod-fs-msdos=m \
	CONFIG_PACKAGE_kmod-fs-vfat=m \
	CONFIG_PACKAGE_kmod-fs-btrfs=m \
	CONFIG_PACKAGE_btrfs-progs=m \
	CONFIG_PACKAGE_kmod-fs-ntfs3=m \
	CONFIG_PACKAGE_kmod-fs-exfat=m \
	CONFIG_PACKAGE_exfat-mkfs=m \
	CONFIG_PACKAGE_exfat-fsck=m \
	CONFIG_PACKAGE_kmod-nls-cp932=m \
	CONFIG_PACKAGE_kmod-nls-cp936=m \
	CONFIG_PACKAGE_kmod-nls-cp950=m \
	CONFIG_PACKAGE_luci-app-diskman_INCLUDE_btrfs_progs=y \
	CONFIG_PACKAGE_luci-app-diskman_INCLUDE_lsblk=y \
	CONFIG_PACKAGE_ksmbd-avahi-service=m \
	CONFIG_PACKAGE_avahi-nodbus-daemon=m \
	CONFIG_PACKAGE_automount=m \
	CONFIG_PACKAGE_ntfs3-mount=m \
; do
	grep -q "^$cfg$" .config || {
		echo "ERROR: $cfg was dropped by Kconfig"; exit 1; }
done
grep -q '^# CONFIG_PACKAGE_ksmbd-hotplug is not set$' .config || {
	echo "ERROR: ksmbd-hotplug is not disabled"; exit 1; }

echo "=== target ==="
grep -E '^CONFIG_TARGET_(mediatek|mediatek_filogic|MULTI_PROFILE|PER_DEVICE_ROOTFS)' .config || true
echo "=== device ==="
grep '^CONFIG_TARGET_DEVICE_' .config
echo "=== wifi ==="
grep -E '^CONFIG_MTK_(WIFI_SKU_TYPE|CHIP_MT7986|MT_WIFI_FIRMWARE_PATH_MT7986|WIFI_ADIE_TYPE)' .config || true
echo "=== honk / BTF ==="
grep -E '^CONFIG_(KERNEL_DEBUG_INFO|PACKAGE_tc-bpf|PACKAGE_ip-full|PACKAGE_kmod-(nfnetlink-queue|nft-queue|sched-bpf|veth))' .config || true