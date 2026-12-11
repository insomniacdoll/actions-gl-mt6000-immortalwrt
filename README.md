# ImmortalWrt firmware for the GL.iNet GL-MT6000

This repository builds firmware for the GL-MT6000 from [ImmortalWrt](https://github.com/immortalwrt/immortalwrt). The image uses opkg and includes PassWall2 with both Xray and sing-box, along with AdGuard Home, SmartDNS, and ZeroTier. The default LAN address on a fresh configuration is `192.168.88.1`.

OpenClash uses the stable Mihomo core included in the firmware. The build tracks the `main` branch of the Nikki feed and selects its `mihomo-meta` package. [Mihomo package recipe](https://github.com/nikkinikki-org/OpenWrt-nikki/blob/main/mihomo-meta/Makefile)

The image uses firewall4 and nftables for PassWall2 transparent proxying and UPnP. dnsmasq-full supports nftset and ipset. QoSify uses eBPF for traffic classification and CAKE for queue management. Shaping starts disabled on a fresh install. Set the WAN upload and download rates in LuCI before enabling it.

## Download the firmware

Open the latest release and download the file ending in `-glinet_gl-mt6000-squashfs-sysupgrade.bin` for an OpenWrt sysupgrade. The project keeps the three most recent published releases. [GitHub Releases](https://github.com/insomniacdoll/actions-gl-mt6000-immortalwrt/releases)

Each successful workflow run also provides two artifacts. `OpenWrt_firmware_…` contains the firmware and its accompanying files. `OpenWrt_bin_…` contains the full build output, including compiled packages.

## Run a build

GitHub Actions is scheduled to build every Wednesday at 00:00 UTC (08:00 in Shanghai). To start a build manually, open **Actions → Build OpenWrt**, choose **Run workflow**, select `master`, and confirm. [Build workflow](https://github.com/insomniacdoll/actions-gl-mt6000-immortalwrt/actions/workflows/build-openwrt.yml)

Each run fetches ImmortalWrt and its packages and LuCI feeds from `master`. The PassWall2 interface and additional proxy packages come from the official PassWall project's `main` branches. After `make defconfig`, the workflow checks that the selected LuCI apps and proxy cores are still built into the image. CI also verifies the firewall and QoSify packages in the firmware manifest and publishes the resolved `config.full` alongside the GL-MT6000 sysupgrade image. CI installs clang-22 and llvm-22 from Ubuntu packages and uses the host toolchain under `/usr/lib/llvm-22` for QoSify’s eBPF program.

## Customize a build

| File | What to change |
| --- | --- |
| [`.config`](.config) | Device profile, root filesystem size, and built-in packages. The current target is `mediatek/filogic` with a 448 MiB root filesystem partition setting. |
| [`feeds.conf.default`](feeds.conf.default) | Package feed sources and tracking branches. |
| [`diy-part1.sh`](diy-part1.sh) | Custom commands to run before the feed update. |
| [`diy-part2.sh`](diy-part2.sh) | Custom commands to run after feed installation, including the default LAN address change. |
| [`build-openwrt.yml`](.github/workflows/build-openwrt.yml) | Build schedule, configuration checks, artifacts, and release settings. |

## License

The build automation is based on P3TERX's Actions-OpenWrt template and is distributed under the MIT License. [Original template](https://github.com/P3TERX/Actions-OpenWrt) · [License](LICENSE)
