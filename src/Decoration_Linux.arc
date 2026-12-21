/* zxdg_decoration_unstable_v1 — request server-side min/max/close. */
#include "Libc.arc"
#include "Wayland.arc"
#include "XdgShell.arc"

Namespace ehs
{
	Namespace Decoration
	{
		UInt_64 MODE_CLIENT = 1
		UInt_64 MODE_SERVER = 2

		UInt_64 g_ready = 0
		UInt_64 g_mgr = 0
		UInt_64 g_deco = 0
		UInt_64 g_mode = 0
		UInt_64 g_mgr_iface = 0
		UInt_64 g_deco_iface = 0
		UInt_64 g_msgs = 0
		UInt_64 g_types = 0
		UInt_64 g_ifaces = 0
		UInt_64 g_sig_empty = 0
		UInt_64 g_sig_no = 0
		UInt_64 g_sig_u = 0
		UInt_64 g_n_destroy = 0
		UInt_64 g_listener = 0

		UInt_64 DupStr(Char_8 *s)
		{
			UInt_64 src = (UInt_64)s
			UInt_64 n = ehs::Libc::StrLen(src)
			UInt_64 d = ehs::Libc::Malloc(n + 1)
			If (d == 0)
				Return 0
			ehs::Libc::Memcpy(d, src, n + 1)
			Return d
		}

		Void WriteMsg(UInt_64 msg, UInt_64 name, UInt_64 sig, UInt_64 types)
		{
			UInt_64 *m = (UInt_64 *)msg
			m[0] = name
			m[1] = sig
			m[2] = types
			Return
		}

		Void WriteIface(UInt_64 iface, UInt_64 name, UInt_64 verMethods, UInt_64 methods, UInt_64 eventCount, UInt_64 events)
		{
			UInt_64 *p = (UInt_64 *)iface
			p[0] = name
			p[1] = verMethods
			p[2] = methods
			p[3] = eventCount
			p[4] = events
			Return
		}

		UInt_64 Init()
		{
			If (g_ready != 0)
				Return 0
			g_ifaces = ehs::Libc::Malloc(96)
			g_msgs = ehs::Libc::Malloc(256)
			g_types = ehs::Libc::Malloc(64)
			If (g_ifaces == 0)
				Return 1
			If (g_msgs == 0)
				Return 1
			If (g_types == 0)
				Return 1
			ehs::Libc::Memset(g_ifaces, 0, 96)
			ehs::Libc::Memset(g_msgs, 0, 256)
			ehs::Libc::Memset(g_types, 0, 64)
			g_mgr_iface = g_ifaces
			g_deco_iface = g_ifaces + 40
			Char_8 tEmpty[] = ""
			Char_8 tNo[] = "no"
			Char_8 tU[] = "u"
			Char_8 tDestroy[] = "destroy"
			Char_8 tGet[] = "get_toplevel_decoration"
			Char_8 tSetMode[] = "set_mode"
			Char_8 tUnset[] = "unset_mode"
			Char_8 tCfg[] = "configure"
			Char_8 tMgr[] = "zxdg_decoration_manager_v1"
			Char_8 tDeco[] = "zxdg_toplevel_decoration_v1"
			g_sig_empty = DupStr(tEmpty)
			g_sig_no = DupStr(tNo)
			g_sig_u = DupStr(tU)
			g_n_destroy = DupStr(tDestroy)
			UInt_64 nGet = DupStr(tGet)
			UInt_64 nSet = DupStr(tSetMode)
			UInt_64 nUnset = DupStr(tUnset)
			UInt_64 nCfg = DupStr(tCfg)
			UInt_64 nmMgr = DupStr(tMgr)
			UInt_64 nmDeco = DupStr(tDeco)
			UInt_64 *tp = (UInt_64 *)g_types
			tp[0] = g_deco_iface
			tp[1] = ehs::XdgShell::IfaceToplevel()
			/* manager methods: destroy, get_toplevel_decoration */
			WriteMsg(g_msgs + 0, g_n_destroy, g_sig_empty, g_types)
			WriteMsg(g_msgs + 24, nGet, g_sig_no, g_types)
			/* PackII(1, 2) */
			WriteIface(g_mgr_iface, nmMgr, 8589934593, g_msgs, 0, 0)
			/* deco methods: destroy, set_mode, unset_mode; event configure */
			WriteMsg(g_msgs + 48, g_n_destroy, g_sig_empty, g_types)
			WriteMsg(g_msgs + 72, nSet, g_sig_u, g_types)
			WriteMsg(g_msgs + 96, nUnset, g_sig_empty, g_types)
			WriteMsg(g_msgs + 120, nCfg, g_sig_u, g_types)
			/* PackII(1, 3) */
			WriteIface(g_deco_iface, nmDeco, 12884901889, g_msgs + 48, 1, g_msgs + 120)
			g_ready = 1
			Return 0
		}

		UInt_64 IfaceManager()
		{
			Init()
			Return g_mgr_iface
		}

		Void TryBind(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nMgr[] = "zxdg_decoration_manager_v1"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nMgr)
			If (cmp != 0)
				Return
			If (g_mgr != 0)
				Return
			Init()
			g_mgr = ehs::Wayland::RegistryBind(registry, name, g_mgr_iface, 1)
			Return
		}

		Void OnConfigure(UInt_64 data, UInt_64 deco, UInt_64 mode)
		{
			g_mode = mode
			Return
		}

		Void RequestServer(UInt_64 toplevel)
		{
			If (g_mgr == 0)
				Return
			If (toplevel == 0)
				Return
			If (g_deco != 0)
				Return
			UInt_64 args = ehs::Libc::Malloc(16)
			If (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			a[1] = toplevel
			UInt_64 ver = wl_proxy_get_version(g_mgr)
			g_deco = wl_proxy_marshal_array_flags(g_mgr, 1, g_deco_iface, ver, 0, args)
			ehs::Libc::Free(args)
			If (g_deco == 0)
				Return
			UInt_64 fn = FnAddr(OnConfigure)
			g_listener = ehs::Libc::Malloc(8)
			If (g_listener != 0)
			{
				UInt_64 *lp = (UInt_64 *)g_listener
				lp[0] = fn
				ehs::Wayland::AddListener(g_deco, g_listener, 0)
			}
			UInt_64 args2 = ehs::Libc::Malloc(8)
			If (args2 == 0)
				Return
			UInt_64 *b = (UInt_64 *)args2
			b[0] = MODE_SERVER
			UInt_64 ver2 = wl_proxy_get_version(g_deco)
			wl_proxy_marshal_array_flags(g_deco, 1, 0, ver2, 0, args2)
			ehs::Libc::Free(args2)
			g_mode = MODE_SERVER
			Return
		}

		UInt_64 ServerSide()
		{
			If (g_mode == MODE_SERVER)
				Return 1
			Return 0
		}

		UInt_64 HasManager()
		{
			If (g_mgr == 0)
				Return 0
			Return 1
		}
	}
}
