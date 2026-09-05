#include <linux/module.h>
#include <linux/export-internal.h>
#include <linux/compiler.h>

MODULE_INFO(name, KBUILD_MODNAME);

__visible struct module __this_module
__section(".gnu.linkonce.this_module") = {
	.name = KBUILD_MODNAME,
	.init = init_module,
#ifdef CONFIG_MODULE_UNLOAD
	.exit = cleanup_module,
#endif
	.arch = MODULE_ARCH_INIT,
};

KSYMTAB_FUNC(get_fw_path, "");
SYMBOL_FLAGS(get_fw_path, 0x00);
KSYMTAB_FUNC(get_testmode, "");
SYMBOL_FLAGS(get_testmode, 0x00);
KSYMTAB_FUNC(set_testmode, "");
SYMBOL_FLAGS(set_testmode, 0x00);
KSYMTAB_FUNC(get_hardware_info, "");
SYMBOL_FLAGS(get_hardware_info, 0x00);
KSYMTAB_FUNC(get_userconfig_xtal_cap, "");
SYMBOL_FLAGS(get_userconfig_xtal_cap, 0x00);
KSYMTAB_FUNC(get_userconfig_txpwr_idx, "");
SYMBOL_FLAGS(get_userconfig_txpwr_idx, 0x00);
KSYMTAB_FUNC(get_userconfig_txpwr_ofst, "");
SYMBOL_FLAGS(get_userconfig_txpwr_ofst, 0x00);
KSYMTAB_FUNC(aicwf_prealloc_txq_alloc, "");
SYMBOL_FLAGS(aicwf_prealloc_txq_alloc, 0x00);

MODULE_INFO(depends, "");

MODULE_ALIAS("usb:vA69Cp8800d*dc*dsc*dp*ic*isc*ip*in*");
MODULE_ALIAS("usb:vA69Cp8801d*dc*dsc*dp*ic*isc*ip*in*");

MODULE_INFO(srcversion, "4E417C2DE9076782B67B07A");
