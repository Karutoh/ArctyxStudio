/* libwayland-client.so.0 — proxy/marshal FFI (inline headers are C-only). */
#include "Libc.arc"

Extern "libwayland-client.so.0" UInt_64 wl_display_connect(Char_8 *name)
Extern "libwayland-client.so.0" Void wl_display_disconnect(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_dispatch(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_dispatch_pending(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_roundtrip(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_flush(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_get_fd(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_prepare_read(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_read_events(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_display_cancel_read(UInt_64 display)
Extern "libwayland-client.so.0" UInt_64 wl_proxy_marshal_array_flags(UInt_64 proxy, UInt_64 opcode, UInt_64 interface, UInt_64 version, UInt_64 flags, UInt_64 args)
Extern "libwayland-client.so.0" UInt_64 wl_proxy_add_listener(UInt_64 proxy, UInt_64 implementation, UInt_64 data)
Extern "libwayland-client.so.0" Void wl_proxy_destroy(UInt_64 proxy)
Extern "libwayland-client.so.0" UInt_64 wl_proxy_get_version(UInt_64 proxy)
Extern "libwayland-client.so.0" Void wl_proxy_set_user_data(UInt_64 proxy, UInt_64 data)
Extern "libwayland-client.so.0" UInt_64 wl_proxy_get_user_data(UInt_64 proxy)

Namespace ehs
{
	Namespace Wayland
	{
		UInt_64 WL_DISPLAY_SYNC = 0
		UInt_64 WL_DISPLAY_GET_REGISTRY = 1
		UInt_64 WL_REGISTRY_BIND = 0
		UInt_64 WL_COMPOSITOR_CREATE_SURFACE = 0
		UInt_64 WL_COMPOSITOR_CREATE_REGION = 1
		UInt_64 WL_SHM_CREATE_POOL = 0
		UInt_64 WL_SHM_POOL_CREATE_BUFFER = 0
		UInt_64 WL_SHM_POOL_DESTROY = 1
		UInt_64 WL_SHM_POOL_RESIZE = 2
		UInt_64 WL_SURFACE_DESTROY = 0
		UInt_64 WL_SURFACE_ATTACH = 1
		UInt_64 WL_SURFACE_DAMAGE = 2
		UInt_64 WL_SURFACE_FRAME = 3
		UInt_64 WL_SURFACE_SET_OPAQUE_REGION = 4
		UInt_64 WL_SURFACE_SET_INPUT_REGION = 5
		UInt_64 WL_SURFACE_COMMIT = 6
		UInt_64 WL_SEAT_GET_POINTER = 0
		UInt_64 WL_SEAT_GET_KEYBOARD = 1
		UInt_64 WL_POINTER_SET_CURSOR = 0
		UInt_64 WL_BUFFER_DESTROY = 0
		UInt_64 WL_SHM_FORMAT_XRGB8888 = 1
		UInt_64 WL_MARSHAL_FLAG_DESTROY = 1

		UInt_64 g_lib = 0
		UInt_64 g_iface_registry = 0
		UInt_64 g_iface_compositor = 0
		UInt_64 g_iface_shm = 0
		UInt_64 g_iface_shm_pool = 0
		UInt_64 g_iface_surface = 0
		UInt_64 g_iface_seat = 0
		UInt_64 g_iface_pointer = 0
		UInt_64 g_iface_keyboard = 0
		UInt_64 g_iface_output = 0
		UInt_64 g_iface_callback = 0
		UInt_64 g_iface_buffer = 0

		UInt_64 EnsureLib()
		{
			If (g_lib != 0)
				Return 0
			Char_8 soname[] = "libwayland-client.so.0"
			g_lib = ehs::Libc::DlOpen(soname, 2)
			If (g_lib == 0)
				Return 1
			Char_8 n0[] = "wl_registry_interface"
			Char_8 n1[] = "wl_compositor_interface"
			Char_8 n2[] = "wl_shm_interface"
			Char_8 n3[] = "wl_shm_pool_interface"
			Char_8 n4[] = "wl_surface_interface"
			Char_8 n5[] = "wl_seat_interface"
			Char_8 n6[] = "wl_callback_interface"
			Char_8 n7[] = "wl_buffer_interface"
			Char_8 n8[] = "wl_pointer_interface"
			Char_8 n9[] = "wl_keyboard_interface"
			Char_8 n10[] = "wl_output_interface"
			g_iface_registry = ehs::Libc::DlSym(g_lib, n0)
			g_iface_compositor = ehs::Libc::DlSym(g_lib, n1)
			g_iface_shm = ehs::Libc::DlSym(g_lib, n2)
			g_iface_shm_pool = ehs::Libc::DlSym(g_lib, n3)
			g_iface_surface = ehs::Libc::DlSym(g_lib, n4)
			g_iface_seat = ehs::Libc::DlSym(g_lib, n5)
			g_iface_callback = ehs::Libc::DlSym(g_lib, n6)
			g_iface_buffer = ehs::Libc::DlSym(g_lib, n7)
			g_iface_pointer = ehs::Libc::DlSym(g_lib, n8)
			g_iface_keyboard = ehs::Libc::DlSym(g_lib, n9)
			g_iface_output = ehs::Libc::DlSym(g_lib, n10)
			If (g_iface_registry == 0)
				Return 1
			If (g_iface_compositor == 0)
				Return 1
			If (g_iface_shm == 0)
				Return 1
			If (g_iface_surface == 0)
				Return 1
			If (g_iface_buffer == 0)
				Return 1
			Return 0
		}

		UInt_64 Connect(Char_8 *name)
		{
			UInt_64 rc = EnsureLib()
			If (rc != 0)
				Return 0
			Return wl_display_connect(name)
		}

		Void Disconnect(UInt_64 display)
		{
			If (display != 0)
			{
				wl_display_disconnect(display)
			}
			Return
		}

		UInt_64 Roundtrip(UInt_64 display)
		{
			Return wl_display_roundtrip(display)
		}

		UInt_64 Dispatch(UInt_64 display)
		{
			Return wl_display_dispatch(display)
		}

		UInt_64 DispatchPending(UInt_64 display)
		{
			Return wl_display_dispatch_pending(display)
		}

		UInt_64 Flush(UInt_64 display)
		{
			Return wl_display_flush(display)
		}

		UInt_64 GetFd(UInt_64 display)
		{
			Return wl_display_get_fd(display)
		}

		UInt_64 PrepareRead(UInt_64 display)
		{
			Return wl_display_prepare_read(display)
		}

		UInt_64 ReadEvents(UInt_64 display)
		{
			Return wl_display_read_events(display)
		}

		Void CancelRead(UInt_64 display)
		{
			wl_display_cancel_read(display)
			Return
		}

		UInt_64 GetRegistry(UInt_64 display)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			UInt_64 ver = wl_proxy_get_version(display)
			UInt_64 reg = wl_proxy_marshal_array_flags(display, WL_DISPLAY_GET_REGISTRY, g_iface_registry, ver, 0, args)
			ehs::Libc::Free(args)
			Return reg
		}

		UInt_64 AddListener(UInt_64 proxy, UInt_64 listener, UInt_64 data)
		{
			Return wl_proxy_add_listener(proxy, listener, data)
		}

		Void Destroy(UInt_64 proxy)
		{
			If (proxy != 0)
			{
				wl_proxy_destroy(proxy)
			}
			Return
		}

		/* registry.bind(name, interface, version) → new_id */
		UInt_64 RegistryBind(UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			/* args: u:name, s:iface->name, u:version, n:id */
			UInt_64 args = ehs::Libc::Malloc(32)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = name
			/* iface->name is first pointer field of wl_interface */
			UInt_64 *ifacePtr = (UInt_64 *)iface
			a[1] = ifacePtr[0]
			a[2] = version
			a[3] = 0
			UInt_64 proxy = wl_proxy_marshal_array_flags(registry, WL_REGISTRY_BIND, iface, version, 0, args)
			ehs::Libc::Free(args)
			Return proxy
		}

		UInt_64 CompositorCreateSurface(UInt_64 compositor)
		{
			UInt_64 args = ehs::Libc::Malloc(8)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			UInt_64 ver = wl_proxy_get_version(compositor)
			UInt_64 surf = wl_proxy_marshal_array_flags(compositor, WL_COMPOSITOR_CREATE_SURFACE, g_iface_surface, ver, 0, args)
			ehs::Libc::Free(args)
			Return surf
		}

		UInt_64 ShmCreatePool(UInt_64 shm, UInt_64 fd, UInt_64 size)
		{
			UInt_64 args = ehs::Libc::Malloc(24)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			a[1] = fd
			a[2] = size
			UInt_64 ver = wl_proxy_get_version(shm)
			UInt_64 pool = wl_proxy_marshal_array_flags(shm, WL_SHM_CREATE_POOL, g_iface_shm_pool, ver, 0, args)
			ehs::Libc::Free(args)
			Return pool
		}

		UInt_64 PoolCreateBuffer(UInt_64 pool, UInt_64 offset, UInt_64 width, UInt_64 height, UInt_64 stride, UInt_64 format)
		{
			UInt_64 args = ehs::Libc::Malloc(48)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			a[1] = offset
			a[2] = width
			a[3] = height
			a[4] = stride
			a[5] = format
			UInt_64 ver = wl_proxy_get_version(pool)
			UInt_64 buf = wl_proxy_marshal_array_flags(pool, WL_SHM_POOL_CREATE_BUFFER, g_iface_buffer, ver, 0, args)
			ehs::Libc::Free(args)
			Return buf
		}

		Void SurfaceAttach(UInt_64 surface, UInt_64 buffer, UInt_64 x, UInt_64 y)
		{
			UInt_64 args = ehs::Libc::Malloc(24)
			If (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = buffer
			a[1] = x
			a[2] = y
			UInt_64 ver = wl_proxy_get_version(surface)
			wl_proxy_marshal_array_flags(surface, WL_SURFACE_ATTACH, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SurfaceDamage(UInt_64 surface, UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			UInt_64 args = ehs::Libc::Malloc(32)
			If (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = x
			a[1] = y
			a[2] = w
			a[3] = h
			UInt_64 ver = wl_proxy_get_version(surface)
			wl_proxy_marshal_array_flags(surface, WL_SURFACE_DAMAGE, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}

		Void SurfaceCommit(UInt_64 surface)
		{
			UInt_64 ver = wl_proxy_get_version(surface)
			wl_proxy_marshal_array_flags(surface, WL_SURFACE_COMMIT, 0, ver, 0, 0)
			Return
		}

		UInt_64 IfaceRegistry()
		{
			EnsureLib()
			Return g_iface_registry
		}

		UInt_64 IfaceCompositor()
		{
			EnsureLib()
			Return g_iface_compositor
		}

		UInt_64 IfaceShm()
		{
			EnsureLib()
			Return g_iface_shm
		}

		UInt_64 IfaceSurface()
		{
			EnsureLib()
			Return g_iface_surface
		}

		UInt_64 IfaceSeat()
		{
			EnsureLib()
			Return g_iface_seat
		}

		UInt_64 IfacePointer()
		{
			EnsureLib()
			Return g_iface_pointer
		}

		UInt_64 IfaceOutput()
		{
			EnsureLib()
			Return g_iface_output
		}

		UInt_64 SeatGetPointer(UInt_64 seat)
		{
			If (seat == 0)
				Return 0
			If (g_iface_pointer == 0)
				Return 0
			UInt_64 args = ehs::Libc::Malloc(8)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			UInt_64 ver = wl_proxy_get_version(seat)
			UInt_64 ptr = wl_proxy_marshal_array_flags(seat, WL_SEAT_GET_POINTER, g_iface_pointer, ver, 0, args)
			ehs::Libc::Free(args)
			Return ptr
		}

		UInt_64 SeatGetKeyboard(UInt_64 seat)
		{
			If (seat == 0)
				Return 0
			If (g_iface_keyboard == 0)
				Return 0
			UInt_64 args = ehs::Libc::Malloc(8)
			If (args == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)args
			a[0] = 0
			UInt_64 ver = wl_proxy_get_version(seat)
			UInt_64 kb = wl_proxy_marshal_array_flags(seat, WL_SEAT_GET_KEYBOARD, g_iface_keyboard, ver, 0, args)
			ehs::Libc::Free(args)
			Return kb
		}

		/* wl_pointer.set_cursor(serial, surface, hotspot_x, hotspot_y) */
		Void PointerSetCursor(UInt_64 pointer, UInt_64 serial, UInt_64 surface, UInt_64 hotX, UInt_64 hotY)
		{
			If (pointer == 0)
				Return
			UInt_64 args = ehs::Libc::Malloc(32)
			If (args == 0)
				Return
			UInt_64 *a = (UInt_64 *)args
			a[0] = serial
			a[1] = surface
			a[2] = hotX
			a[3] = hotY
			UInt_64 ver = wl_proxy_get_version(pointer)
			wl_proxy_marshal_array_flags(pointer, WL_POINTER_SET_CURSOR, 0, ver, 0, args)
			ehs::Libc::Free(args)
			Return
		}
	}
}
