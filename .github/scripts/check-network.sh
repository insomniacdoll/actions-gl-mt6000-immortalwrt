#!/usr/bin/env bash
set -euo pipefail

required=(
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

case "$1" in
  config)
    # Feature switches do not appear as packages in the image manifest.
    required+=(libbpf dnsmasq_full_nftset dnsmasq_full_ipset luci-app-passwall2_Nftables_Transparent_Proxy)
    forbidden+=(luci-app-passwall2_Iptables_Transparent_Proxy)
    packages=$(sed -n 's/^CONFIG_PACKAGE_\([^=]*\)=y$/\1/p' "$2")
    ;;
  manifest) packages=$(awk '{print $1}' "$2") ;;
  *) echo "Usage: $0 config|manifest FILE" >&2; exit 2 ;;
esac

failed=0
for pkg in "${required[@]}"; do
  if ! grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Missing $pkg in $2"
    failed=1
  fi
done
for pkg in "${forbidden[@]}"; do
  if grep -Fxq "$pkg" <<< "$packages"; then
    echo "::error::Unexpected $pkg in $2"
    failed=1
  fi
done
exit "$failed"
