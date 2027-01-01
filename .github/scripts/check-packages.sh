#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 || ( $1 != config && $1 != manifest ) ]]; then
  echo "Usage: $0 config|manifest FILE PROFILE" >&2
  exit 2
fi

required=(
  kmod-wireguard wireguard-tools luci-proto-wireguard
  apk-openssl luci-app-package-manager
  firewall4 nftables-json dnsmasq-full miniupnpd-nftables ipset kmod-ipt-ipset
  kmod-nft-core kmod-nft-fib kmod-nft-nat kmod-nft-fullcone kmod-nft-offload
  kmod-nft-socket kmod-nft-tproxy luci-app-passwall2 luci-app-openclash mihomo-meta
  luci-app-qosify luci-i18n-qosify-zh-cn qosify tc-bpf kmod-ifb
  kmod-sched-core kmod-sched-cake kmod-sched-bpf kmod-sched-flower
)
forbidden=(
  firewall miniupnpd-iptables iptables ip6tables iptables-zz-legacy ip6tables-zz-legacy
  iptables-nft ip6tables-nft xtables-legacy xtables-nft iptables-mod-tproxy kmod-ipt-offload
  luci-app-qos-legacy qos-scripts tc-tiny
)

# Include the selected LuCI apps and Rclone web UIs, excluding *_INCLUDE_* flags.
apps=$(sed -nE 's/^CONFIG_PACKAGE_(luci-app-[[:alnum:]-]+|rclone-ng|rclone-webui-react)=y$/\1/p' "$3")

case "$1" in
  config)
    if ! grep -Fxq 'CONFIG_USE_APK=y' "$2" || grep -Eq '^CONFIG_PACKAGE_(opkg|apk-mbedtls)=[ym]$' "$2"; then
      echo "::error::Expected CONFIG_USE_APK=y with opkg and apk-mbedtls disabled in $2"
      exit 1
    fi
    # Feature switches do not appear as packages in the image manifest.
    required+=(libbpf dnsmasq_full_nftset dnsmasq_full_ipset luci-app-passwall2_Nftables_Transparent_Proxy)
    forbidden+=(luci-app-passwall2_Iptables_Transparent_Proxy)
    packages=$(sed -n 's/^CONFIG_PACKAGE_\([^=]*\)=y$/\1/p' "$2")
    ;;
  manifest)
    forbidden+=(opkg apk-mbedtls)
    packages=$(awk '{print $1}' "$2")
    ;;
esac

failed=0
while IFS= read -r pkg; do
  [[ -n "$pkg" ]] || continue
  if ! grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Missing $pkg in $2"
    failed=1
  fi
done < <(printf '%s\n' "${required[@]}" "$apps" | sort -u)
for pkg in "${forbidden[@]}"; do
  if grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Unexpected $pkg in $2"
    failed=1
  fi
done
exit "$failed"
