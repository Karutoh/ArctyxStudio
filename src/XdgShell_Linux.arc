/* xdg-shell protocol tables (split helpers — Arctyx local-var / arg limits). */
#include "Libc.arc"
#include "Wayland.arc"

Namespace ehs
{
	Namespace XdgShell
	{
		Const UInt_64 XDG_WM_BASE_GET_XDG_SURFACE = 2
		Const UInt_64 XDG_WM_BASE_PONG = 3
		Const UInt_64 XDG_SURFACE_GET_TOPLEVEL = 1
		Const UInt_64 XDG_SURFACE_ACK_CONFIGURE = 4
		Const UInt_64 XDG_TOPLEVEL_SET_TITLE = 2
		Const UInt_64 XDG_TOPLEVEL_SET_APP_ID = 3
		Const UInt_64 XDG_TOPLEVEL_MOVE = 5
		Const UInt_64 XDG_TOPLEVEL_RESIZE = 6
		Const UInt_64 XDG_TOPLEVEL_SET_MIN_SIZE = 8
		Const UInt_64 XDG_TOPLEVEL_SET_MAXIMIZED = 9
		Const UInt_64 XDG_TOPLEVEL_UNSET_MAXIMIZED = 10
		Const UInt_64 XDG_TOPLEVEL_SET_MINIMIZED = 13

		UInt_64 RESIZE_NONE = 0
		UInt_64 RESIZE_TOP = 1
		UInt_64 RESIZE_BOTTOM = 2
		UInt_64 RESIZE_LEFT = 4
		UInt_64 RESIZE_TOP_LEFT = 5
		UInt_64 RESIZE_BOTTOM_LEFT = 6
		UInt_64 RESIZE_RIGHT = 8
		UInt_64 RESIZE_TOP_RIGHT = 9
		UInt_64 RESIZE_BOTTOM_RIGHT = 10

		UInt_64 g_xdg_ready = 0
		UInt_64 g_xdg_wm_iface = 0
		UInt_64 g_xdg_surf_iface = 0
		UInt_64 g_xdg_top_iface = 0
		UInt_64 g_xdg_types = 0
		UInt_64 g_xdg_msgs = 0
		UInt_64 g_xdg_ifaces = 0
		UInt_64 g_xdg_sig_empty = 0
		UInt_64 g_xdg_sig_u = 0
		UInt_64 g_xdg_sig_n = 0
		UInt_64 g_xdg_sig_no = 0
		UInt_64 g_xdg_sig_iiii = 0
		UInt_64 g_xdg_sig_s = 0
		UInt_64 g_xdg_sig_iia = 0
		UInt_64 g_xdg_sig_ou = 0
		UInt_64 g_xdg_sig_ouu = 0
		UInt_64 g_xdg_sig_ii = 0
		UInt_64 g_xdg_n_destroy = 0

		UInt_64 Msgs()
		{
			Return g_xdg_msgs
		}

		UInt_64 Types()
		{
			Return g_xdg_types
		}

		UInt_64 DupStr(Char_8 *s)
		{
			UInt_64 src = (UInt_64)s
			UInt_64 n = ehs::Libc::StrLen(src)
			UInt_64 d = ehs::Libc::Malloc(n + 1)
			if (d == 0)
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

		/* max 6 SysV args — verMethods is PackII(version, methodCount) */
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

		Void InitSigs()
		{
			Char_8 tEmpty[] = ""
			Char_8 tU[] = "u"
			Char_8 tN[] = "n"
			Char_8 tNo[] = "no"
			Char_8 tIiii[] = "iiii"
			Char_8 tS[] = "s"
			Char_8 tIia[] = "iia"
			Char_8 tOu[] = "ou"
			Char_8 tOuu[] = "ouu"
			Char_8 tIi[] = "ii"
			Char_8 tDestroy[] = "destroy"
			g_xdg_sig_empty = DupStr(tEmpty)
			g_xdg_sig_u = DupStr(tU)
			g_xdg_sig_n = DupStr(tN)
			g_xdg_sig_no = DupStr(tNo)
			g_xdg_sig_iiii = DupStr(tIiii)
			g_xdg_sig_s = DupStr(tS)
			g_xdg_sig_iia = DupStr(tIia)
			g_xdg_sig_ou = DupStr(tOu)
			g_xdg_sig_ouu = DupStr(tOuu)
			g_xdg_sig_ii = DupStr(tIi)
			g_xdg_n_destroy = DupStr(tDestroy)
			Return
		}

		Void InitWmBase()
		{
			Char_8 tCreatePos[] = "create_positioner"
			Char_8 tGetXdg[] = "get_xdg_surface"
			Char_8 tPong[] = "pong"
			Char_8 tPing[] = "ping"
			Char_8 tWm[] = "xdg_wm_base"
			UInt_64 nCreatePos = DupStr(tCreatePos)
			UInt_64 nGetXdg = DupStr(tGetXdg)
			UInt_64 nPong = DupStr(tPong)
			UInt_64 nPing = DupStr(tPing)
			UInt_64 nmWm = DupStr(tWm)
			UInt_64 base = Msgs()
			UInt_64 types = Types()
			UInt_64 t32 = types + 32
			UInt_64 t40 = types + 40
			UInt_64 m0 = base + 0
			UInt_64 m24 = base + 24
			UInt_64 m48 = base + 48
			UInt_64 m72 = base + 72
			UInt_64 m96 = base + 96
			WriteMsg(m0, g_xdg_n_destroy, g_xdg_sig_empty, types)
			WriteMsg(m24, nCreatePos, g_xdg_sig_n, t32)
			WriteMsg(m48, nGetXdg, g_xdg_sig_no, t40)
			WriteMsg(m72, nPong, g_xdg_sig_u, types)
			WriteMsg(m96, nPing, g_xdg_sig_u, types)
			/* PackII(1, 4) = version | (method_count << 32) */
			UInt_64 pack = 17179869185
			WriteIface(g_xdg_wm_iface, nmWm, pack, m0, 1, m96)
			Return
		}

		Void InitXdgSurface()
		{
			Char_8 tGetTop[] = "get_toplevel"
			Char_8 tSetGeom[] = "set_window_geometry"
			Char_8 tAck[] = "ack_configure"
			Char_8 tConfigure[] = "configure"
			Char_8 tSurf[] = "xdg_surface"
			UInt_64 nGetTop = DupStr(tGetTop)
			UInt_64 nSetGeom = DupStr(tSetGeom)
			UInt_64 nAck = DupStr(tAck)
			UInt_64 nConfigure = DupStr(tConfigure)
			UInt_64 nmSurf = DupStr(tSurf)
			UInt_64 base = Msgs()
			UInt_64 types = Types()
			UInt_64 t56 = types + 56
			UInt_64 m120 = base + 120
			UInt_64 m144 = base + 144
			UInt_64 m168 = base + 168
			UInt_64 m192 = base + 192
			UInt_64 m216 = base + 216
			UInt_64 m240 = base + 240
			WriteMsg(m120, g_xdg_n_destroy, g_xdg_sig_empty, types)
			WriteMsg(m144, nGetTop, g_xdg_sig_n, t56)
			WriteMsg(m168, g_xdg_n_destroy, g_xdg_sig_empty, types)
			WriteMsg(m192, nSetGeom, g_xdg_sig_iiii, types)
			WriteMsg(m216, nAck, g_xdg_sig_u, types)
			WriteMsg(m240, nConfigure, g_xdg_sig_u, types)
			/* PackII(1, 5) */
			UInt_64 pack = 21474836481
			WriteIface(g_xdg_surf_iface, nmSurf, pack, m120, 1, m240)
			Return
		}

		Void InitToplevel()
		{
			Char_8 tSetTitle[] = "set_title"
			Char_8 tSetApp[] = "set_app_id"
			Char_8 tMove[] = "move"
			Char_8 tResize[] = "resize"
			Char_8 tMinSz[] = "set_min_size"
			Char_8 tMax[] = "set_maximized"
			Char_8 tUnmax[] = "unset_maximized"
			Char_8 tMin[] = "set_minimized"
			Char_8 tConfigure[] = "configure"
			Char_8 tClose[] = "close"
			Char_8 tTop[] = "xdg_toplevel"
			UInt_64 nSetTitle = DupStr(tSetTitle)
			UInt_64 nSetApp = DupStr(tSetApp)
			UInt_64 nMove = DupStr(tMove)
			UInt_64 nResize = DupStr(tResize)
			UInt_64 nMinSz = DupStr(tMinSz)
			UInt_64 nMax = DupStr(tMax)
			UInt_64 nUnmax = DupStr(tUnmax)
			UInt_64 nMin = DupStr(tMin)
			UInt_64 nConfigure = DupStr(tConfigure)
			UInt_64 nClose = DupStr(tClose)
			UInt_64 nmTop = DupStr(tTop)
			UInt_64 base = Msgs()
			UInt_64 types = Types()
			UInt_64 m264 = base + 264
			UInt_64 i = 0
			While (i < 14)
			{
				UInt_64 off = i * 24
				UInt_64 msg = m264 + off
				WriteMsg(msg, g_xdg_n_destroy, g_xdg_sig_empty, types)
				++i
			}
			/* opcodes: 2 title, 3 app_id, 5 move, 6 resize, 8 min_size, 9 max, 10 unmax, 13 minimized */
			WriteMsg(m264 + 48, nSetTitle, g_xdg_sig_s, types)
			WriteMsg(m264 + 72, nSetApp, g_xdg_sig_s, types)
			WriteMsg(m264 + 120, nMove, g_xdg_sig_ou, types)
			WriteMsg(m264 + 144, nResize, g_xdg_sig_ouu, types)
			WriteMsg(m264 + 192, nMinSz, g_xdg_sig_ii, types)
			WriteMsg(m264 + 216, nMax, g_xdg_sig_empty, types)
			WriteMsg(m264 + 240, nUnmax, g_xdg_sig_empty, types)
			WriteMsg(m264 + 312, nMin, g_xdg_sig_empty, types)
			UInt_64 mCfg = m264 + 336
			UInt_64 mClose = m264 + 360
			WriteMsg(mCfg, nConfigure, g_xdg_sig_iia, types)
			WriteMsg(mClose, nClose, g_xdg_sig_empty, types)
			/* PackII(1, 14) */
			UInt_64 pack = 60129542145
			WriteIface(g_xdg_top_iface, nmTop, pack, m264, 2, mCfg)
			Return
		}

		Void InitTypesTable()
		{
			UInt_64 types = Types()
			UInt_64 *tp = (UInt_64 *)types
			tp[0] = 0
			tp[5] = g_xdg_surf_iface
			UInt_64 surfIface = ehs::Wayland::IfaceSurface()
			tp[6] = surfIface
			tp[7] = g_xdg_top_iface
			Return
		}

		UInt_64 AllocTables()
		{
			UInt_64 ifaces = ehs::Libc::Malloc(128)
			UInt_64 msgs = ehs::Libc::Malloc(768)
			UInt_64 types = ehs::Libc::Malloc(256)
			if (ifaces == 0)
				Return 1
			if (msgs == 0)
				Return 1
			if (types == 0)
				Return 1
			g_xdg_ifaces = ifaces
			g_xdg_msgs = msgs
			g_xdg_types = types
			ehs::Libc::Memset(ifaces, 0, 128)
			ehs::Libc::Memset(msgs, 0, 768)
			ehs::Libc::Memset(types, 0, 256)
			g_xdg_wm_iface = ifaces
			g_xdg_surf_iface = ifaces + 40
			g_xdg_top_iface = ifaces + 80
			Return 0
		}

		UInt_64 Init()
		{
			if (g_xdg_ready != 0)
				Return 0
			UInt_64 rc = AllocTables()
			if (rc != 0)
				Return 1
			InitTypesTable()
			InitSigs()
			InitWmBase()
			InitXdgSurface()
			InitToplevel()
			g_xdg_ready = 1
			Return 0
		}

		UInt_64 IfaceWmBase()
		{
			Init()
			Return g_xdg_wm_iface
		}

		UInt_64 IfaceSurface()
		{
			Init()
			Return g_xdg_surf_iface
		}

		UInt_64 IfaceToplevel()
		{
			Init()
			Return g_xdg_top_iface
		}

		UInt_64 GetXdgSurface(UInt_64 wm, UInt_64 surface)
		{
			Init()
			UInt_64 args = ehs::Libc::Malloc(16)
			if (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			a[1] = surface
			UInt_64 ver = wl_proxy_get_version(wm)
			UInt_64 xdg = wl_proxy_marshal_array_flags(wm, XDG_WM_BASE_GET_XDG_SURFACE, g_xdg_surf_iface, ver, 0, args)
			ehs::Libc::Free(args)
			Return xdg
		}

		UInt_64 GetToplevel(UInt_64 xdgSurface)
		{
			Init()
			UInt_64 args = ehs::Libc::Malloc(8)
			if (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			UInt_64 ver = wl_proxy_get_version(xdgSurface)
			UInt_64 top = wl_proxy_marshal_array_flags(xdgSurface, XDG_SURFACE_GET_TOPLEVEL, g_xdg_top_iface, ver, 0, args)
			ehs::Libc::Free(args)
			Return top
		}

		Void Pong(UInt_64 wm, UInt_64 serial)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = serial
			UInt_64 ver = wl_proxy_get_version(wm)
			wl_proxy_marshal_array_flags(wm, XDG_WM_BASE_PONG, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void AckConfigure(UInt_64 xdgSurface, UInt_64 serial)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = serial
			UInt_64 ver = wl_proxy_get_version(xdgSurface)
			wl_proxy_marshal_array_flags(xdgSurface, XDG_SURFACE_ACK_CONFIGURE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SetTitle(UInt_64 toplevel, Char_8 *title)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = (UInt_64)title
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_SET_TITLE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SetAppId(UInt_64 toplevel, Char_8 *appId)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = (UInt_64)appId
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_SET_APP_ID, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void Move(UInt_64 toplevel, UInt_64 seat, UInt_64 serial)
		{
			UInt_64 args = ehs::Libc::Malloc(16)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = seat
			a[1] = serial
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_MOVE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void Resize(UInt_64 toplevel, UInt_64 seat, UInt_64 serial, UInt_64 edges)
		{
			UInt_64 args = ehs::Libc::Malloc(24)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = seat
			a[1] = serial
			a[2] = edges
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_RESIZE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SetMinSize(UInt_64 toplevel, UInt_64 w, UInt_64 h)
		{
			UInt_64 args = ehs::Libc::Malloc(16)
			if (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = w
			a[1] = h
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_SET_MIN_SIZE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SetMaximized(UInt_64 toplevel)
		{
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_SET_MAXIMIZED, 0, ver, 0, 0)
			Return
		}

		Void UnsetMaximized(UInt_64 toplevel)
		{
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_UNSET_MAXIMIZED, 0, ver, 0, 0)
			Return
		}

		Void SetMinimized(UInt_64 toplevel)
		{
			UInt_64 ver = wl_proxy_get_version(toplevel)
			wl_proxy_marshal_array_flags(toplevel, XDG_TOPLEVEL_SET_MINIMIZED, 0, ver, 0, 0)
			Return
		}
	}
}
