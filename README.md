# ImmortalWrt for GL.iNet GL-MT6000

GitHub Actions builds [ImmortalWrt master](https://github.com/immortalwrt/immortalwrt) every Wednesday at 00:00 UTC (08:00 in Shanghai). The GL-MT6000 uses the `glinet_gl-mt6000` profile on `mediatek/filogic`. The default LAN address is `192.168.88.1`.

## Network defaults

WireGuard includes the kernel module, `wg` and LuCI support. In **Network → Interfaces → Add new interface**, select **WireGuard VPN**. The image contains no WireGuard keys, peers or open VPN ports.

The WAN uses IPv4. On the first boot after each flash, **including upgrades that keep settings**, the [network defaults](files/etc/uci-defaults/99-mt6000-ipv4-wan) disable WAN6 autostart, WAN IPv6 negotiation, LAN prefix assignment, router advertisements, DHCPv6 and NDP proxying. They clear the automatic ULA prefix and enable AAAA filtering in the first dnsmasq instance. IPv4 DHCP and LAN IPv6 link-local discovery remain available.

The [sysctl settings](files/etc/sysctl.d/98-local-v4.conf) disable IPv6 forwarding and IPv6 on the GL-MT6000 WAN device (`eth1`). The [firewall rules](files/etc/nftables.d/98-local-v4.nft) reject outbound and forwarded IPv6 on that device. To enable public IPv6 after flashing, remove both `98-local-v4` files from `/etc/sysctl.d/` and `/etc/nftables.d/`, restore the WAN6, LAN and DNS settings in LuCI, and reboot.

## Build outputs

The workflow keeps the three latest [GitHub Releases](https://github.com/insomniacdoll/actions-gl-mt6000-immortalwrt/releases). In **Actions**, download `OpenWrt_firmware_*` for the firmware and metadata or `OpenWrt_bin_*` for the full build output, including compiled packages.

| File | Purpose |
| --- | --- |
| `*-glinet_gl-mt6000-squashfs-sysupgrade.bin` | Upgrade a compatible OpenWrt installation on the GL-MT6000. |
| `config.full` | Resolved build settings. |
| `*.manifest` | Packages included in the firmware. |

## Package management

The firmware uses `apk-openssl`. Run `apk update` to refresh indexes and `apk add <package>` to install a package. When upgrading from an opkg build, reinstall any extra packages from compatible APK sources. Old `.ipk` files and opkg feed lists are incompatible with APK.

The build uses all feeds in [feeds.conf.default](feeds.conf.default). Only repositories available on the ImmortalWrt snapshot server are enabled in `/etc/apk/repositories.d/distfeeds.list`. Use the matching `OpenWrt_bin_*` artifact for packages from build-only feeds such as PassWall2.

## Copy and customize

1. Fork the repository or copy all files, including `.config` and `.github/`. Enable GitHub Actions.
2. Edit [`.config`](.config) to select packages and set the root filesystem partition size (448 MiB by default). Review the [package checks](.github/scripts/check-packages.sh) when changing defaults.
3. Adjust the [package feeds](feeds.conf.default), [LAN address](diy-part2.sh) or [build schedule](.github/workflows/build-openwrt.yml).
4. Commit your changes to the default branch. Select **Actions → Build OpenWrt → Run workflow**.

## Main packages

- **Administration** — LuCI with Simplified Chinese translations, Argon, system statistics, ttyd and Wake-on-LAN.
- **Networking** — WireGuard, firewall4, nftables, dnsmasq-full, AdGuard Home, SmartDNS, ZeroTier and QoSify with CAKE.
- **Proxies** — PassWall2 with Xray and sing-box, OpenClash with the stable Mihomo core, and HomeProxy.
- **File services** — aria2, rclone and vsftpd.

QoSify starts disabled. Set the WAN upload and download rates in LuCI before enabling traffic shaping.

## Licence

The build scripts are based on [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt) and use the [MIT Licence](LICENSE). ImmortalWrt and its packages retain their respective licences.
