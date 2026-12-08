#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile

set -eu

if [ $# -lt 1 ]; then
	echo "usage: $0 KDIR [TEST...]" >&2
	exit 1
fi
kdir=$(readlink -f "$1")
shift
here=$(dirname "$(readlink -f "$0")")

make -s -C "$here/.." KDIR="$kdir"
exec vng --run "$kdir" --user root --cpus "${CPUS:-4}" --memory "${MEM:-4G}" \
	--exec "export PATH='$PATH' KSRC='${KSRC:-}' PYTHONPATH='${PYTHONPATH:-}' KSFT_MACHINE_SLOW='${KSFT_MACHINE_SLOW:-}'; $here/run.sh $* 2>&1"
