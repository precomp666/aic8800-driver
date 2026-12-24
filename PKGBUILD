# Maintainer: precomp666 <precomp666@gmail.com>

pkgname=aic8800-dkms
pkgver=6.4.3.1
pkgrel=7
pkgdesc="Universal AIC8800 (D80/DC/DW) Wi-Fi driver supporting custom and vanilla kernels with DKMS"
arch=('any')
url="https://github.com/precomp666/aic8800-driver"
license=('GPL-2.0-only')
depends=('dkms')
optdepends=(
    'linux-headers: stock Arch Linux kernel headers'
    'linux-cachyos-headers: CachyOS kernel headers'
    'linux-lts-headers: Arch Linux LTS kernel headers'
    'linux-zen-headers: Arch Linux Zen kernel headers'
    'clang: required for kernels built with clang (e.g. CachyOS)'
)
provides=('aic8800' 'aic8800-fdrv-dkms')
conflicts=('aic8800' 'aic8800-fdrv-dkms')

package() {
    local dkms_dest="${pkgdir}/usr/src/aic8800-${pkgver}"

    # Install source for DKMS
    install -dm 755 "${dkms_dest}"
    cp -r "${startdir}/aic_load_fw"   "${dkms_dest}/"
    cp -r "${startdir}/aic8800_fdrv"  "${dkms_dest}/"
    # Drop artifacts left behind by local in-tree builds
    find "${dkms_dest}" -type f \( -name '*.o' -o -name '*.ko' -o -name '*.mod' \
        -o -name '*.mod.c' -o -name '*.cmd' -o -name '*.o.d' -o -name '*.a' \
        -o -name 'modules.order' -o -name 'Module.symvers' \) -delete
    install -Dm 644 "${startdir}/Makefile" "${dkms_dest}/Makefile"
    install -Dm 644 "${startdir}/Kconfig"  "${dkms_dest}/Kconfig"
    install -Dm 644 "${startdir}/dkms.conf" "${dkms_dest}/dkms.conf"

    # Install firmware
    install -dm 755 "${pkgdir}/usr/lib/firmware/aic8800DC"
    cp -r "${startdir}/fw/aic8800DC"/* "${pkgdir}/usr/lib/firmware/aic8800DC/"

    install -dm 755 "${pkgdir}/usr/lib/firmware/aic8800D80"
    cp -r "${startdir}/fw/aic8800D80"/* "${pkgdir}/usr/lib/firmware/aic8800D80/"

    # Install udev modeswitch rules
    install -Dm 644 "${startdir}/tools/aic.rules" "${pkgdir}/usr/lib/udev/rules.d/99-aic-modeswitch.rules"
    install -Dm 644 "${startdir}/README.md" "${pkgdir}/usr/share/doc/${pkgname}/README.md"
}
