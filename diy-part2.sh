#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

set -euo pipefail

config_generate=package/base-files/files/bin/config_generate
sed -i '/^[[:space:]]*lan) ipad=/s/"192\.168\.1\.1"/"192.168.88.1"/' "$config_generate"
grep -Fq 'lan) ipad=${ipaddr:-"192.168.88.1"}' "$config_generate" || {
    echo "Could not set the LAN default in $config_generate" >&2
    exit 1
}

# Match the archive produced by gen-cargo-vendor-tarball.sh. Only replace
# the stale PKG_HASH from immortalwrt/packages@ea985e8066aa.
ss_makefile=feeds/packages/net/shadowsocks-rust/Makefile
if [[ -f "$ss_makefile" ]] && grep -Fxq 'PKG_VERSION:=1.24.0' "$ss_makefile"; then
    old_hash=27ab5b2afac5dbd037e08767efada6ca38a6a64e72ce05358f7ca7fe9e4ca895
    archive_hash=542396b6facd6af130920fe792a57df2c6d8be08e5eadcf5e87806ee4d6c30f9
    sed -i "s/^PKG_HASH:=$old_hash$/PKG_HASH:=$archive_hash/" "$ss_makefile"
fi
