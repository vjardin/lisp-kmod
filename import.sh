#!/bin/sh
# SPDX-License-Identifier: GPL-2.0
# Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile

set -eu

if [ $# -lt 2 ]; then
	echo "usage: $0 KERNEL_GIT_DIR REV [LABEL]" >&2
	exit 1
fi
git_dir=$1
commit=$(git -C "$git_dir" rev-parse --verify "$2^{commit}")
label=${3:-$(basename "$2" | sed 's/^lisp-//')}
version=$label-$(git -C "$git_dir" rev-parse --short=12 "$commit")
here=$(dirname "$(readlink -f "$0")")

show() {
	git -C "$git_dir" show "$commit:$1"
}

show drivers/net/lisp.c > "$here/lisp.c"

{
	echo "/* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note */"
	echo
	show include/uapi/linux/if_link.h |
		sed -n '/^\/\* LISP section \*\//,/^#define IFLA_LISP_MAX/p'
} > "$here/lisp_uapi.h"
if ! grep -q '^#define IFLA_LISP_MAX' "$here/lisp_uapi.h"; then
	echo "$0: no LISP section in include/uapi/linux/if_link.h" >&2
	exit 1
fi

net=tools/testing/selftests/net
for f in lisp.sh lisp_scale.sh lib.sh lib/sh/defer.sh; do
	mkdir -p "$here/tests/$(dirname "$f")"
	show "$net/$f" > "$here/tests/$f"
done
chmod +x "$here/tests/lisp.sh" "$here/tests/lisp_scale.sh"

cat > "$here/UPSTREAM" << EOF
version: $version
commit: $commit
from: $2
subject: $(git -C "$git_dir" log -1 --format=%s "$commit")
date: $(git -C "$git_dir" log -1 --format=%cs "$commit")
EOF

sed "s/@VERSION@/$version/" "$here/dkms.conf.in" > "$here/dkms.conf"

echo "imported $version: $(git -C "$git_dir" log -1 --format='%h %s' "$commit")"
