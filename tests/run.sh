#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile

here=$(dirname "$(readlink -f "$0")")

if [ ! -d /sys/module/lisp ]; then
	modprobe -q -a udp_tunnel ip6_udp_tunnel 2> /dev/null
	insmod "$here/../lisp.ko" || exit 1
fi
version=$(cat /sys/module/lisp/version 2> /dev/null)
echo "lisp module: ${version:-without version, not the one of this directory}"

if [ -n "${KSRC:-}" ]; then
	cd "$KSRC/tools/testing/selftests/net" || exit 1
else
	cd "$here" || exit 1
fi
rc=0
for t in "${@:-lisp.sh}"; do
	./"$t" || rc=$?
done
exit $rc
