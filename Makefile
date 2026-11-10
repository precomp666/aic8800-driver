CONFIG_AIC_LOADFW_SUPPORT := m
CONFIG_AIC8800_WLAN_SUPPORT := m

obj-$(CONFIG_AIC_LOADFW_SUPPORT)    += aic_load_fw/
obj-$(CONFIG_AIC8800_WLAN_SUPPORT) += aic8800_fdrv/

########## config option ##########
export CONFIG_USE_FW_REQUEST = n
export CONFIG_PREALLOC_RX_SKB = y
export CONFIG_PREALLOC_TXQ = y
###################################

KDIR  ?= /lib/modules/$(shell uname -r)/build
PWD   := $(shell pwd)
KVER  ?= $(shell uname -r)
MODDESTDIR = /lib/modules/$(KVER)/kernel/drivers/net/wireless/aic8800
SUBARCH = $(shell uname -m | sed -e s/i.86/i386/ -e s/armv.l/arm/ -e s/aarch64/arm64/ -e s/loongarch64/loongarch/ -e s/loong64/loongarch/)
ARCH ?= $(SUBARCH)
CROSS_COMPILE ?=

# Match the compiler/toolchain used to build the target/running kernel
# Supports both Clang/LLVM (CachyOS) and GCC (vanilla Arch, LTS, Zen)
MAKEOVERRIDES := $(filter-out LLVM=% LLVM_IAS=%,$(MAKEOVERRIDES))
_KERN_CLANG := $(shell grep -q CONFIG_CC_IS_CLANG $(KDIR)/.config 2>/dev/null && echo 1)
_KERN_LLD := $(shell grep -q CONFIG_LLD_VERSION $(KDIR)/.config 2>/dev/null && echo 1)
_KERN_FLAGS :=
ifeq ($(_KERN_CLANG),1)
  _KERN_FLAGS += LLVM=1 LLVM_IAS=1
endif

MAKEFILE_DIR := $(dir $(realpath $(lastword $(MAKEFILE_LIST))))
FIRMWARE_DEST ?= /lib/firmware
UDEV_RULES_SRC ?= $(MAKEFILE_DIR)tools/aic.rules
UDEV_RULES_DEST ?= /etc/udev/rules.d

all: modules
modules:
	$(MAKE) -C $(KDIR) M=$(PWD) ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE) $(_KERN_FLAGS) modules

install_firmware:
	@mkdir -p $(FIRMWARE_DEST)/aic8800DC $(FIRMWARE_DEST)/aic8800D80
	@if [ -d "$(MAKEFILE_DIR)fw/aic8800DC" ]; then cp -rf $(MAKEFILE_DIR)fw/aic8800DC/* $(FIRMWARE_DEST)/aic8800DC/; fi
	@if [ -d "$(MAKEFILE_DIR)fw/aic8800D80" ]; then cp -rf $(MAKEFILE_DIR)fw/aic8800D80/* $(FIRMWARE_DEST)/aic8800D80/; fi

install_rules:
	@if [ -f "$(UDEV_RULES_SRC)" ]; then install -Dm 644 $(UDEV_RULES_SRC) $(UDEV_RULES_DEST)/aic.rules; fi
	@udevadm trigger 2>/dev/null || true
	@udevadm control --reload 2>/dev/null || true

install_modules:
	mkdir -p $(MODDESTDIR)
	install -p -m 644 aic_load_fw/aic_load_fw.ko  $(MODDESTDIR)/
	install -p -m 644 aic8800_fdrv/aic8800_fdrv.ko  $(MODDESTDIR)/
	/sbin/depmod -a ${KVER}

install: install_firmware install_rules install_modules
	@echo "All components installed successfully!"

uninstall_firmware:
	rm -rf $(FIRMWARE_DEST)/aic8800DC $(FIRMWARE_DEST)/aic8800D80

uninstall_rules:
	rm -f $(UDEV_RULES_DEST)/aic.rules

uninstall_modules:
	rm -rfv $(MODDESTDIR)/aic_load_fw.ko
	rm -rfv $(MODDESTDIR)/aic8800_fdrv.ko
	/sbin/depmod -a ${KVER}

uninstall: uninstall_firmware uninstall_rules uninstall_modules
	@echo "All components uninstalled successfully!"

clean:
	cd aic_load_fw/;make clean;cd ..
	cd aic8800_fdrv/;make clean;cd ..
	rm -rf modules.order Module.symvers .modules.order.cmd ..module-common.o.cmd .Module.symvers.cmd .module-common.o .tmp_versions/

.PHONY: modules install install_firmware install_rules install_modules uninstall uninstall_firmware uninstall_rules uninstall_modules clean
