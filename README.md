# Universal AIC8800 Linux Wi-Fi Driver (DKMS)

A universal, out-of-tree Linux driver for **AIC Semiconductor AIC8800** series Wi-Fi 6 chips, engineered to survive every `pacman` kernel update and build seamlessly on both custom (Clang/LLVM) and vanilla (GCC) kernels.

## Supported Chipsets & Hardware

- **AIC8800DC**:
  - Mercusys / Mercury MA14H (`2c4e:0126`, `2c4e:0114`) with automatic hardware country-code reading
  - TP-Link Archer TX20U / AX300 (`2357:0147`, `2357:014e`, `2357:0114`)
  - TP-Link TP2 (`3625:0110`)
  - Tenda U2 / AX300 (`2604:0013`, `2604:0014`, `2604:001f`)
  - UGREEN AX300 (`368b:88e5`)
  - Generic AIC8800DC (`a69c:88dc`)
- **AIC8800D80 / AIC8800D80X2 / AIC8800D89X2** (`a69c:8d80`, `a69c:8d81`, `368b:8d91`, `368b:8d99`, etc.)
- **AIC8800DW** (`a69c:88dd`)
- **AIC8800 / AIC8801** (`a69c:8800`, `a69c:8801`)

## Key Features & Universality

1. **Kernel Compatibility (Linux 6.0 to 7.3+)**:
   - **Linux 7.3+ API support**: Handles `.probe_peer` (formerly `.probe_client`), `cfg80211_probe_status` with `link_id` for MLO, and pre-assigned `u64 cookie` passed by value for `remain_on_channel` and `mgmt_tx`.
   - **Linux 7.2 API support**: Fully replaced deprecated/removed `strncpy()` with `strscpy()` / `memcpy()`; supports `remain_on_channel` `rx_addr`.
   - **Older Kernels (6.x)**: Full backward-compatibility maintained through version guards.

2. **Universal Toolchain Support (Clang & GCC)**:
   - Automatically detects whether the target kernel was compiled using Clang/LLVM (such as **CachyOS**) by inspecting `CONFIG_CC_IS_CLANG` in the kernel config.
   - Automatically sets `LLVM=1 LLVM_IAS=1` for Clang kernels, and uses standard GCC for vanilla Arch (`linux`), `linux-lts`, and `linux-zen`.
   - Prevents GCC command-line errors (`-mllvm`, `-fms-anonymous-structs`, etc.) when compiling against Clang-built kernel headers.

3. **Survives Pacman Kernel Updates via DKMS**:
   - Registers with DKMS (`/usr/src/aic8800-<version>/dkms.conf`).
   - Pacman's ALPM hook (`/usr/share/libalpm/hooks/70-dkms-install.hook`) automatically detects when any kernel package is installed or updated and invokes DKMS to rebuild and install the modules (`aic_load_fw.ko` and `aic8800_fdrv.ko`).

4. **Complete Firmware Bundled & Reliable USB Hotplug**:
   - Uses standard kernel firmware loading (`firmware_request_nowarn` / `init` mount namespace lookup) so USB hotplugging and port-switching in `kworker` context load firmware reliably without `ENOENT` failures.
   - Keeps runtime MAC randomization (`CONFIG_SUPPORT_REALTIME_CHANGE_MAC = n`) disabled so NetworkManager does not tear down and reset the VIF right before association.
   - Includes full firmware images for both `aic8800DC` (including MA14H, 2c4e, 2357, 3625 userconfigs and RF patches) and `aic8800D80`.
   - Includes udev rules for automatic USB mode-switching.

---

## Installation

### Recommended: Install via Pacman & DKMS (survives updates)

```bash
# Clone the repository
git clone https://github.com/precomp666/aic8800-driver.git
cd aic8800-driver

# Build and install the Arch package
makepkg -si
```

This installs:
- Driver source to `/usr/src/aic8800-6.4.3.1/`
- DKMS module registered and built for every installed kernel that has its headers installed (by the `dkms` pacman hooks)
- Firmware to `/usr/lib/firmware/aic8800DC` and `/usr/lib/firmware/aic8800D80`
- Udev rules to `/usr/lib/udev/rules.d/99-aic-modeswitch.rules`

### Alternative: Standalone Build & Install (without Arch package)

```bash
make
sudo make install
```

### Check Status

Verify the DKMS module status:
```bash
dkms status
```
Output:
```text
aic8800/6.4.3.1, <kernel-version>, x86_64: installed
```

Load the driver immediately:
```bash
sudo modprobe aic8800_fdrv
```

Check the Wi-Fi interface:
```bash
ip link show wlan0
```

---

## Troubleshooting

- **Missing headers**: Ensure you have the headers for your kernel installed (e.g. `linux-cachyos-headers`, `linux-headers`, or `linux-lts-headers`).
- **Clang package**: If running CachyOS or an LLVM-built kernel, ensure `clang` and `lld` are installed.
- **Mode-switching**: If your device initially enumerates as a USB storage drive (CD-ROM installer), unplug and re-plug or ensure `/usr/bin/eject` is available for udev rules.
