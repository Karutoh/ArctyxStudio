/* Pure-Arctyx Wayland xdg-shell window (no libarctyx_studio.so). */
#include "Libc.arc"
#include "Wayland.arc"
#include "XdgShell.arc"
#include "Xkb.arc"
#include "Buffer.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Git.arc"
#include "Decoration.arc"
#include "Setup.arc"

Namespace ehs
{
	Namespace Window
	{
		UInt_64 g_display = 0
		UInt_64 g_registry = 0
		UInt_64 g_compositor = 0
		UInt_64 g_shm = 0
		UInt_64 g_wm = 0
		UInt_64 g_surface = 0
		UInt_64 g_xdg_surface = 0
		UInt_64 g_toplevel = 0
		UInt_64 g_pool = 0
		UInt_64 g_buffer = 0
		UInt_64 g_pixels = 0
		UInt_64 g_pool_fd = 18446744073709551615
		UInt_64 g_width = 960
		UInt_64 g_height = 600
		/* Last non-maximized size — restored when unmaximizing / next launch. */
		UInt_64 g_restore_w = 960
		UInt_64 g_restore_h = 600
		/* Screen position (saved for session restore; Wayland clients cannot set it). */
		UInt_64 g_pos_x = 0
		UInt_64 g_pos_y = 0
		UInt_64 g_want_max = 0
		UInt_64 g_geom_loaded = 0
		UInt_64 g_output = 0
		UInt_64 g_out_listener = 0
		UInt_64 g_out_w = 0
		UInt_64 g_out_h = 0
		UInt_64 g_running = 0
		UInt_64 g_configured = 0
		UInt_64 g_reg_listener = 0
		UInt_64 g_wm_listener = 0
		UInt_64 g_xdg_listener = 0
		UInt_64 g_top_listener = 0
		UInt_64 g_seat = 0
		UInt_64 g_seat_listener = 0
		UInt_64 g_pointer = 0
		UInt_64 g_ptr_listener = 0
		UInt_64 g_ptr_x = 0
		UInt_64 g_ptr_y = 0
		UInt_64 g_ptr_inside = 0
		UInt_64 g_ptr_buttons = 0
		UInt_64 g_ptr_click = 0
		UInt_64 g_ptr_dblclick = 0
		UInt_64 g_ptr_rclick = 0
		UInt_64 g_last_click_ms = 0
		UInt_64 g_last_click_x = 0
		UInt_64 g_last_click_y = 0
		/* Wheel notches queued for Ui (seat v1 axis, applied immediately). */
		UInt_64 g_wheel_down = 0
		UInt_64 g_wheel_up = 0
		UInt_64 g_wheel_right = 0
		UInt_64 g_wheel_left = 0
		UInt_64 g_ptr_serial = 0
		UInt_64 g_keyboard = 0
		UInt_64 g_kb_listener = 0
		UInt_64 g_kb_focused = 0
		UInt_64 g_kb_key = 0
		UInt_64 g_kb_pending = 0
		UInt_64 g_hold_on = 0
		UInt_64 g_hold_key = 0
		UInt_64 g_hold_sym = 0
		UInt_64 g_hold_utf = 0
		UInt_64 g_hold_down = 0
		UInt_64 g_hold_last = 0
		UInt_64 g_hold_ts = 0
		UInt_64 g_key_replay = 0
		/* 0 clean, 1 chrome strip, 2 full frame */
		UInt_64 g_dirty = 2
		UInt_64 g_pending_w = 0
		UInt_64 g_pending_h = 0
		UInt_64 g_maximized = 0
		UInt_64 g_map_bytes = 0
		/* Pointer cursor theme (libwayland-cursor). */
		UInt_64 g_cursor_theme = 0
		UInt_64 g_cursor_surface = 0
		/* 0 unset, 1 left_ptr, 2 text/ibeam */
		UInt_64 g_cursor_kind = 0
		/* Retired shm buffers — keep alive until wl_buffer.release (resize). */
		Const UInt_64 PEND_MAX = 4
		UInt_64 g_pend_buf0 = 0
		UInt_64 g_pend_buf1 = 0
		UInt_64 g_pend_buf2 = 0
		UInt_64 g_pend_buf3 = 0
		UInt_64 g_pend_pix0 = 0
		UInt_64 g_pend_pix1 = 0
		UInt_64 g_pend_pix2 = 0
		UInt_64 g_pend_pix3 = 0
		UInt_64 g_pend_sz0 = 0
		UInt_64 g_pend_sz1 = 0
		UInt_64 g_pend_sz2 = 0
		UInt_64 g_pend_sz3 = 0
		UInt_64 g_pend_fd0 = 18446744073709551615
		UInt_64 g_pend_fd1 = 18446744073709551615
		UInt_64 g_pend_fd2 = 18446744073709551615
		UInt_64 g_pend_fd3 = 18446744073709551615
		UInt_64 g_buf_rel_listener = 0

		Void MarkDirty()
		{
			g_dirty = 2
			Return
		}

		Void MarkDirtyChrome()
		{
			If (g_dirty < 1)
				g_dirty = 1
			Return
		}

		UInt_64 TakeDirty()
		{
			UInt_64 d = g_dirty
			g_dirty = 0
			Return d
		}

		Void TryBindCompositor(UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			Char_8 nComp[] = "wl_compositor"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nComp)
			If (cmp != 0)
				Return
			UInt_64 ic = ehs::Wayland::IfaceCompositor()
			g_compositor = ehs::Wayland::RegistryBind(registry, name, ic, 4)
			Return
		}

		Void TryBindShm(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nShm[] = "wl_shm"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nShm)
			If (cmp != 0)
				Return
			UInt_64 ic = ehs::Wayland::IfaceShm()
			g_shm = ehs::Wayland::RegistryBind(registry, name, ic, 1)
			Return
		}

		Void TryBindXdg(UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			Char_8 nXdg[] = "xdg_wm_base"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nXdg)
			If (cmp != 0)
				Return
			UInt_64 ic = ehs::XdgShell::IfaceWmBase()
			g_wm = ehs::Wayland::RegistryBind(registry, name, ic, 1)
			Return
		}

		Void TryBindSeat(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nSeat[] = "wl_seat"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nSeat)
			If (cmp != 0)
				Return
			If (g_seat != 0)
				Return
			UInt_64 ic = ehs::Wayland::IfaceSeat()
			/* v1: capabilities only; pointer listener has 5 slots. */
			g_seat = ehs::Wayland::RegistryBind(registry, name, ic, 1)
			Return
		}

		Void TryBindOutput(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nOut[] = "wl_output"
			UInt_64 cmp = ehs::Libc::StrCmp(iface, nOut)
			If (cmp != 0)
				Return
			If (g_output != 0)
				Return
			UInt_64 ic = ehs::Wayland::IfaceOutput()
			If (ic == 0)
				Return
			g_output = ehs::Wayland::RegistryBind(registry, name, ic, 1)
			Return
		}

		Void OnRegistryGlobal(UInt_64 data, UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			TryBindCompositor(registry, name, iface, version)
			TryBindShm(registry, name, iface)
			TryBindXdg(registry, name, iface, version)
			TryBindSeat(registry, name, iface)
			TryBindOutput(registry, name, iface)
			Return
		}

		Void OnRegistryRemove(UInt_64 data, UInt_64 registry, UInt_64 name)
		{
			Return
		}

		Void OnWmPing(UInt_64 data, UInt_64 wm, UInt_64 serial)
		{
			ehs::XdgShell::Pong(wm, serial)
			Return
		}

		UInt_64 PendBufAt(UInt_64 i)
		{
			If (i == 0)
				Return g_pend_buf0
			If (i == 1)
				Return g_pend_buf1
			If (i == 2)
				Return g_pend_buf2
			Return g_pend_buf3
		}

		UInt_64 PendPixAt(UInt_64 i)
		{
			If (i == 0)
				Return g_pend_pix0
			If (i == 1)
				Return g_pend_pix1
			If (i == 2)
				Return g_pend_pix2
			Return g_pend_pix3
		}

		UInt_64 PendSzAt(UInt_64 i)
		{
			If (i == 0)
				Return g_pend_sz0
			If (i == 1)
				Return g_pend_sz1
			If (i == 2)
				Return g_pend_sz2
			Return g_pend_sz3
		}

		UInt_64 PendFdAt(UInt_64 i)
		{
			If (i == 0)
				Return g_pend_fd0
			If (i == 1)
				Return g_pend_fd1
			If (i == 2)
				Return g_pend_fd2
			Return g_pend_fd3
		}

		Void PendSet(UInt_64 i, UInt_64 buf, UInt_64 pix, UInt_64 sz, UInt_64 fd)
		{
			If (i == 0)
			{
				g_pend_buf0 = buf
				g_pend_pix0 = pix
				g_pend_sz0 = sz
				g_pend_fd0 = fd
			}
			Elif (i == 1)
			{
				g_pend_buf1 = buf
				g_pend_pix1 = pix
				g_pend_sz1 = sz
				g_pend_fd1 = fd
			}
			Elif (i == 2)
			{
				g_pend_buf2 = buf
				g_pend_pix2 = pix
				g_pend_sz2 = sz
				g_pend_fd2 = fd
			}
			Else
			{
				g_pend_buf3 = buf
				g_pend_pix3 = pix
				g_pend_sz3 = sz
				g_pend_fd3 = fd
			}
			Return
		}

		Void FreePendingSlot(UInt_64 i)
		{
			UInt_64 neg1 = 18446744073709551615
			UInt_64 buf = PendBufAt(i)
			UInt_64 pix = PendPixAt(i)
			UInt_64 sz = PendSzAt(i)
			UInt_64 fd = PendFdAt(i)
			If (buf != 0)
				ehs::Wayland::Destroy(buf)
			If (pix != 0)
			{
				If (sz != 0)
					munmap(pix, sz)
			}
			If (fd != neg1)
				close(fd)
			PendSet(i, 0, 0, 0, neg1)
			Return
		}

		Void FreeAllPending()
		{
			UInt_64 i = 0
			While (i < PEND_MAX)
			{
				FreePendingSlot(i)
				++i
			}
			Return
		}

		UInt_64 AcquirePendingSlot()
		{
			UInt_64 neg1 = 18446744073709551615
			UInt_64 i = 0
			While (i < PEND_MAX)
			{
				If (PendBufAt(i) == 0)
				{
					If (PendFdAt(i) == neg1)
						Return i
				}
				++i
			}
			/* Compositor held buffers too long — force-free oldest. */
			FreePendingSlot(0)
			Return 0
		}

		/* wl_buffer.release — safe to destroy retired shm now. */
		Void OnBufferRelease(UInt_64 data, UInt_64 buffer)
		{
			FreePendingSlot(data)
			Return
		}

		Void EnsureBufReleaseListener()
		{
			If (g_buf_rel_listener != 0)
				Return
			UInt_64 fn = 0
			fn = FnAddr(OnBufferRelease)
			g_buf_rel_listener = MakeListener1(fn)
			Return
		}

		/* Keep the attached buffer alive until the compositor releases it. */
		Void RetireCurrentBuffer()
		{
			UInt_64 neg1 = 18446744073709551615
			If (g_buffer == 0)
			{
				If (g_pixels != 0)
				{
					If (g_map_bytes != 0)
						munmap(g_pixels, g_map_bytes)
					g_pixels = 0
					g_map_bytes = 0
				}
				If (g_pool_fd != neg1)
				{
					close(g_pool_fd)
					g_pool_fd = neg1
				}
				If (g_pool != 0)
				{
					ehs::Wayland::Destroy(g_pool)
					g_pool = 0
				}
				Return
			}
			EnsureBufReleaseListener()
			UInt_64 slot = AcquirePendingSlot()
			PendSet(slot, g_buffer, g_pixels, g_map_bytes, g_pool_fd)
			ehs::Wayland::AddListener(g_buffer, g_buf_rel_listener, slot)
			g_buffer = 0
			g_pixels = 0
			g_map_bytes = 0
			g_pool_fd = neg1
			If (g_pool != 0)
			{
				ehs::Wayland::Destroy(g_pool)
				g_pool = 0
			}
			Return
		}

		Void DestroyShm()
		{
			UInt_64 neg1 = 18446744073709551615
			If (g_buffer != 0)
			{
				ehs::Wayland::Destroy(g_buffer)
				g_buffer = 0
			}
			If (g_pool != 0)
			{
				ehs::Wayland::Destroy(g_pool)
				g_pool = 0
			}
			If (g_pixels != 0)
			{
				If (g_map_bytes != 0)
					munmap(g_pixels, g_map_bytes)
				g_pixels = 0
				g_map_bytes = 0
			}
			If (g_pool_fd != neg1)
			{
				close(g_pool_fd)
				g_pool_fd = neg1
			}
			FreeAllPending()
			Return
		}

		/* Defined before ApplyPendingSize — forward calls currently bind to the ELF entry. */
		UInt_64 CreateShmBuffer(UInt_64 w, UInt_64 h)
		{
			UInt_64 stride = w * 4
			UInt_64 size = stride * h
			Char_8 name[] = "arctyx-studio"
			/* MFD_CLOEXEC = 1 — unique anonymous file so retired maps stay valid. */
			UInt_64 fd = memfd_create(name, 1)
			If (fd > 9223372036854775807)
				Return 1
			UInt_64 tr = ftruncate(fd, size)
			If (tr != 0)
			{
				close(fd)
				Return 1
			}
			/* PROT_READ|PROT_WRITE = 3, MAP_SHARED = 1 */
			UInt_64 map = mmap(0, size, 3, 1, fd, 0)
			UInt_64 mapFail = 18446744073709551615
			If (map == mapFail)
			{
				close(fd)
				Return 1
			}
			UInt_64 pool = ehs::Wayland::ShmCreatePool(g_shm, fd, size)
			If (pool == 0)
			{
				munmap(map, size)
				close(fd)
				Return 1
			}
			/* WL_SHM_FORMAT_XRGB8888 = 1 */
			UInt_64 buf = ehs::Wayland::PoolCreateBuffer(pool, 0, w, h, stride, 1)
			/* Pool can go after the buffer exists. */
			ehs::Wayland::Destroy(pool)
			If (buf == 0)
			{
				munmap(map, size)
				close(fd)
				Return 1
			}
			/* Clear to editor chrome bg so resize gaps are not garbage. */
			UInt_64 color = 9051420240128056
			UInt_64 words = size / 8
			UInt_64 *p64 = (UInt_64 *)map
			For (UInt_64 i = 0; i < words; ++i)
			{
				p64[i] = color
			}
			g_pool_fd = fd
			g_pixels = map
			g_map_bytes = size
			g_pool = 0
			g_buffer = buf
			Return 0
		}

		Void ApplyPendingSize()
		{
			UInt_64 nw = g_pending_w
			UInt_64 nh = g_pending_h
			If (nw < 400)
				nw = g_width
			If (nh < 300)
				nh = g_height
			If (nw == g_width)
			{
				If (nh == g_height)
					Return
			}
			/* Do not destroy the attached buffer — retire until wl_buffer.release. */
			RetireCurrentBuffer()
			g_width = nw
			g_height = nh
			CreateShmBuffer(nw, nh)
			g_dirty = 2
			If (g_running != 0)
				SaveGeometry()
			Return
		}

		Void OnXdgConfigure(UInt_64 data, UInt_64 xdg, UInt_64 serial)
		{
			/* Size changes dirty inside ApplyPendingSize; other configures must not. */
			ApplyPendingSize()
			ehs::XdgShell::AckConfigure(xdg, serial)
			g_configured = 1
			Return
		}

		Void OnTopConfigure(UInt_64 data, UInt_64 top, UInt_64 width, UInt_64 height, UInt_64 states)
		{
			UInt_64 wasMax = g_maximized
			/* Parse xdg_toplevel states (wl_array of uint32).
			   XDG_TOPLEVEL_STATE_MAXIMIZED = 1. */
			g_maximized = 0
			If (states != 0)
			{
				UInt_64 *wa = (UInt_64 *)states
				UInt_64 nbytes = wa[0]
				UInt_64 datap = wa[2]
				If (datap != 0)
				{
					UInt_64 off = 0
					While (off + 4 <= nbytes)
					{
						UInt_8 *b = (UInt_8 *)(datap + off)
						UInt_64 st = b[0]
						st = st | (b[1] * 256)
						st = st | (b[2] * 65536)
						st = st | (b[3] * 16777216)
						If (st == 1)
							g_maximized = 1
						off = off + 4
					}
				}
			}
			If (width != 0)
				g_pending_w = width
			If (height != 0)
				g_pending_h = height
			/* Track normal size while not maximized (for next unmaximize / save). */
			If (g_maximized == 0)
			{
				If (width >= 640)
					g_restore_w = width
				If (height >= 400)
					g_restore_h = height
			}
			Elif (wasMax == 0)
			{
				/* Rising edge into maximized — keep prior restore size. */
				If (g_width >= 640)
					g_restore_w = g_width
				If (g_height >= 400)
					g_restore_h = g_height
			}
			Return
		}

		Void OnTopClose(UInt_64 data, UInt_64 top)
		{
			g_running = 0
			Return
		}

		UInt_64 FixedToInt(UInt_64 fixed)
		{
			/* wl_fixed is 24.8; surface coords are non-negative in practice. */
			UInt_64 v = fixed & 4294967295
			Return v / 256
		}

		Void OnPointerEnter(UInt_64 data, UInt_64 pointer, UInt_64 serial, UInt_64 surface, UInt_64 sx, UInt_64 sy)
		{
			g_ptr_inside = 1
			g_ptr_serial = serial
			g_ptr_x = FixedToInt(sx)
			g_ptr_y = FixedToInt(sy)
			/* Force re-apply after enter (compositor drops the cursor). */
			g_cursor_kind = 0
			/* Immediate arrow so we are not blank until the next Ui tick. */
			SetCursorKind(1)
			Return
		}

		Void OnPointerLeave(UInt_64 data, UInt_64 pointer, UInt_64 serial, UInt_64 surface)
		{
			g_ptr_inside = 0
			g_ptr_buttons = 0
			g_cursor_kind = 0
			Return
		}

		Void OnPointerMotion(UInt_64 data, UInt_64 pointer, UInt_64 time, UInt_64 sx, UInt_64 sy)
		{
			g_ptr_x = FixedToInt(sx)
			g_ptr_y = FixedToInt(sy)
			Return
		}

		Void OnPointerButton(UInt_64 data, UInt_64 pointer, UInt_64 serial, UInt_64 time, UInt_64 button, UInt_64 state)
		{
			g_ptr_serial = serial
			/* BTN_RIGHT = 0x111 */
			If (button == 273)
			{
				If (state == 1)
				{
					g_ptr_rclick = 1
					g_dirty = 2
				}
				Return
			}
			/* BTN_LEFT = 0x110 */
			If (button != 272)
				Return
			If (state == 1)
			{
				g_ptr_buttons = 1
				UInt_64 dbl = 0
				If (g_last_click_ms != 0)
				{
					UInt_64 dt = time - g_last_click_ms
					dt = dt & 4294967295
					If (dt < 500)
					{
						UInt_64 near = 1
						If (g_ptr_x > g_last_click_x + 16)
							near = 0
						If (g_last_click_x > g_ptr_x + 16)
							near = 0
						If (g_ptr_y > g_last_click_y + 16)
							near = 0
						If (g_last_click_y > g_ptr_y + 16)
							near = 0
						If (near != 0)
							dbl = 1
					}
				}
				/* Always deliver a click — treating the 2nd press as
				   dbl-only ate rapid UI clicks (Build, Cont, tabs, …). */
				g_ptr_click = 1
				If (dbl != 0)
					g_ptr_dblclick = 1
				g_last_click_ms = time & 4294967295
				g_last_click_x = g_ptr_x
				g_last_click_y = g_ptr_y
				/* Press feedback: full frame so open dropdowns repaint every row. */
				g_dirty = 2
			}
			Else
			{
				g_ptr_buttons = 0
				If (g_dirty < 1)
					g_dirty = 1
			}
			Return
		}

		Void OnPointerAxis(UInt_64 data, UInt_64 pointer, UInt_64 time, UInt_64 axis, UInt_64 value)
		{
			/* WL_POINTER_AXIS_VERTICAL_SCROLL = 0; HORIZONTAL_SCROLL = 1.
			   value is wl_fixed (24.8). */
			If (axis != 0)
			{
				If (axis != 1)
					Return
			}
			UInt_64 raw = value & 4294967295
			If (raw == 0)
				Return
			If (axis == 0)
			{
				/* Positive fixed → scroll down (later lines); high bit → up. */
				If (raw >= 2147483648)
					g_wheel_up = g_wheel_up + 3
				Else
					g_wheel_down = g_wheel_down + 3
			}
			Else
			{
				/* Positive fixed → scroll right; high bit → left. */
				If (raw >= 2147483648)
					g_wheel_left = g_wheel_left + 3
				Else
					g_wheel_right = g_wheel_right + 3
			}
			g_dirty = 2
			Return
		}

		Void OnKeyboardKeymap(UInt_64 data, UInt_64 keyboard, UInt_64 format, UInt_64 fd, UInt_64 size)
		{
			ehs::Xkb::LoadKeymapFd(format, fd, size)
			Return
		}

		Void OnKeyboardEnter(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 surface, UInt_64 keys)
		{
			g_kb_focused = 1
			g_ptr_serial = serial
			Return
		}

		Void OnKeyboardLeave(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 surface)
		{
			g_kb_focused = 0
			ClearKeyHold()
			Return
		}

		UInt_64 NowMs()
		{
			If (g_hold_ts == 0)
				g_hold_ts = ehs::Libc::Malloc(16)
			If (g_hold_ts == 0)
				Return 0
			clock_gettime(1, g_hold_ts)
			UInt_64 *t = (UInt_64 *)g_hold_ts
			UInt_64 ms = t[0] * 1000
			ms = ms + t[1] / 1000000
			Return ms
		}

		Void ClearKeyHold()
		{
			g_hold_on = 0
			g_hold_key = 0
			g_hold_sym = 0
			g_hold_utf = 0
			g_hold_down = 0
			g_hold_last = 0
			Return
		}

		Void OnKeyboardKey(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 time, UInt_64 key, UInt_64 state)
		{
			g_ptr_serial = serial
			/* WL_KEYBOARD_KEY_STATE_PRESSED = 1 */
			UInt_64 pressed = 0
			If (state == 1)
				pressed = 1
			UInt_64 utf = 0
			UInt_64 sym = 0
			If (g_key_replay != 0)
			{
				utf = g_hold_utf
				sym = g_hold_sym
				pressed = 1
			}
			Else
			{
				utf = ehs::Xkb::FeedKey(key, pressed)
				If (pressed == 0)
				{
					If (key == g_hold_key)
						ClearKeyHold()
					Return
				}
				sym = ehs::Xkb::LastSym()
				UInt_64 now = NowMs()
				g_hold_on = 1
				g_hold_key = key
				g_hold_sym = sym
				g_hold_utf = utf
				g_hold_down = now
				g_hold_last = now
			}
			g_kb_key = key
			g_kb_pending = 1
			g_dirty = 2
			/* Ctrl shortcuts (s/f/g/a/c/x/v). */
			If (ehs::Xkb::CtrlDown() != 0)
			{
				If (sym == 115 || sym == 83)
				{
					ehs::Buffer::Save()
					Return
				}
				If (sym == 102 || sym == 70)
				{
					ehs::WatchBar::Blur()
					ehs::FindBar::Focus()
					Return
				}
				/* Ctrl+G — Find Next (same as F3). */
				If (sym == 103 || sym == 71)
				{
					ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
					Return
				}
				/* Ctrl+A / C / X / V — focused field, console/build selection, else editor. */
				If (sym == 97 || sym == 65)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::SelectAll()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::SelectAll()
					Elif (ehs::Ui::ConFocused() != 0)
						ehs::Ui::ConSelectAll()
					Else
					{
						Char_8 *p = ehs::Buffer::Path()
						If (p[0] != 0)
							ehs::Buffer::SelectAll()
					}
					Return
				}
				If (sym == 99 || sym == 67)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Copy()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Copy()
					Elif (ehs::Ui::ConHasSel() != 0)
						ehs::Ui::ConCopy()
					Else
						ehs::Buffer::Copy()
					Return
				}
				If (sym == 120 || sym == 88)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Cut()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Cut()
					Elif (ehs::Ui::ConFocused() != 0)
						Return
					Else
						ehs::Buffer::Cut()
					Return
				}
				If (sym == 118 || sym == 86)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Paste()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Paste()
					Elif (ehs::Ui::ConFocused() != 0)
						Return
					Else
						ehs::Buffer::Paste()
					Return
				}
				/* Ctrl+Z undo; Ctrl+Y or Ctrl+Shift+Z redo. */
				If (sym == 122 || sym == 90)
				{
					If (ehs::Xkb::ShiftDown() != 0)
					{
						If (ehs::FindBar::Focused() != 0)
							ehs::FindBar::Redo()
						Elif (ehs::WatchBar::Focused() != 0)
							ehs::WatchBar::Redo()
						Else
							ehs::Buffer::Redo()
					}
					Else
					{
						If (ehs::FindBar::Focused() != 0)
							ehs::FindBar::Undo()
						Elif (ehs::WatchBar::Focused() != 0)
							ehs::WatchBar::Undo()
						Else
							ehs::Buffer::Undo()
					}
					Return
				}
				If (sym == 121 || sym == 89)
				{
					If (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Redo()
					Elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Redo()
					Else
						ehs::Buffer::Redo()
					Return
				}
				Return
			}
			/* F3 — Find Next. */
			If (sym == 65472)
			{
				ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
				Return
			}
			If (ehs::Git::MsgFocused() != 0)
			{
				If (sym == 65307)
				{
					ehs::Git::BlurMsg()
					Return
				}
				If (sym == 65288)
				{
					ehs::Git::Backspace()
					Return
				}
				If (sym == 65361)
				{
					ehs::Git::MoveLeft()
					Return
				}
				If (sym == 65363)
				{
					ehs::Git::MoveRight()
					Return
				}
				If (sym == 65293 || sym == 65290)
				{
					ehs::Git::RequestCommit()
					Return
				}
				If (utf >= 32)
				{
					If (utf < 127)
						ehs::Git::InsertChar(utf)
				}
				Return
			}
			If (ehs::WatchSizeBar::Focused() != 0)
			{
				If (sym == 65307)
				{
					ehs::WatchSizeBar::Blur()
					Return
				}
				If (sym == 65288)
				{
					ehs::WatchSizeBar::Backspace()
					Return
				}
				If (sym == 65361)
				{
					ehs::WatchSizeBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65363)
				{
					ehs::WatchSizeBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65293 || sym == 65290)
				{
					ehs::WatchSizeBar::RequestCommit()
					Return
				}
				If (utf >= 32)
				{
					If (utf < 127)
						ehs::WatchSizeBar::InsertChar(utf)
				}
				Return
			}
			If (ehs::WatchBar::Focused() != 0)
			{
				If (sym == 65307)
				{
					ehs::WatchBar::Blur()
					Return
				}
				If (sym == 65288)
				{
					ehs::WatchBar::Backspace()
					Return
				}
				If (sym == 65361)
				{
					ehs::WatchBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65363)
				{
					ehs::WatchBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65293 || sym == 65290)
				{
					ehs::WatchBar::RequestCommit()
					Return
				}
				If (utf >= 32)
				{
					If (utf < 127)
						ehs::WatchBar::InsertChar(utf)
				}
				Return
			}
			If (ehs::FindBar::Focused() != 0)
			{
				If (sym == 65307)
				{
					ehs::FindBar::Close()
					Return
				}
				If (sym == 65288)
				{
					ehs::FindBar::Backspace()
					Return
				}
				If (sym == 65361)
				{
					ehs::FindBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65363)
				{
					ehs::FindBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				If (sym == 65293 || sym == 65290)
				{
					If (ehs::FindBar::ReplaceFocused() != 0)
						ehs::Buffer::ReplaceNext(ehs::FindBar::Text(), ehs::FindBar::ReplaceText(), ehs::FindBar::CaseSensitive())
					Else
						ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
					Return
				}
				If (utf >= 32)
				{
					If (utf < 127)
						ehs::FindBar::InsertChar(utf)
				}
				Return
			}
			/* No open document (all tabs closed) — ignore editor keys. */
			Char_8 *edPath = ehs::Buffer::Path()
			If (edPath[0] == 0)
				Return
			If (sym == 65288)
			{
				ehs::Buffer::Backspace()
				Return
			}
			If (sym == 65535)
			{
				ehs::Buffer::DeleteForward()
				Return
			}
			If (sym == 65293 || sym == 65290)
			{
				ehs::Buffer::InsertNewline()
				Return
			}
			/* XKB_KEY_Tab / ISO_Left_Tab. Multi-line selection indents or unindents every selected line. */
			If (sym == 65289 || sym == 65056)
			{
				If (sym == 65056 || ehs::Xkb::ShiftDown() != 0)
					ehs::Buffer::UnindentLines()
				Elif (ehs::Buffer::SelSpansLines() != 0)
					ehs::Buffer::IndentLines()
				Else
					ehs::Buffer::InsertChar(9)
				Return
			}
			UInt_64 shift = ehs::Xkb::ShiftDown()
			If (sym == 65361)
			{
				ehs::Buffer::MoveLeft(shift)
				Return
			}
			If (sym == 65363)
			{
				ehs::Buffer::MoveRight(shift)
				Return
			}
			If (sym == 65362)
			{
				ehs::Buffer::MoveUp(shift)
				Return
			}
			If (sym == 65364)
			{
				ehs::Buffer::MoveDown(shift)
				Return
			}
			/* Page_Up / Page_Down — move caret by a view page. */
			If (sym == 65365)
			{
				UInt_64 n = 0
				UInt_64 page = ehs::Buffer::ViewLines()
				While (n < page)
				{
					ehs::Buffer::MoveUp(shift)
					++n
				}
				Return
			}
			If (sym == 65366)
			{
				UInt_64 n = 0
				UInt_64 page = ehs::Buffer::ViewLines()
				While (n < page)
				{
					ehs::Buffer::MoveDown(shift)
					++n
				}
				Return
			}
			If (sym == 65360)
			{
				ehs::Buffer::MoveHome(shift)
				Return
			}
			If (sym == 65367)
			{
				ehs::Buffer::MoveEnd(shift)
				Return
			}
			If (utf >= 32)
			{
				If (utf < 127)
					ehs::Buffer::InsertChar(utf)
			}
			Return
		}

		Void OnKeyboardModifiers(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 depressed, UInt_64 latched, UInt_64 locked, UInt_64 group)
		{
			Return
		}

		UInt_64 MakeListener1(UInt_64 fn0)
		{
			UInt_64 p = ehs::Libc::Malloc(8)
			If (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			Return p
		}

		UInt_64 MakeListener2(UInt_64 fn0, UInt_64 fn1)
		{
			UInt_64 p = ehs::Libc::Malloc(16)
			If (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			a[1] = fn1
			Return p
		}

		UInt_64 MakeListener3(UInt_64 fn0, UInt_64 fn1, UInt_64 fn2)
		{
			UInt_64 p = ehs::Libc::Malloc(24)
			If (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			a[1] = fn1
			a[2] = fn2
			Return p
		}

		UInt_64 MakeListener5(UInt_64 fn0, UInt_64 fn1, UInt_64 fn2, UInt_64 fn3, UInt_64 fn4)
		{
			UInt_64 p = ehs::Libc::Malloc(40)
			If (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			a[1] = fn1
			a[2] = fn2
			a[3] = fn3
			a[4] = fn4
			Return p
		}

		Void SetupCursors()
		{
			If (g_cursor_theme != 0)
				Return
			If (g_shm == 0)
				Return
			If (g_compositor == 0)
				Return
			/* Default theme, 24px — name NULL selects XCURSOR_THEME / left_ptr set. */
			g_cursor_theme = wl_cursor_theme_load(0, 24, g_shm)
			If (g_cursor_theme == 0)
				Return
			g_cursor_surface = ehs::Wayland::CompositorCreateSurface(g_compositor)
			g_cursor_kind = 0
			Return
		}

		UInt_64 CursorFromTheme(Char_8 *name)
		{
			If (g_cursor_theme == 0)
				Return 0
			If (name == 0)
				Return 0
			Return wl_cursor_theme_get_cursor(g_cursor_theme, name)
		}

		/* Try primary CSS name, then X11-style alias (theme-dependent). */
		UInt_64 LoadCursorNamed(Char_8 *primary, Char_8 *Alias)
		{
			UInt_64 cursor = CursorFromTheme(primary)
			If (cursor != 0)
				Return cursor
			If (Alias != 0)
				Return CursorFromTheme(Alias)
			Return 0
		}

		/*
		 * kind: 1 left_ptr, 2 text/ibeam,
		 *       11..20 = 10 + xdg_toplevel resize edge
		 *         (1 top, 2 bottom, 4 left, 5 tl, 6 bl, 8 right, 9 tr, 10 br).
		 */
		Void SetCursorKind(UInt_64 kind)
		{
			If (g_ptr_inside == 0)
				Return
			If (g_pointer == 0)
				Return
			If (g_cursor_theme == 0)
				Return
			If (g_cursor_surface == 0)
				Return
			If (kind == 0)
				kind = 1
			If (kind == g_cursor_kind)
				Return

			Char_8 left[] = "left_ptr"
			Char_8 text[] = "xterm"
			Char_8 text2[] = "text"
			Char_8 text3[] = "ibeam"
			Char_8 top[] = "top_side"
			Char_8 topA[] = "n-resize"
			Char_8 bottom[] = "bottom_side"
			Char_8 bottomA[] = "s-resize"
			Char_8 sideL[] = "left_side"
			Char_8 sideLA[] = "w-resize"
			Char_8 sideR[] = "right_side"
			Char_8 sideRA[] = "e-resize"
			Char_8 tl[] = "top_left_corner"
			Char_8 tlA[] = "nw-resize"
			Char_8 tr[] = "top_right_corner"
			Char_8 trA[] = "ne-resize"
			Char_8 bl[] = "bottom_left_corner"
			Char_8 blA[] = "sw-resize"
			Char_8 br[] = "bottom_right_corner"
			Char_8 brA[] = "se-resize"

			UInt_64 cursor = 0
			If (kind == 2)
			{
				/* Prefer CSS "text", then common aliases. */
				cursor = CursorFromTheme(text2)
				If (cursor == 0)
					cursor = CursorFromTheme(text3)
				If (cursor == 0)
					cursor = CursorFromTheme(text)
			}
			Elif (kind == 11)
				cursor = LoadCursorNamed(top, topA)
			Elif (kind == 12)
				cursor = LoadCursorNamed(bottom, bottomA)
			Elif (kind == 14)
				cursor = LoadCursorNamed(sideL, sideLA)
			Elif (kind == 15)
				cursor = LoadCursorNamed(tl, tlA)
			Elif (kind == 16)
				cursor = LoadCursorNamed(bl, blA)
			Elif (kind == 18)
				cursor = LoadCursorNamed(sideR, sideRA)
			Elif (kind == 19)
				cursor = LoadCursorNamed(tr, trA)
			Elif (kind == 20)
				cursor = LoadCursorNamed(br, brA)
			Else
				cursor = CursorFromTheme(left)

			If (cursor == 0)
			{
				cursor = CursorFromTheme(left)
				kind = 1
			}
			If (cursor == 0)
				Return

			/* struct wl_cursor { uint image_count; pad; images**; name* } */
			UInt_64 *cp = (UInt_64 *)cursor
			UInt_64 count = cp[0]
			count = count & 4294967295
			If (count == 0)
				Return
			UInt_64 images = cp[1]
			If (images == 0)
				Return
			UInt_64 *imgArr = (UInt_64 *)images
			UInt_64 image = imgArr[0]
			If (image == 0)
				Return
			UInt_32 *im = (UInt_32 *)image
			UInt_64 hotX = im[2]
			UInt_64 hotY = im[3]
			UInt_64 width = im[0]
			UInt_64 height = im[1]
			UInt_64 buffer = wl_cursor_image_get_buffer(image)
			If (buffer == 0)
				Return

			/* Attach + commit before set_cursor — otherwise the compositor
			   may show a blank/stale surface (I-beam looks broken). */
			ehs::Wayland::SurfaceAttach(g_cursor_surface, buffer, 0, 0)
			ehs::Wayland::SurfaceDamage(g_cursor_surface, 0, 0, width, height)
			ehs::Wayland::SurfaceCommit(g_cursor_surface)
			ehs::Wayland::PointerSetCursor(g_pointer, g_ptr_serial, g_cursor_surface, hotX, hotY)
			g_cursor_kind = kind
			Return
		}

		Void SetupPointer()
		{
			If (g_seat == 0)
				Return
			If (g_pointer != 0)
				Return
			g_pointer = ehs::Wayland::SeatGetPointer(g_seat)
			If (g_pointer == 0)
				Return
			UInt_64 fnEnter = 0
			UInt_64 fnLeave = 0
			UInt_64 fnMotion = 0
			UInt_64 fnButton = 0
			UInt_64 fnAxis = 0
			fnEnter = FnAddr(OnPointerEnter)
			fnLeave = FnAddr(OnPointerLeave)
			fnMotion = FnAddr(OnPointerMotion)
			fnButton = FnAddr(OnPointerButton)
			fnAxis = FnAddr(OnPointerAxis)
			g_ptr_listener = MakeListener5(fnEnter, fnLeave, fnMotion, fnButton, fnAxis)
			ehs::Wayland::AddListener(g_pointer, g_ptr_listener, 0)
			Return
		}

		Void SetupKeyboard()
		{
			If (g_seat == 0)
				Return
			If (g_keyboard != 0)
				Return
			g_keyboard = ehs::Wayland::SeatGetKeyboard(g_seat)
			If (g_keyboard == 0)
				Return
			UInt_64 fnMap = 0
			UInt_64 fnEnter = 0
			UInt_64 fnLeave = 0
			UInt_64 fnKey = 0
			UInt_64 fnMods = 0
			fnMap = FnAddr(OnKeyboardKeymap)
			fnEnter = FnAddr(OnKeyboardEnter)
			fnLeave = FnAddr(OnKeyboardLeave)
			fnKey = FnAddr(OnKeyboardKey)
			fnMods = FnAddr(OnKeyboardModifiers)
			/* seat v1 keyboard: keymap/enter/leave/key/modifiers (no repeat_info). */
			g_kb_listener = MakeListener5(fnMap, fnEnter, fnLeave, fnKey, fnMods)
			ehs::Wayland::AddListener(g_keyboard, g_kb_listener, 0)
			Return
		}

		/* WL_SEAT_CAPABILITY_POINTER=1, KEYBOARD=2 */
		Void OnSeatCapabilities(UInt_64 data, UInt_64 seat, UInt_64 caps)
		{
			If ((caps & 1) != 0)
				SetupPointer()
			If ((caps & 2) != 0)
				SetupKeyboard()
			Return
		}

		Void SetupSeat()
		{
			If (g_seat == 0)
				Return
			UInt_64 fnCaps = 0
			fnCaps = FnAddr(OnSeatCapabilities)
			g_seat_listener = MakeListener1(fnCaps)
			ehs::Wayland::AddListener(g_seat, g_seat_listener, 0)
			Return
		}

		/* Swap to a fresh shm buffer before painting. Keeps the previous
		   frame on-screen (still attached) until Present commits the new one —
		   avoids Clear/redraw flicker while scrolling. */
		Void BeginFrame()
		{
			If (g_shm == 0)
				Return
			If (g_width == 0)
				Return
			If (g_height == 0)
				Return
			RetireCurrentBuffer()
			CreateShmBuffer(g_width, g_height)
			Return
		}

		Void Present()
		{
			If (g_surface == 0)
				Return
			If (g_buffer == 0)
				Return
			ehs::Wayland::SurfaceAttach(g_surface, g_buffer, 0, 0)
			ehs::Wayland::SurfaceDamage(g_surface, 0, 0, g_width, g_height)
			ehs::Wayland::SurfaceCommit(g_surface)
			ehs::Wayland::Flush(g_display)
			Return
		}

		Void PresentRegion(UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			If (g_surface == 0)
				Return
			If (g_buffer == 0)
				Return
			If (w == 0)
				Return
			If (h == 0)
				Return
			ehs::Wayland::SurfaceAttach(g_surface, g_buffer, 0, 0)
			ehs::Wayland::SurfaceDamage(g_surface, x, y, w, h)
			ehs::Wayland::SurfaceCommit(g_surface)
			ehs::Wayland::Flush(g_display)
			Return
		}

		Void GeomCopyZ(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			UInt_64 i = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[i] = ch
				If (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void GeomAppendZ(Char_8 *dst, UInt_64 cap, Char_8 *suf)
		{
			UInt_64 n = 0
			While (n < cap)
			{
				UInt_64 ch = dst[n]
				ch = ch & 255
				If (ch == 0)
					Break
				++n
			}
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch2 = suf[i]
				ch2 = ch2 & 255
				dst[n] = ch2
				If (ch2 == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void OnOutputGeometry(UInt_64 data, UInt_64 output, UInt_64 x, UInt_64 y, UInt_64 pw, UInt_64 ph, UInt_64 sub, UInt_64 make, UInt_64 model, UInt_64 transform)
		{
			Return
		}

		Void OnOutputMode(UInt_64 data, UInt_64 output, UInt_64 flags, UInt_64 width, UInt_64 height, UInt_64 refresh)
		{
			UInt_64 cur = flags & 1
			If (cur != 0)
			{
				g_out_w = width
				g_out_h = height
				Return
			}
			If (g_out_w == 0)
			{
				g_out_w = width
				g_out_h = height
			}
			Return
		}

		Void OnOutputDone(UInt_64 data, UInt_64 output)
		{
			Return
		}

		Void ApplyFirstLaunchSize()
		{
			UInt_64 dw = g_out_w
			UInt_64 dh = g_out_h
			If (dw == 0)
				Return
			If (dh == 0)
				Return
			UInt_64 ww = dw * 3 / 4
			UInt_64 hh = dh * 3 / 4
			If (ww < 640)
				ww = 640
			If (hh < 400)
				hh = 400
			If (ww > dw)
				ww = dw
			If (hh > dh)
				hh = dh
			g_width = ww
			g_height = hh
			g_restore_w = ww
			g_restore_h = hh
			Return
		}

		Void SaveGeometry()
		{
			/* When maximized, width/height are the fullscreen size; restore_* is
			   the last normal size. Position is recorded for compositors/session
			   managers that honor it (xdg clients cannot set absolute pos). */
			UInt_64 sw = g_width
			UInt_64 sh = g_height
			If (g_maximized != 0)
			{
				sw = g_restore_w
				sh = g_restore_h
			}
			ehs::Setup::SetWindow(g_maximized, sw, sh, g_restore_w, g_restore_h, g_pos_x, g_pos_y)
			Return
		}

		/* 0 = loaded saved geometry; 1 = no file / first run. */
		UInt_64 LoadGeometry()
		{
			g_geom_loaded = 0
			g_want_max = 0
			If (ehs::Setup::HasWindow() == 0)
			{
				g_want_max = 0
				Return 1
			}
			UInt_64 w = ehs::Setup::WindowWidth()
			UInt_64 h = ehs::Setup::WindowHeight()
			UInt_64 rw = ehs::Setup::WindowRestoreW()
			UInt_64 rh = ehs::Setup::WindowRestoreH()
			If (w < 640)
				w = 640
			If (h < 400)
				h = 400
			If (rw < 640)
				rw = w
			If (rh < 400)
				rh = h
			g_width = w
			g_height = h
			g_restore_w = rw
			g_restore_h = rh
			g_pos_x = ehs::Setup::WindowX()
			g_pos_y = ehs::Setup::WindowY()
			g_want_max = ehs::Setup::WindowMaximized()
			g_geom_loaded = 1
			Return 0
		}

		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			/* Saved geometry wins. First launch sizes to 3/4 of the display. */
			If (LoadGeometry() != 0)
			{
				If (w != 0)
					g_width = w
				If (h != 0)
					g_height = h
				g_restore_w = g_width
				g_restore_h = g_height
				g_want_max = 0
			}
			UInt_64 initRc = ehs::XdgShell::Init()
			If (initRc != 0)
				Return 1
			g_display = ehs::Wayland::Connect(0)
			If (g_display == 0)
			{
				Console::WriteLn("Wayland connect failed")
				Return 1
			}
			g_registry = ehs::Wayland::GetRegistry(g_display)
			If (g_registry == 0)
				Return 1

			UInt_64 fnGlobal = 0
			UInt_64 fnRemove = 0
			fnGlobal = FnAddr(OnRegistryGlobal)
			fnRemove = FnAddr(OnRegistryRemove)
			g_reg_listener = MakeListener2(fnGlobal, fnRemove)
			ehs::Wayland::AddListener(g_registry, g_reg_listener, 0)
			ehs::Wayland::Roundtrip(g_display)
			If (g_output != 0)
			{
				UInt_64 fnGeom = 0
				UInt_64 fnMode = 0
				UInt_64 fnDone = 0
				fnGeom = FnAddr(OnOutputGeometry)
				fnMode = FnAddr(OnOutputMode)
				fnDone = FnAddr(OnOutputDone)
				g_out_listener = MakeListener3(fnGeom, fnMode, fnDone)
				ehs::Wayland::AddListener(g_output, g_out_listener, 0)
				ehs::Wayland::Roundtrip(g_display)
			}
			If (g_geom_loaded == 0)
				ApplyFirstLaunchSize()

			If (g_compositor == 0)
			{
				Console::WriteLn("Missing compositor/shm/xdg_wm_base")
				Return 1
			}
			If (g_shm == 0)
				Return 1
			If (g_wm == 0)
				Return 1

			/* Pointer/keyboard attach from seat.capabilities (not before). */
			SetupSeat()
			ehs::Wayland::Roundtrip(g_display)
			/* Fallback if compositor never sent capabilities yet. */
			SetupPointer()
			SetupKeyboard()
			SetupCursors()
			ehs::Wayland::Roundtrip(g_display)

			UInt_64 fnPing = 0
			fnPing = FnAddr(OnWmPing)
			g_wm_listener = MakeListener2(fnPing, 0)
			ehs::Wayland::AddListener(g_wm, g_wm_listener, 0)

			g_surface = ehs::Wayland::CompositorCreateSurface(g_compositor)
			g_xdg_surface = ehs::XdgShell::GetXdgSurface(g_wm, g_surface)
			UInt_64 fnCfg = 0
			fnCfg = FnAddr(OnXdgConfigure)
			g_xdg_listener = MakeListener2(fnCfg, 0)
			ehs::Wayland::AddListener(g_xdg_surface, g_xdg_listener, 0)

			g_toplevel = ehs::XdgShell::GetToplevel(g_xdg_surface)
			UInt_64 fnTopCfg = 0
			UInt_64 fnTopClose = 0
			fnTopCfg = FnAddr(OnTopConfigure)
			fnTopClose = FnAddr(OnTopClose)
			g_top_listener = MakeListener2(fnTopCfg, fnTopClose)
			ehs::Wayland::AddListener(g_toplevel, g_top_listener, 0)

			If (title != 0)
			{
				ehs::XdgShell::SetTitle(g_toplevel, title)
			}
			Char_8 app[] = "arctyx.studio"
			ehs::XdgShell::SetAppId(g_toplevel, app)
			ehs::XdgShell::SetMinSize(g_toplevel, 640, 400)
			g_pending_w = g_width
			g_pending_h = g_height
			/* Request maximize before the first commit so the initial configure
			   is already maximized (first run + restored maximized sessions). */
			If (g_want_max != 0)
			{
				ehs::XdgShell::SetMaximized(g_toplevel)
				/* Optimistic until configure states are parsed (some compositors
				   deliver the maximized bit on a follow-up configure). */
				g_maximized = 1
			}
			ehs::Wayland::SurfaceCommit(g_surface)
			While (g_configured == 0)
			{
				UInt_64 drc = ehs::Wayland::Dispatch(g_display)
				UInt_64 neg1 = 18446744073709551615
				If (drc == neg1)
					Return 1
			}
			/* Drain a few more events so a delayed maximized configure lands. */
			If (g_want_max != 0)
			{
				UInt_64 spin = 0
				While (spin < 16)
				{
					ehs::Wayland::DispatchPending(g_display)
					If (g_maximized != 0)
					{
						If (g_width > g_restore_w)
							Break
						If (g_height > g_restore_h)
							Break
					}
					++spin
				}
			}

			UInt_64 shmRc = CreateShmBuffer(g_width, g_height)
			If (shmRc != 0)
				Return 1
			Present()
			g_running = 1
			/* Keep maximized flag if we asked for it and got a large surface. */
			If (g_want_max != 0)
				g_maximized = 1
			SaveGeometry()
			Return 0
		}

		UInt_64 Pump()
		{
			If (g_running == 0)
				Return 0
			UInt_64 drc = ehs::Wayland::Dispatch(g_display)
			UInt_64 neg1 = 18446744073709551615
			If (drc == neg1)
			{
				g_running = 0
				Return 0
			}
			Return g_running
		}

		UInt_64 PumpWait(UInt_32 timeoutMs)
		{
			If (g_running == 0)
				Return 0
			If (g_display == 0)
				Return 0

			UInt_64 neg1 = 18446744073709551615
			/* Drain anything already queued so motion coalesces into one UI tick. */
			ehs::Wayland::DispatchPending(g_display)

			UInt_64 tries = 0
			While (tries < 64)
			{
				UInt_64 pr = ehs::Wayland::PrepareRead(g_display)
				If (pr != neg1)
					Break
				UInt_64 pd = ehs::Wayland::DispatchPending(g_display)
				If (pd == neg1)
				{
					g_running = 0
					Return 0
				}
				++tries
			}

			ehs::Wayland::Flush(g_display)

			UInt_64 fd = ehs::Wayland::GetFd(g_display)
			UInt_64 fds = ehs::Libc::Malloc(8)
			If (fds == 0)
			{
				ehs::Wayland::CancelRead(g_display)
				Return Pump()
			}
			/* pollfd: int fd, short events, short revents — little-endian pack. */
			UInt_64 pack = fd & 4294967295
			UInt_64 ev = ehs::Libc::POLLIN
			pack = pack | (ev << 32)
			UInt_64 *fp = (UInt_64 *)fds
			fp[0] = pack

			UInt_64 timeout = timeoutMs
			poll(fds, 1, timeout)

			UInt_64 after = fp[0]
			ehs::Libc::Free(fds)
			UInt_64 revents = after >> 48
			revents = revents & 65535
			If (revents != 0)
			{
				UInt_64 rd = ehs::Wayland::ReadEvents(g_display)
				If (rd == neg1)
				{
					g_running = 0
					Return 0
				}
			}
			Else
				ehs::Wayland::CancelRead(g_display)

			UInt_64 dp = ehs::Wayland::DispatchPending(g_display)
			If (dp == neg1)
			{
				g_running = 0
				Return 0
			}
			If (g_hold_on != 0)
			{
				If (ehs::Xkb::CtrlDown() == 0)
				{
					UInt_64 now = NowMs()
					UInt_64 due = 0
					If (now >= g_hold_down)
					{
						If (now - g_hold_down >= 400)
						{
							If (now >= g_hold_last)
							{
								If (now - g_hold_last >= 33)
									due = 1
							}
						}
					}
					If (due != 0)
					{
						g_hold_last = now
						g_key_replay = 1
						OnKeyboardKey(0, 0, 0, 0, g_hold_key, 1)
						g_key_replay = 0
					}
				}
			}
			Return g_running
		}

		Void RequestMove()
		{
			If (g_toplevel == 0)
				Return
			If (g_seat == 0)
				Return
			ehs::XdgShell::Move(g_toplevel, g_seat, g_ptr_serial)
			Return
		}

		Void RequestResize(UInt_64 edges)
		{
			If (g_toplevel == 0)
				Return
			If (g_seat == 0)
				Return
			If (edges == 0)
				Return
			ehs::XdgShell::Resize(g_toplevel, g_seat, g_ptr_serial, edges)
			Return
		}

		Void Minimize()
		{
			If (g_toplevel == 0)
				Return
			ehs::XdgShell::SetMinimized(g_toplevel)
			Return
		}

		Void ToggleMaximize()
		{
			If (g_toplevel == 0)
				Return
			If (g_maximized != 0)
			{
				ehs::XdgShell::UnsetMaximized(g_toplevel)
				g_maximized = 0
			}
			Else
			{
				If (g_width >= 640)
					g_restore_w = g_width
				If (g_height >= 400)
					g_restore_h = g_height
				ehs::XdgShell::SetMaximized(g_toplevel)
				g_maximized = 1
			}
			g_dirty = 2
			SaveGeometry()
			Return
		}

		UInt_64 Maximized()
		{
			Return g_maximized
		}

		Void RequestClose()
		{
			g_running = 0
			Return
		}

		Void Close()
		{
			g_running = 0
			SaveGeometry()
			DestroyShm()
			If (g_cursor_surface != 0)
			{
				ehs::Wayland::Destroy(g_cursor_surface)
				g_cursor_surface = 0
			}
			If (g_cursor_theme != 0)
			{
				wl_cursor_theme_destroy(g_cursor_theme)
				g_cursor_theme = 0
			}
			g_cursor_kind = 0
			If (g_toplevel != 0)
			{
				ehs::Wayland::Destroy(g_toplevel)
				g_toplevel = 0
			}
			If (g_xdg_surface != 0)
			{
				ehs::Wayland::Destroy(g_xdg_surface)
				g_xdg_surface = 0
			}
			If (g_surface != 0)
			{
				ehs::Wayland::Destroy(g_surface)
				g_surface = 0
			}
			If (g_wm != 0)
			{
				ehs::Wayland::Destroy(g_wm)
				g_wm = 0
			}
			If (g_shm != 0)
			{
				ehs::Wayland::Destroy(g_shm)
				g_shm = 0
			}
			If (g_pointer != 0)
			{
				ehs::Wayland::Destroy(g_pointer)
				g_pointer = 0
			}
			If (g_keyboard != 0)
			{
				ehs::Wayland::Destroy(g_keyboard)
				g_keyboard = 0
			}
			If (g_seat != 0)
			{
				ehs::Wayland::Destroy(g_seat)
				g_seat = 0
			}
			If (g_compositor != 0)
			{
				ehs::Wayland::Destroy(g_compositor)
				g_compositor = 0
			}
			If (g_registry != 0)
			{
				ehs::Wayland::Destroy(g_registry)
				g_registry = 0
			}
			ehs::Wayland::Disconnect(g_display)
			g_display = 0
			Return
		}

		UInt_64 Running()
		{
			Return g_running
		}

		UInt_64 Pixels()
		{
			Return g_pixels
		}

		UInt_64 Width()
		{
			Return g_width
		}

		UInt_64 Height()
		{
			Return g_height
		}

		UInt_64 MouseX()
		{
			Return g_ptr_x
		}

		UInt_64 MouseY()
		{
			Return g_ptr_y
		}

		UInt_64 MouseInside()
		{
			Return g_ptr_inside
		}

		UInt_64 MouseButtons()
		{
			Return g_ptr_buttons
		}

		UInt_64 TakeClick()
		{
			UInt_64 c = g_ptr_click
			g_ptr_click = 0
			Return c
		}

		UInt_64 TakeDoubleClick()
		{
			UInt_64 c = g_ptr_dblclick
			g_ptr_dblclick = 0
			Return c
		}

		UInt_64 TakeRightClick()
		{
			UInt_64 c = g_ptr_rclick
			g_ptr_rclick = 0
			Return c
		}

		UInt_64 TakeWheelDown()
		{
			UInt_64 c = g_wheel_down
			g_wheel_down = 0
			Return c
		}

		UInt_64 TakeWheelUp()
		{
			UInt_64 c = g_wheel_up
			g_wheel_up = 0
			Return c
		}

		UInt_64 TakeWheelRight()
		{
			UInt_64 c = g_wheel_right
			g_wheel_right = 0
			Return c
		}

		UInt_64 TakeWheelLeft()
		{
			UInt_64 c = g_wheel_left
			g_wheel_left = 0
			Return c
		}

		Void InjectClick(UInt_64 x, UInt_64 y)
		{
			g_ptr_x = x
			g_ptr_y = y
			g_ptr_inside = 1
			g_ptr_click = 1
			g_dirty = 2
			Return
		}

		UInt_64 HasSeat()
		{
			If (g_seat == 0)
				Return 0
			Return 1
		}

		UInt_64 HasPointer()
		{
			If (g_pointer == 0)
				Return 0
			Return 1
		}

		UInt_64 HasKeyboard()
		{
			If (g_keyboard == 0)
				Return 0
			Return 1
		}

		UInt_64 TakeKey()
		{
			UInt_64 k = 0
			If (g_kb_pending == 0)
				Return 0
			k = g_kb_key
			g_kb_pending = 0
			Return k
		}

		Void InjectKey(UInt_64 key)
		{
			g_kb_key = key
			g_kb_pending = 1
			g_kb_focused = 1
			Return
		}
	}
}
