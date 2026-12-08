/* SPDX-License-Identifier: GPL-2.0 */
/* Copyright (c) 2026 Vincent Jardin <vjardin@free.fr>, Free Mobile */
#include <linux/version.h>
#include <linux/module.h>
#include <linux/if_link.h>
#include <linux/slab.h>
#include <net/netdev_lock.h>
#include <net/udp_tunnel.h>

#ifndef IFLA_LISP_MAX
#include "lisp_uapi.h"
#endif

#ifndef kzalloc_obj
#define kzalloc_obj(obj, ...) lisp_kzalloc_obj(obj, ##__VA_ARGS__, GFP_KERNEL)
#define lisp_kzalloc_obj(obj, gfp, ...) ((typeof(obj) *)kzalloc(sizeof(obj), gfp))
#endif

typedef void lisp_setup_sk_t(struct net *, struct sock *, struct udp_tunnel_sock_cfg *);
typedef void lisp_release_sk_t(struct sock *);
typedef struct dst_entry *lisp_dst6_sk_t(struct sk_buff *, struct net_device *, struct net *,
					 struct sock *, int, struct in6_addr *,
					 const struct ip_tunnel_key *, __be16, __be16, u8,
					 struct dst_cache *);

#define lisp_sk(fn, type, s) _Generic(&(fn), type *: (s), default: (s)->sk_socket)

#define setup_udp_tunnel_sock(n, s, c) \
	setup_udp_tunnel_sock(n, lisp_sk(setup_udp_tunnel_sock, lisp_setup_sk_t, s), c)
#define udp_tunnel_sock_release(s) \
	udp_tunnel_sock_release(lisp_sk(udp_tunnel_sock_release, lisp_release_sk_t, s))
#define udp_tunnel6_dst_lookup(b, d, n, s, ...) \
	udp_tunnel6_dst_lookup(b, d, n, lisp_sk(udp_tunnel6_dst_lookup, lisp_dst6_sk_t, s), \
			       __VA_ARGS__)

#if LINUX_VERSION_CODE < KERNEL_VERSION(7, 3, 0)
#define unregister_netdevice_queue_net(net, dev, head) \
	unregister_netdevice_queue(dev, head)
#endif

MODULE_VERSION(LISP_KMOD_VERSION);
