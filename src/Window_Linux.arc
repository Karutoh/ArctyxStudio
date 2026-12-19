/* Pure-Arctyx Wayland xdg-shell window (no libarctyx_studio.so). */
#include "../../Arctyx/std/Console.arc"
#include "Libc.arc"
#include "Wayland.arc"
#include "XdgShell.arc"
#include "Xkb.arc"
#include "Buffer.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Decoration.arc"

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
			if (g_dirty < 1)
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
			UInt_64 cmp = Libc.StrCmp(iface, nComp)
			if (cmp != 0)
				Return
			UInt_64 ic = Wayland.IfaceCompositor()
			g_compositor = Wayland.RegistryBind(registry, name, ic, 4)
			Return
		}

		Void TryBindShm(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nShm[] = "wl_shm"
			UInt_64 cmp = Libc.StrCmp(iface, nShm)
			if (cmp != 0)
				Return
			UInt_64 ic = Wayland.IfaceShm()
			g_shm = Wayland.RegistryBind(registry, name, ic, 1)
			Return
		}

		Void TryBindXdg(UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			Char_8 nXdg[] = "xdg_wm_base"
			UInt_64 cmp = Libc.StrCmp(iface, nXdg)
			if (cmp != 0)
				Return
			UInt_64 ic = XdgShell.IfaceWmBase()
			g_wm = Wayland.RegistryBind(registry, name, ic, 1)
			Return
		}

		Void TryBindSeat(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Char_8 nSeat[] = "wl_seat"
			UInt_64 cmp = Libc.StrCmp(iface, nSeat)
			if (cmp != 0)
				Return
			if (g_seat != 0)
				Return
			UInt_64 ic = Wayland.IfaceSeat()
			/* v1: capabilities only; pointer listener has 5 slots. */
			g_seat = Wayland.RegistryBind(registry, name, ic, 1)
			Return
		}

		Void OnRegistryGlobal(UInt_64 data, UInt_64 registry, UInt_64 name, UInt_64 iface, UInt_64 version)
		{
			TryBindCompositor(registry, name, iface, version)
			TryBindShm(registry, name, iface)
			TryBindXdg(registry, name, iface, version)
			TryBindSeat(registry, name, iface)
			Return
		}

		Void OnRegistryRemove(UInt_64 data, UInt_64 registry, UInt_64 name)
		{
			Return
		}

		Void OnWmPing(UInt_64 data, UInt_64 wm, UInt_64 serial)
		{
			XdgShell.Pong(wm, serial)
			Return
		}

		UInt_64 PendBufAt(UInt_64 i)
		{
			if (i == 0)
				Return g_pend_buf0
			if (i == 1)
				Return g_pend_buf1
			if (i == 2)
				Return g_pend_buf2
			Return g_pend_buf3
		}

		UInt_64 PendPixAt(UInt_64 i)
		{
			if (i == 0)
				Return g_pend_pix0
			if (i == 1)
				Return g_pend_pix1
			if (i == 2)
				Return g_pend_pix2
			Return g_pend_pix3
		}

		UInt_64 PendSzAt(UInt_64 i)
		{
			if (i == 0)
				Return g_pend_sz0
			if (i == 1)
				Return g_pend_sz1
			if (i == 2)
				Return g_pend_sz2
			Return g_pend_sz3
		}

		UInt_64 PendFdAt(UInt_64 i)
		{
			if (i == 0)
				Return g_pend_fd0
			if (i == 1)
				Return g_pend_fd1
			if (i == 2)
				Return g_pend_fd2
			Return g_pend_fd3
		}

		Void PendSet(UInt_64 i, UInt_64 buf, UInt_64 pix, UInt_64 sz, UInt_64 fd)
		{
			if (i == 0)
			{
				g_pend_buf0 = buf
				g_pend_pix0 = pix
				g_pend_sz0 = sz
				g_pend_fd0 = fd
			}
			elif (i == 1)
			{
				g_pend_buf1 = buf
				g_pend_pix1 = pix
				g_pend_sz1 = sz
				g_pend_fd1 = fd
			}
			elif (i == 2)
			{
				g_pend_buf2 = buf
				g_pend_pix2 = pix
				g_pend_sz2 = sz
				g_pend_fd2 = fd
			}
			else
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
			if (buf != 0)
				Wayland.Destroy(buf)
			if (pix != 0)
			{
				if (sz != 0)
					munmap(pix, sz)
			}
			if (fd != neg1)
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
				if (PendBufAt(i) == 0)
				{
					if (PendFdAt(i) == neg1)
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
			if (g_buf_rel_listener != 0)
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
			if (g_buffer == 0)
			{
				if (g_pixels != 0)
				{
					if (g_map_bytes != 0)
						munmap(g_pixels, g_map_bytes)
					g_pixels = 0
					g_map_bytes = 0
				}
				if (g_pool_fd != neg1)
				{
					close(g_pool_fd)
					g_pool_fd = neg1
				}
				if (g_pool != 0)
				{
					Wayland.Destroy(g_pool)
					g_pool = 0
				}
				Return
			}
			EnsureBufReleaseListener()
			UInt_64 slot = AcquirePendingSlot()
			PendSet(slot, g_buffer, g_pixels, g_map_bytes, g_pool_fd)
			Wayland.AddListener(g_buffer, g_buf_rel_listener, slot)
			g_buffer = 0
			g_pixels = 0
			g_map_bytes = 0
			g_pool_fd = neg1
			if (g_pool != 0)
			{
				Wayland.Destroy(g_pool)
				g_pool = 0
			}
			Return
		}

		Void DestroyShm()
		{
			UInt_64 neg1 = 18446744073709551615
			if (g_buffer != 0)
			{
				Wayland.Destroy(g_buffer)
				g_buffer = 0
			}
			if (g_pool != 0)
			{
				Wayland.Destroy(g_pool)
				g_pool = 0
			}
			if (g_pixels != 0)
			{
				if (g_map_bytes != 0)
					munmap(g_pixels, g_map_bytes)
				g_pixels = 0
				g_map_bytes = 0
			}
			if (g_pool_fd != neg1)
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
			if (fd > 9223372036854775807)
				Return 1
			UInt_64 tr = ftruncate(fd, size)
			if (tr != 0)
			{
				close(fd)
				Return 1
			}
			/* PROT_READ|PROT_WRITE = 3, MAP_SHARED = 1 */
			UInt_64 map = mmap(0, size, 3, 1, fd, 0)
			UInt_64 mapFail = 18446744073709551615
			if (map == mapFail)
			{
				close(fd)
				Return 1
			}
			UInt_64 pool = Wayland.ShmCreatePool(g_shm, fd, size)
			if (pool == 0)
			{
				munmap(map, size)
				close(fd)
				Return 1
			}
			/* WL_SHM_FORMAT_XRGB8888 = 1 */
			UInt_64 buf = Wayland.PoolCreateBuffer(pool, 0, w, h, stride, 1)
			/* Pool can go after the buffer exists. */
			Wayland.Destroy(pool)
			if (buf == 0)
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
			if (nw < 400)
				nw = g_width
			if (nh < 300)
				nh = g_height
			if (nw == g_width)
			{
				if (nh == g_height)
					Return
			}
			/* Do not destroy the attached buffer — retire until wl_buffer.release. */
			RetireCurrentBuffer()
			g_width = nw
			g_height = nh
			CreateShmBuffer(nw, nh)
			g_dirty = 2
			if (g_running != 0)
				SaveGeometry()
			Return
		}

		Void OnXdgConfigure(UInt_64 data, UInt_64 xdg, UInt_64 serial)
		{
			/* Size changes dirty inside ApplyPendingSize; other configures must not. */
			ApplyPendingSize()
			XdgShell.AckConfigure(xdg, serial)
			g_configured = 1
			Return
		}

		Void OnTopConfigure(UInt_64 data, UInt_64 top, UInt_64 width, UInt_64 height, UInt_64 states)
		{
			UInt_64 wasMax = g_maximized
			/* Parse xdg_toplevel states (wl_array of uint32).
			   XDG_TOPLEVEL_STATE_MAXIMIZED = 1. */
			g_maximized = 0
			if (states != 0)
			{
				UInt_64 *wa = (UInt_64 *)states
				UInt_64 nbytes = wa[0]
				UInt_64 datap = wa[2]
				if (datap != 0)
				{
					UInt_64 off = 0
					While (off + 4 <= nbytes)
					{
						UInt_8 *b = (UInt_8 *)(datap + off)
						UInt_64 st = b[0]
						st = st | (b[1] * 256)
						st = st | (b[2] * 65536)
						st = st | (b[3] * 16777216)
						if (st == 1)
							g_maximized = 1
						off = off + 4
					}
				}
			}
			if (width != 0)
				g_pending_w = width
			if (height != 0)
				g_pending_h = height
			/* Track normal size while not maximized (for next unmaximize / save). */
			if (g_maximized == 0)
			{
				if (width >= 640)
					g_restore_w = width
				if (height >= 400)
					g_restore_h = height
			}
			elif (wasMax == 0)
			{
				/* Rising edge into maximized — keep prior restore size. */
				if (g_width >= 640)
					g_restore_w = g_width
				if (g_height >= 400)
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
			/* BTN_LEFT = 0x110 */
			if (button != 272)
				Return
			if (state == 1)
			{
				g_ptr_buttons = 1
				UInt_64 dbl = 0
				if (g_last_click_ms != 0)
				{
					UInt_64 dt = time - g_last_click_ms
					dt = dt & 4294967295
					if (dt < 400)
					{
						UInt_64 near = 1
						if (g_ptr_x > g_last_click_x + 8)
							near = 0
						if (g_last_click_x > g_ptr_x + 8)
							near = 0
						if (g_ptr_y > g_last_click_y + 8)
							near = 0
						if (g_last_click_y > g_ptr_y + 8)
							near = 0
						if (near != 0)
							dbl = 1
					}
				}
				/* Always deliver a click — treating the 2nd press as
				   dbl-only ate rapid UI clicks (Build, Cont, tabs, …). */
				g_ptr_click = 1
				if (dbl != 0)
					g_ptr_dblclick = 1
				g_last_click_ms = time & 4294967295
				g_last_click_x = g_ptr_x
				g_last_click_y = g_ptr_y
				/* Press feedback: full frame so open dropdowns repaint every row. */
				g_dirty = 2
			}
			else
			{
				g_ptr_buttons = 0
				if (g_dirty < 1)
					g_dirty = 1
			}
			Return
		}

		Void OnPointerAxis(UInt_64 data, UInt_64 pointer, UInt_64 time, UInt_64 axis, UInt_64 value)
		{
			/* WL_POINTER_AXIS_VERTICAL_SCROLL = 0; HORIZONTAL_SCROLL = 1.
			   value is wl_fixed (24.8). */
			if (axis != 0)
			{
				if (axis != 1)
					Return
			}
			UInt_64 raw = value & 4294967295
			if (raw == 0)
				Return
			if (axis == 0)
			{
				/* Positive fixed → scroll down (later lines); high bit → up. */
				if (raw >= 2147483648)
					g_wheel_up = g_wheel_up + 3
				else
					g_wheel_down = g_wheel_down + 3
			}
			else
			{
				/* Positive fixed → scroll right; high bit → left. */
				if (raw >= 2147483648)
					g_wheel_left = g_wheel_left + 3
				else
					g_wheel_right = g_wheel_right + 3
			}
			g_dirty = 2
			Return
		}

		Void OnKeyboardKeymap(UInt_64 data, UInt_64 keyboard, UInt_64 format, UInt_64 fd, UInt_64 size)
		{
			Xkb.LoadKeymapFd(format, fd, size)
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
			Return
		}

		Void OnKeyboardKey(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 time, UInt_64 key, UInt_64 state)
		{
			g_ptr_serial = serial
			/* WL_KEYBOARD_KEY_STATE_PRESSED = 1 */
			UInt_64 pressed = 0
			if (state == 1)
				pressed = 1
			UInt_64 utf = Xkb.FeedKey(key, pressed)
			if (pressed == 0)
				Return
			g_kb_key = key
			g_kb_pending = 1
			g_dirty = 2
			UInt_64 sym = Xkb.LastSym()
			/* Ctrl shortcuts (s/f/g/a/c/x/v). */
			if (Xkb.CtrlDown() != 0)
			{
				if (sym == 115 || sym == 83)
				{
					Buffer.Save()
					Return
				}
				if (sym == 102 || sym == 70)
				{
					WatchBar.Blur()
					FindBar.Focus()
					Return
				}
				/* Ctrl+G — Find Next (same as F3). */
				if (sym == 103 || sym == 71)
				{
					Buffer.FindNext(FindBar.Text(), FindBar.CaseSensitive())
					Return
				}
				/* Ctrl+A / C / X / V — focused field, else editor. */
				if (sym == 97 || sym == 65)
				{
					if (FindBar.Focused() != 0)
						FindBar.SelectAll()
					elif (WatchBar.Focused() != 0)
						WatchBar.SelectAll()
					else
					{
						Char_8 *p = Buffer.Path()
						if (p[0] != 0)
							Buffer.SelectAll()
					}
					Return
				}
				if (sym == 99 || sym == 67)
				{
					if (FindBar.Focused() != 0)
						FindBar.Copy()
					elif (WatchBar.Focused() != 0)
						WatchBar.Copy()
					else
						Buffer.Copy()
					Return
				}
				if (sym == 120 || sym == 88)
				{
					if (FindBar.Focused() != 0)
						FindBar.Cut()
					elif (WatchBar.Focused() != 0)
						WatchBar.Cut()
					else
						Buffer.Cut()
					Return
				}
				if (sym == 118 || sym == 86)
				{
					if (FindBar.Focused() != 0)
						FindBar.Paste()
					elif (WatchBar.Focused() != 0)
						WatchBar.Paste()
					else
						Buffer.Paste()
					Return
				}
				/* Ctrl+Z undo; Ctrl+Y or Ctrl+Shift+Z redo. */
				if (sym == 122 || sym == 90)
				{
					if (Xkb.ShiftDown() != 0)
					{
						if (FindBar.Focused() != 0)
							FindBar.Redo()
						elif (WatchBar.Focused() != 0)
							WatchBar.Redo()
						else
							Buffer.Redo()
					}
					else
					{
						if (FindBar.Focused() != 0)
							FindBar.Undo()
						elif (WatchBar.Focused() != 0)
							WatchBar.Undo()
						else
							Buffer.Undo()
					}
					Return
				}
				if (sym == 121 || sym == 89)
				{
					if (FindBar.Focused() != 0)
						FindBar.Redo()
					elif (WatchBar.Focused() != 0)
						WatchBar.Redo()
					else
						Buffer.Redo()
					Return
				}
				Return
			}
			/* F3 — Find Next. */
			if (sym == 65472)
			{
				Buffer.FindNext(FindBar.Text(), FindBar.CaseSensitive())
				Return
			}
			if (WatchSizeBar.Focused() != 0)
			{
				if (sym == 65307)
				{
					WatchSizeBar.Blur()
					Return
				}
				if (sym == 65288)
				{
					WatchSizeBar.Backspace()
					Return
				}
				if (sym == 65361)
				{
					WatchSizeBar.MoveLeft(Xkb.ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					WatchSizeBar.MoveRight(Xkb.ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					WatchSizeBar.RequestCommit()
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						WatchSizeBar.InsertChar(utf)
				}
				Return
			}
			if (WatchBar.Focused() != 0)
			{
				if (sym == 65307)
				{
					WatchBar.Blur()
					Return
				}
				if (sym == 65288)
				{
					WatchBar.Backspace()
					Return
				}
				if (sym == 65361)
				{
					WatchBar.MoveLeft(Xkb.ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					WatchBar.MoveRight(Xkb.ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					WatchBar.RequestCommit()
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						WatchBar.InsertChar(utf)
				}
				Return
			}
			if (FindBar.Focused() != 0)
			{
				if (sym == 65307)
				{
					FindBar.Close()
					Return
				}
				if (sym == 65288)
				{
					FindBar.Backspace()
					Return
				}
				if (sym == 65361)
				{
					FindBar.MoveLeft(Xkb.ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					FindBar.MoveRight(Xkb.ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					if (FindBar.ReplaceFocused() != 0)
						Buffer.ReplaceNext(FindBar.Text(), FindBar.ReplaceText(), FindBar.CaseSensitive())
					else
						Buffer.FindNext(FindBar.Text(), FindBar.CaseSensitive())
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						FindBar.InsertChar(utf)
				}
				Return
			}
			/* No open document (all tabs closed) — ignore editor keys. */
			Char_8 *edPath = Buffer.Path()
			if (edPath[0] == 0)
				Return
			if (sym == 65288)
			{
				Buffer.Backspace()
				Return
			}
			if (sym == 65535)
			{
				Buffer.DeleteForward()
				Return
			}
			if (sym == 65293 || sym == 65290)
			{
				Buffer.InsertChar(10)
				Return
			}
			/* XKB_KEY_Tab — InsertChar already accepts '\t' (display expands to TAB_STOP). */
			if (sym == 65289)
			{
				Buffer.InsertChar(9)
				Return
			}
			UInt_64 shift = Xkb.ShiftDown()
			if (sym == 65361)
			{
				Buffer.MoveLeft(shift)
				Return
			}
			if (sym == 65363)
			{
				Buffer.MoveRight(shift)
				Return
			}
			if (sym == 65362)
			{
				Buffer.MoveUp(shift)
				Return
			}
			if (sym == 65364)
			{
				Buffer.MoveDown(shift)
				Return
			}
			/* Page_Up / Page_Down — move caret by a view page. */
			if (sym == 65365)
			{
				UInt_64 n = 0
				UInt_64 page = Buffer.ViewLines()
				While (n < page)
				{
					Buffer.MoveUp(shift)
					++n
				}
				Return
			}
			if (sym == 65366)
			{
				UInt_64 n = 0
				UInt_64 page = Buffer.ViewLines()
				While (n < page)
				{
					Buffer.MoveDown(shift)
					++n
				}
				Return
			}
			if (sym == 65360)
			{
				Buffer.MoveHome(shift)
				Return
			}
			if (sym == 65367)
			{
				Buffer.MoveEnd(shift)
				Return
			}
			if (utf >= 32)
			{
				if (utf < 127)
					Buffer.InsertChar(utf)
			}
			Return
		}

		Void OnKeyboardModifiers(UInt_64 data, UInt_64 keyboard, UInt_64 serial, UInt_64 depressed, UInt_64 latched, UInt_64 locked, UInt_64 group)
		{
			Return
		}

		UInt_64 MakeListener1(UInt_64 fn0)
		{
			UInt_64 p = Libc.Malloc(8)
			if (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			Return p
		}

		UInt_64 MakeListener2(UInt_64 fn0, UInt_64 fn1)
		{
			UInt_64 p = Libc.Malloc(16)
			if (p == 0)
				Return 0
			UInt_64 *a = (UInt_64 *)p
			a[0] = fn0
			a[1] = fn1
			Return p
		}

		UInt_64 MakeListener5(UInt_64 fn0, UInt_64 fn1, UInt_64 fn2, UInt_64 fn3, UInt_64 fn4)
		{
			UInt_64 p = Libc.Malloc(40)
			if (p == 0)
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
			if (g_cursor_theme != 0)
				Return
			if (g_shm == 0)
				Return
			if (g_compositor == 0)
				Return
			/* Default theme, 24px — name NULL selects XCURSOR_THEME / left_ptr set. */
			g_cursor_theme = wl_cursor_theme_load(0, 24, g_shm)
			if (g_cursor_theme == 0)
				Return
			g_cursor_surface = Wayland.CompositorCreateSurface(g_compositor)
			g_cursor_kind = 0
			Return
		}

		UInt_64 CursorFromTheme(Char_8 *name)
		{
			if (g_cursor_theme == 0)
				Return 0
			if (name == 0)
				Return 0
			Return wl_cursor_theme_get_cursor(g_cursor_theme, name)
		}

		/* Try primary CSS name, then X11-style alias (theme-dependent). */
		UInt_64 LoadCursorNamed(Char_8 *primary, Char_8 *alias)
		{
			UInt_64 cursor = CursorFromTheme(primary)
			if (cursor != 0)
				Return cursor
			if (alias != 0)
				Return CursorFromTheme(alias)
			Return 0
		}

		/*
		 * kind: 1 left_ptr, 2 text/ibeam,
		 *       11..20 = 10 + xdg_toplevel resize edge
		 *         (1 top, 2 bottom, 4 left, 5 tl, 6 bl, 8 right, 9 tr, 10 br).
		 */
		Void SetCursorKind(UInt_64 kind)
		{
			if (g_ptr_inside == 0)
				Return
			if (g_pointer == 0)
				Return
			if (g_cursor_theme == 0)
				Return
			if (g_cursor_surface == 0)
				Return
			if (kind == 0)
				kind = 1
			if (kind == g_cursor_kind)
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
			if (kind == 2)
			{
				/* Prefer CSS "text", then common aliases. */
				cursor = CursorFromTheme(text2)
				if (cursor == 0)
					cursor = CursorFromTheme(text3)
				if (cursor == 0)
					cursor = CursorFromTheme(text)
			}
			elif (kind == 11)
				cursor = LoadCursorNamed(top, topA)
			elif (kind == 12)
				cursor = LoadCursorNamed(bottom, bottomA)
			elif (kind == 14)
				cursor = LoadCursorNamed(sideL, sideLA)
			elif (kind == 15)
				cursor = LoadCursorNamed(tl, tlA)
			elif (kind == 16)
				cursor = LoadCursorNamed(bl, blA)
			elif (kind == 18)
				cursor = LoadCursorNamed(sideR, sideRA)
			elif (kind == 19)
				cursor = LoadCursorNamed(tr, trA)
			elif (kind == 20)
				cursor = LoadCursorNamed(br, brA)
			else
				cursor = CursorFromTheme(left)

			if (cursor == 0)
			{
				cursor = CursorFromTheme(left)
				kind = 1
			}
			if (cursor == 0)
				Return

			/* struct wl_cursor { uint image_count; pad; images**; name* } */
			UInt_64 *cp = (UInt_64 *)cursor
			UInt_64 count = cp[0]
			count = count & 4294967295
			if (count == 0)
				Return
			UInt_64 images = cp[1]
			if (images == 0)
				Return
			UInt_64 *imgArr = (UInt_64 *)images
			UInt_64 image = imgArr[0]
			if (image == 0)
				Return
			UInt_32 *im = (UInt_32 *)image
			UInt_64 hotX = im[2]
			UInt_64 hotY = im[3]
			UInt_64 width = im[0]
			UInt_64 height = im[1]
			UInt_64 buffer = wl_cursor_image_get_buffer(image)
			if (buffer == 0)
				Return

			/* Attach + commit before set_cursor — otherwise the compositor
			   may show a blank/stale surface (I-beam looks broken). */
			Wayland.SurfaceAttach(g_cursor_surface, buffer, 0, 0)
			Wayland.SurfaceDamage(g_cursor_surface, 0, 0, width, height)
			Wayland.SurfaceCommit(g_cursor_surface)
			Wayland.PointerSetCursor(g_pointer, g_ptr_serial, g_cursor_surface, hotX, hotY)
			g_cursor_kind = kind
			Return
		}

		Void SetupPointer()
		{
			if (g_seat == 0)
				Return
			if (g_pointer != 0)
				Return
			g_pointer = Wayland.SeatGetPointer(g_seat)
			if (g_pointer == 0)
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
			Wayland.AddListener(g_pointer, g_ptr_listener, 0)
			Return
		}

		Void SetupKeyboard()
		{
			if (g_seat == 0)
				Return
			if (g_keyboard != 0)
				Return
			g_keyboard = Wayland.SeatGetKeyboard(g_seat)
			if (g_keyboard == 0)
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
			Wayland.AddListener(g_keyboard, g_kb_listener, 0)
			Return
		}

		/* WL_SEAT_CAPABILITY_POINTER=1, KEYBOARD=2 */
		Void OnSeatCapabilities(UInt_64 data, UInt_64 seat, UInt_64 caps)
		{
			if ((caps & 1) != 0)
				SetupPointer()
			if ((caps & 2) != 0)
				SetupKeyboard()
			Return
		}

		Void SetupSeat()
		{
			if (g_seat == 0)
				Return
			UInt_64 fnCaps = 0
			fnCaps = FnAddr(OnSeatCapabilities)
			g_seat_listener = MakeListener1(fnCaps)
			Wayland.AddListener(g_seat, g_seat_listener, 0)
			Return
		}

		/* Swap to a fresh shm buffer before painting. Keeps the previous
		   frame on-screen (still attached) until Present commits the new one —
		   avoids Clear/redraw flicker while scrolling. */
		Void BeginFrame()
		{
			if (g_shm == 0)
				Return
			if (g_width == 0)
				Return
			if (g_height == 0)
				Return
			RetireCurrentBuffer()
			CreateShmBuffer(g_width, g_height)
			Return
		}

		Void Present()
		{
			if (g_surface == 0)
				Return
			if (g_buffer == 0)
				Return
			Wayland.SurfaceAttach(g_surface, g_buffer, 0, 0)
			Wayland.SurfaceDamage(g_surface, 0, 0, g_width, g_height)
			Wayland.SurfaceCommit(g_surface)
			Wayland.Flush(g_display)
			Return
		}

		Void PresentRegion(UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			if (g_surface == 0)
				Return
			if (g_buffer == 0)
				Return
			if (w == 0)
				Return
			if (h == 0)
				Return
			Wayland.SurfaceAttach(g_surface, g_buffer, 0, 0)
			Wayland.SurfaceDamage(g_surface, x, y, w, h)
			Wayland.SurfaceCommit(g_surface)
			Wayland.Flush(g_display)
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
				if (ch == 0)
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
				if (ch == 0)
					Break
				++n
			}
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch2 = suf[i]
				ch2 = ch2 & 255
				dst[n] = ch2
				if (ch2 == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		/* ~/.config/arctyxstudio/window — size, restore size, pos, maximized. */
		Void GeomConfigPath(Char_8 *out, UInt_64 cap)
		{
			out[0] = 0
			Char_8 env[] = "HOME"
			Char_8 *home = getenv(env)
			if (home == 0)
				Return
			if (home[0] == 0)
				Return
			GeomCopyZ(out, home, cap)
			Char_8 d1[] = "/.config"
			GeomAppendZ(out, cap, d1)
			mkdir(out, 493)
			GeomCopyZ(out, home, cap)
			Char_8 d2[] = "/.config/arctyxstudio"
			GeomAppendZ(out, cap, d2)
			mkdir(out, 493)
			GeomCopyZ(out, home, cap)
			Char_8 f[] = "/.config/arctyxstudio/window"
			GeomAppendZ(out, cap, f)
			Return
		}

		Void GeomWriteU64(UInt_64 fp, Char_8 *key, UInt_64 v)
		{
			UInt_64 kn = 0
			While (1)
			{
				UInt_64 ch = key[kn]
				ch = ch & 255
				if (ch == 0)
					Break
				++kn
			}
			fwrite(key, 1, kn, fp)
			Char_8 eq[] = "="
			fwrite(eq, 1, 1, fp)
			Char_8 dig[24]
			UInt_64 n = 0
			if (v == 0)
			{
				dig[0] = 48
				n = 1
			}
			else
			{
				UInt_64 tmp = v
				Char_8 rev[24]
				UInt_64 r = 0
				While (tmp != 0)
				{
					rev[r] = 48 + (tmp % 10)
					++r
					tmp = tmp / 10
				}
				While (r != 0)
				{
					--r
					dig[n] = rev[r]
					++n
				}
			}
			fwrite(dig, 1, n, fp)
			Char_8 nl[] = "\n"
			fwrite(nl, 1, 1, fp)
			Return
		}

		Void SaveGeometry()
		{
			Char_8 path[512]
			GeomConfigPath(path, 512)
			if (path[0] == 0)
				Return
			Char_8 modeW[] = "w"
			UInt_64 fp = fopen(path, modeW)
			if (fp == 0)
				Return
			/* When maximized, width/height are the fullscreen size; restore_* is
			   the last normal size. Position is recorded for compositors/session
			   managers that honor it (xdg clients cannot set absolute pos). */
			UInt_64 sw = g_width
			UInt_64 sh = g_height
			if (g_maximized != 0)
			{
				sw = g_restore_w
				sh = g_restore_h
			}
			Char_8 kMax[] = "maximized"
			Char_8 kW[] = "width"
			Char_8 kH[] = "height"
			Char_8 kRw[] = "restore_w"
			Char_8 kRh[] = "restore_h"
			Char_8 kX[] = "x"
			Char_8 kY[] = "y"
			GeomWriteU64(fp, kMax, g_maximized)
			GeomWriteU64(fp, kW, sw)
			GeomWriteU64(fp, kH, sh)
			GeomWriteU64(fp, kRw, g_restore_w)
			GeomWriteU64(fp, kRh, g_restore_h)
			GeomWriteU64(fp, kX, g_pos_x)
			GeomWriteU64(fp, kY, g_pos_y)
			fclose(fp)
			Return
		}

		UInt_64, UInt_64 GeomParseLine(Char_8 *line, Char_8 *keyOut, UInt_64 keyCap)
		{
			UInt_64 i = 0
			UInt_64 k = 0
			While (1)
			{
				UInt_64 ch = line[i]
				ch = ch & 255
				if (ch == 0)
					Return 1, 0
				if (ch == 61)
					Break
				if (k + 1 < keyCap)
				{
					keyOut[k] = ch
					++k
				}
				++i
			}
			keyOut[k] = 0
			++i
			UInt_64 v = 0
			UInt_64 any = 0
			While (1)
			{
				UInt_64 c2 = line[i]
				c2 = c2 & 255
				if (c2 == 0)
					Break
				if (c2 == 10)
					Break
				if (c2 == 13)
					Break
				if (c2 >= 48)
				{
					if (c2 <= 57)
					{
						v = v * 10 + (c2 - 48)
						any = 1
					}
				}
				++i
			}
			if (any == 0)
				Return 1, 0
			Return 0, v
		}

		/* 0 = loaded saved geometry; 1 = no file / first run. */
		UInt_64 LoadGeometry()
		{
			g_geom_loaded = 0
			g_want_max = 0
			Char_8 path[512]
			GeomConfigPath(path, 512)
			if (path[0] == 0)
			{
				g_want_max = 1
				Return 1
			}
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(path, modeR)
			if (fp == 0)
			{
				g_want_max = 1
				Return 1
			}
			Char_8 line[128]
			Char_8 key[32]
			UInt_64 maxv = 0
			UInt_64 w = g_width
			UInt_64 h = g_height
			UInt_64 rw = g_restore_w
			UInt_64 rh = g_restore_h
			UInt_64 px = 0
			UInt_64 py = 0
			UInt_64 got = 0
			While (fgets(line, 128, fp) != 0)
			{
				UInt_64 bad, v = GeomParseLine(line, key, 32)
				if (bad != 0)
					Continue
				Char_8 kMax[] = "maximized"
				Char_8 kW[] = "width"
				Char_8 kH[] = "height"
				Char_8 kRw[] = "restore_w"
				Char_8 kRh[] = "restore_h"
				Char_8 kX[] = "x"
				Char_8 kY[] = "y"
				if (Libc.StrCmp(key, kMax) == 0)
					maxv = v
				elif (Libc.StrCmp(key, kW) == 0)
					w = v
				elif (Libc.StrCmp(key, kH) == 0)
					h = v
				elif (Libc.StrCmp(key, kRw) == 0)
					rw = v
				elif (Libc.StrCmp(key, kRh) == 0)
					rh = v
				elif (Libc.StrCmp(key, kX) == 0)
					px = v
				elif (Libc.StrCmp(key, kY) == 0)
					py = v
				got = 1
			}
			fclose(fp)
			if (got == 0)
			{
				g_want_max = 1
				Return 1
			}
			if (w < 640)
				w = 640
			if (h < 400)
				h = 400
			if (rw < 640)
				rw = w
			if (rh < 400)
				rh = h
			g_width = w
			g_height = h
			g_restore_w = rw
			g_restore_h = rh
			g_pos_x = px
			g_pos_y = py
			g_want_max = maxv
			g_geom_loaded = 1
			Return 0
		}

		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			/* Saved geometry wins; otherwise use caller defaults then maximize
			   on first launch (no ~/.config/arctyxstudio/window yet). */
			if (LoadGeometry() != 0)
			{
				if (w != 0)
					g_width = w
				if (h != 0)
					g_height = h
				g_restore_w = g_width
				g_restore_h = g_height
				g_want_max = 1
			}
			UInt_64 initRc = XdgShell.Init()
			if (initRc != 0)
				Return 1
			g_display = Wayland.Connect(0)
			if (g_display == 0)
			{
				Char_8 err[] = "Wayland connect failed"
				Console.WriteLn(err, 22)
				Return 1
			}
			g_registry = Wayland.GetRegistry(g_display)
			if (g_registry == 0)
				Return 1

			UInt_64 fnGlobal = 0
			UInt_64 fnRemove = 0
			fnGlobal = FnAddr(OnRegistryGlobal)
			fnRemove = FnAddr(OnRegistryRemove)
			g_reg_listener = MakeListener2(fnGlobal, fnRemove)
			Wayland.AddListener(g_registry, g_reg_listener, 0)
			Wayland.Roundtrip(g_display)

			if (g_compositor == 0)
			{
				Char_8 err2[] = "Missing compositor/shm/xdg_wm_base"
				Console.WriteLn(err2, 34)
				Return 1
			}
			if (g_shm == 0)
				Return 1
			if (g_wm == 0)
				Return 1

			/* Pointer/keyboard attach from seat.capabilities (not before). */
			SetupSeat()
			Wayland.Roundtrip(g_display)
			/* Fallback if compositor never sent capabilities yet. */
			SetupPointer()
			SetupKeyboard()
			SetupCursors()
			Wayland.Roundtrip(g_display)

			UInt_64 fnPing = 0
			fnPing = FnAddr(OnWmPing)
			g_wm_listener = MakeListener2(fnPing, 0)
			Wayland.AddListener(g_wm, g_wm_listener, 0)

			g_surface = Wayland.CompositorCreateSurface(g_compositor)
			g_xdg_surface = XdgShell.GetXdgSurface(g_wm, g_surface)
			UInt_64 fnCfg = 0
			fnCfg = FnAddr(OnXdgConfigure)
			g_xdg_listener = MakeListener2(fnCfg, 0)
			Wayland.AddListener(g_xdg_surface, g_xdg_listener, 0)

			g_toplevel = XdgShell.GetToplevel(g_xdg_surface)
			UInt_64 fnTopCfg = 0
			UInt_64 fnTopClose = 0
			fnTopCfg = FnAddr(OnTopConfigure)
			fnTopClose = FnAddr(OnTopClose)
			g_top_listener = MakeListener2(fnTopCfg, fnTopClose)
			Wayland.AddListener(g_toplevel, g_top_listener, 0)

			if (title != 0)
			{
				XdgShell.SetTitle(g_toplevel, title)
			}
			Char_8 app[] = "arctyx.studio"
			XdgShell.SetAppId(g_toplevel, app)
			XdgShell.SetMinSize(g_toplevel, 640, 400)
			g_pending_w = g_width
			g_pending_h = g_height
			/* Request maximize before the first commit so the initial configure
			   is already maximized (first run + restored maximized sessions). */
			if (g_want_max != 0)
			{
				XdgShell.SetMaximized(g_toplevel)
				/* Optimistic until configure states are parsed (some compositors
				   deliver the maximized bit on a follow-up configure). */
				g_maximized = 1
			}
			Wayland.SurfaceCommit(g_surface)
			While (g_configured == 0)
			{
				UInt_64 drc = Wayland.Dispatch(g_display)
				UInt_64 neg1 = 18446744073709551615
				if (drc == neg1)
					Return 1
			}
			/* Drain a few more events so a delayed maximized configure lands. */
			if (g_want_max != 0)
			{
				UInt_64 spin = 0
				While (spin < 16)
				{
					Wayland.DispatchPending(g_display)
					if (g_maximized != 0)
					{
						if (g_width > g_restore_w)
							Break
						if (g_height > g_restore_h)
							Break
					}
					++spin
				}
			}

			UInt_64 shmRc = CreateShmBuffer(g_width, g_height)
			if (shmRc != 0)
				Return 1
			Present()
			g_running = 1
			/* Keep maximized flag if we asked for it and got a large surface. */
			if (g_want_max != 0)
				g_maximized = 1
			SaveGeometry()
			Return 0
		}

		UInt_64 Pump()
		{
			if (g_running == 0)
				Return 0
			UInt_64 drc = Wayland.Dispatch(g_display)
			UInt_64 neg1 = 18446744073709551615
			if (drc == neg1)
			{
				g_running = 0
				Return 0
			}
			Return g_running
		}

		UInt_64 PumpWait(UInt_32 timeoutMs)
		{
			if (g_running == 0)
				Return 0
			if (g_display == 0)
				Return 0

			UInt_64 neg1 = 18446744073709551615
			/* Drain anything already queued so motion coalesces into one UI tick. */
			Wayland.DispatchPending(g_display)

			UInt_64 tries = 0
			While (tries < 64)
			{
				UInt_64 pr = Wayland.PrepareRead(g_display)
				if (pr != neg1)
					Break
				UInt_64 pd = Wayland.DispatchPending(g_display)
				if (pd == neg1)
				{
					g_running = 0
					Return 0
				}
				++tries
			}

			Wayland.Flush(g_display)

			UInt_64 fd = Wayland.GetFd(g_display)
			UInt_64 fds = Libc.Malloc(8)
			if (fds == 0)
			{
				Wayland.CancelRead(g_display)
				Return Pump()
			}
			/* pollfd: int fd, short events, short revents — little-endian pack. */
			UInt_64 pack = fd & 4294967295
			UInt_64 ev = Libc.POLLIN
			pack = pack | (ev << 32)
			UInt_64 *fp = (UInt_64 *)fds
			fp[0] = pack

			UInt_64 timeout = timeoutMs
			poll(fds, 1, timeout)

			UInt_64 after = fp[0]
			Libc.Free(fds)
			UInt_64 revents = after >> 48
			revents = revents & 65535
			if (revents != 0)
			{
				UInt_64 rd = Wayland.ReadEvents(g_display)
				if (rd == neg1)
				{
					g_running = 0
					Return 0
				}
			}
			else
				Wayland.CancelRead(g_display)

			UInt_64 dp = Wayland.DispatchPending(g_display)
			if (dp == neg1)
			{
				g_running = 0
				Return 0
			}
			Return g_running
		}

		Void RequestMove()
		{
			if (g_toplevel == 0)
				Return
			if (g_seat == 0)
				Return
			XdgShell.Move(g_toplevel, g_seat, g_ptr_serial)
			Return
		}

		Void RequestResize(UInt_64 edges)
		{
			if (g_toplevel == 0)
				Return
			if (g_seat == 0)
				Return
			if (edges == 0)
				Return
			XdgShell.Resize(g_toplevel, g_seat, g_ptr_serial, edges)
			Return
		}

		Void Minimize()
		{
			if (g_toplevel == 0)
				Return
			XdgShell.SetMinimized(g_toplevel)
			Return
		}

		Void ToggleMaximize()
		{
			if (g_toplevel == 0)
				Return
			if (g_maximized != 0)
			{
				XdgShell.UnsetMaximized(g_toplevel)
				g_maximized = 0
			}
			else
			{
				if (g_width >= 640)
					g_restore_w = g_width
				if (g_height >= 400)
					g_restore_h = g_height
				XdgShell.SetMaximized(g_toplevel)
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
			if (g_cursor_surface != 0)
			{
				Wayland.Destroy(g_cursor_surface)
				g_cursor_surface = 0
			}
			if (g_cursor_theme != 0)
			{
				wl_cursor_theme_destroy(g_cursor_theme)
				g_cursor_theme = 0
			}
			g_cursor_kind = 0
			if (g_toplevel != 0)
			{
				Wayland.Destroy(g_toplevel)
				g_toplevel = 0
			}
			if (g_xdg_surface != 0)
			{
				Wayland.Destroy(g_xdg_surface)
				g_xdg_surface = 0
			}
			if (g_surface != 0)
			{
				Wayland.Destroy(g_surface)
				g_surface = 0
			}
			if (g_wm != 0)
			{
				Wayland.Destroy(g_wm)
				g_wm = 0
			}
			if (g_shm != 0)
			{
				Wayland.Destroy(g_shm)
				g_shm = 0
			}
			if (g_pointer != 0)
			{
				Wayland.Destroy(g_pointer)
				g_pointer = 0
			}
			if (g_keyboard != 0)
			{
				Wayland.Destroy(g_keyboard)
				g_keyboard = 0
			}
			if (g_seat != 0)
			{
				Wayland.Destroy(g_seat)
				g_seat = 0
			}
			if (g_compositor != 0)
			{
				Wayland.Destroy(g_compositor)
				g_compositor = 0
			}
			if (g_registry != 0)
			{
				Wayland.Destroy(g_registry)
				g_registry = 0
			}
			Wayland.Disconnect(g_display)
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
			if (g_seat == 0)
				Return 0
			Return 1
		}

		UInt_64 HasPointer()
		{
			if (g_pointer == 0)
				Return 0
			Return 1
		}

		UInt_64 HasKeyboard()
		{
			if (g_keyboard == 0)
				Return 0
			Return 1
		}

		UInt_64 TakeKey()
		{
			UInt_64 k = 0
			if (g_kb_pending == 0)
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
