#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile

set -euo pipefail

kernel() {
	case "$1" in
	mainline)
		git clone -q --depth 1 \
			https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git linux
		;;
	net-next)
		git clone -q --depth 1 \
			https://git.kernel.org/pub/scm/linux/kernel/git/netdev/net-next.git linux
		;;
	*)
		curl -sSfL "https://cdn.kernel.org/pub/linux/kernel/v${1%%.*}.x/linux-$1.tar.xz" |
			tar -xJ
		mv "linux-$1" linux
		;;
	esac
}

iproute2() {
	local h=iproute2/include/uapi/linux/if_link.h

	if ! grep -q IFLA_LISP_MAX "$h"; then
		tail -n 1 "$h" | grep -q '^#endif' || {
			echo "$h does not end with its #endif" >&2
			return 1
		}
		{
			head -n -1 "$h"
			sed -n '/LISP section/,$p' lisp_uapi.h
			echo
			tail -n 1 "$h"
		} > "$h.new"
		mv "$h.new" "$h"
	fi
	cd iproute2
	./configure
	make -j"$(nproc)"
}

selftests() {
	local log=$1 rc=0

	shift
	"$@" 2>&1 | tee "$log" || rc=$?
	if grep '\[FAIL\]' "$log"; then
		echo "::error::$log: test failed"
		return 1
	fi
	if grep '\[SKIP\]' "$log" | grep -v 'YNL CLI not usable'; then
		echo "::error::$log: test skipped"
		return 1
	fi
	if ! grep -q '\[ OK \]' "$log"; then
		echo "::error::$log: no test ran (exit $rc)"
		return 1
	fi
	[ "$rc" -eq 0 ] || [ "$rc" -eq 4 ]
}

"$@"
