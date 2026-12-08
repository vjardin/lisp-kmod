# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile

ifdef CONFIG_MODULES
ifneq ($(shell [ $(VERSION) -gt 6 -o \( $(VERSION) -eq 6 -a $(PATCHLEVEL) -ge 18 \) ] && echo y),y)
$(error the LISP module needs Linux 6.18 or later, not $(KERNELRELEASE))
endif
ifndef CONFIG_INET
$(error the LISP module needs CONFIG_INET)
endif
ifndef CONFIG_NET_UDP_TUNNEL
$(error the LISP module needs CONFIG_NET_UDP_TUNNEL, which VXLAN or GENEVE select)
endif
ifndef CONFIG_GRO_CELLS
$(error the LISP module needs CONFIG_GRO_CELLS, which VXLAN or GENEVE select)
endif
ifndef CONFIG_LWTUNNEL
$(error the LISP module needs CONFIG_LWTUNNEL)
endif
ifdef CONFIG_LISP
$(warning this kernel has its own LISP driver (CONFIG_LISP): use it instead)
endif
endif

LISP_KMOD_VERSION := $(shell sed -n 's/^version: //p' $(src)/UPSTREAM)

obj-m := lisp.o
ccflags-y := -include $(src)/compat.h -DLISP_KMOD_VERSION='"$(LISP_KMOD_VERSION)"'
