# lisp-kmod

[![ci](https://github.com/vjardin/lisp-kmod/actions/workflows/ci.yml/badge.svg)](https://github.com/vjardin/lisp-kmod/actions/workflows/ci.yml)

The LISP data plane of Linux (RFC 9300) as a module built out of tree, for
the kernels that do not have it yet: `drivers/net/lisp.c` of the series posted
to netdev, as it is, for Linux 6.18 up to net-next, until it is merged.

The version of the series is in `UPSTREAM` and in `modinfo lisp`.

## Build and install

The kernel needs `CONFIG_INET`, `CONFIG_NET_UDP_TUNNEL` and `CONFIG_GRO_CELLS`
(VXLAN or GENEVE select them) and `CONFIG_LWTUNNEL`: the build stops
otherwise.

    make                       # for the running kernel
    make KDIR=/path/to/build   # for the kernel built there (its O=)
    sudo make install          # in /lib/modules/<release>/updates

or with DKMS (`dkms.conf`). `ip link add ... type lisp` then loads it, as it
will load the driver of the kernel. ip must know the lisp link type: see the
iproute2 series,
https://lore.kernel.org/all/20261127-iproute2-lisp-v1-0-df8ea175bc06@free.fr/

## Test

    sudo [KSRC=DIR] tests/run.sh [lisp.sh] [lisp_scale.sh]

loads `lisp.ko` and runs the selftests of the series: the copies of `tests/`,
or those of a kernel tree of the series in `KSRC`, where `lisp.sh` also finds
the YNL tool for the attributes that ip does not send (that check is skipped
otherwise). `tests/vng.sh KDIR` runs them in a virtme-ng machine that boots
the kernel built in `KDIR`.

## A new version of the series

    ./import.sh /path/to/linux for-upstream/lisp-v4

takes the driver, its link attributes and the selftests as they are.
