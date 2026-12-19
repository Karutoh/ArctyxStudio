/* Win32 software-framebuffer window for Arctyx Studio. */
#include "../../Arctyx/std/Console.arc"
#include "Libc.arc"
#include "Xkb.arc"
#include "Buffer.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Decoration.arc"

Extern "user32.dll" UInt_16 RegisterClassA(UInt_64 wc)
Extern "user32.dll" UInt_64 CreateWindowExA(UInt_32 ex, Char_8 *cls, Char_8 *title, UInt_32 style, UInt_32 x, UInt_32 y, UInt_32 w, UInt_32 h, UInt_64 parent, UInt_64 menu, UInt_64 inst, UInt_64 param)
Extern "user32.dll" UInt_32 DestroyWindow(UInt_64 hwnd)
Extern "user32.dll" UInt_64 DefWindowProcA(UInt_64 hwnd, UInt_32 msg, UInt_64 wp, UInt_64 lp)
Extern "user32.dll" UInt_32 ShowWindow(UInt_64 hwnd, UInt_32 cmd)
Extern "user32.dll" UInt_32 UpdateWindow(UInt_64 hwnd)
Extern "user32.dll" UInt_32 PeekMessageA(UInt_64 msg, UInt_64 hwnd, UInt_32 min, UInt_32 max, UInt_32 remove)
Extern "user32.dll" UInt_32 TranslateMessage(UInt_64 msg)
Extern "user32.dll" UInt_64 DispatchMessageA(UInt_64 msg)
Extern "user32.dll" UInt_32 GetClientRect(UInt_64 hwnd, UInt_64 rect)
Extern "user32.dll" UInt_64 GetDC(UInt_64 hwnd)
Extern "user32.dll" UInt_32 ReleaseDC(UInt_64 hwnd, UInt_64 hdc)
Extern "user32.dll" UInt_32 InvalidateRect(UInt_64 hwnd, UInt_64 rect, UInt_32 erase)
Extern "user32.dll" UInt_32 AdjustWindowRect(UInt_64 rect, UInt_32 style, UInt_32 menu)
Extern "user32.dll" UInt_64 LoadCursorA(UInt_64 inst, UInt_64 name)
Extern "user32.dll" UInt_64 SetCursor(UInt_64 cursor)
Extern "user32.dll" UInt_32 SetCapture(UInt_64 hwnd)
Extern "user32.dll" UInt_32 ReleaseCapture()
Extern "user32.dll" UInt_32 PostQuitMessage(UInt_32 code)
Extern "user32.dll" UInt_16 GetKeyState(UInt_32 vk)
Extern "user32.dll" UInt_32 IsZoomed(UInt_64 hwnd)
Extern "gdi32.dll" UInt_32 StretchDIBits(UInt_64 hdc, UInt_32 x, UInt_32 y, UInt_32 dw, UInt_32 dh, UInt_32 sx, UInt_32 sy, UInt_32 sw, UInt_32 sh, UInt_64 bits, UInt_64 bmi, UInt_32 usage, UInt_32 rop)
Extern "kernel32.dll" UInt_64 GetModuleHandleA(Char_8 *name)
Extern "kernel32.dll" Void Sleep(UInt_32 ms)
Extern "kernel32.dll" UInt_64 GetTickCount64()

Namespace ehs
{
	Namespace Window
	{
		UInt_64 g_hwnd = 0
		UInt_64 g_pixels = 0
		UInt_64 g_width = 960
		UInt_64 g_height = 600
		UInt_64 g_running = 0
		UInt_64 g_dirty = 2
		UInt_64 g_ptr_x = 0
		UInt_64 g_ptr_y = 0
		UInt_64 g_ptr_inside = 0
		UInt_64 g_ptr_buttons = 0
		UInt_64 g_ptr_click = 0
		UInt_64 g_ptr_dblclick = 0
		UInt_64 g_last_click_ms = 0
		UInt_64 g_last_click_x = 0
		UInt_64 g_last_click_y = 0
		UInt_64 g_wheel_down = 0
		UInt_64 g_wheel_up = 0
		UInt_64 g_wheel_right = 0
		UInt_64 g_wheel_left = 0
		UInt_64 g_kb_key = 0
		UInt_64 g_kb_pending = 0
		UInt_64 g_maximized = 0
		UInt_64 g_cursor_kind = 0
		UInt_64 g_bmi = 0
		UInt_64 g_msg = 0
		Char_8 g_title[128]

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

		Void SyncBmi()
		{
			if (g_bmi == 0)
				Return
			UInt_64 *bmi = (UInt_64 *)g_bmi
			UInt_64 hdr = g_width
			hdr = hdr << 32
			hdr = hdr | 40
			bmi[0] = hdr
			UInt_64 negh = 0
			negh = negh - g_height
			negh = negh & 4294967295
			UInt_64 planes = 2097153
			planes = planes << 32
			planes = planes | negh
			bmi[1] = planes
			Return
		}

		UInt_64 EnsurePixels(UInt_64 w, UInt_64 h)
		{
			if (w == 0)
				w = 1
			if (h == 0)
				h = 1
			if (g_pixels != 0)
			{
				if (w == g_width)
				{
					if (h == g_height)
					{
						SyncBmi()
						Return 0
					}
				}
				free(g_pixels)
				g_pixels = 0
			}
			g_width = w
			g_height = h
			g_pixels = malloc(w * h * 4)
			if (g_pixels == 0)
				Return 1
			memset(g_pixels, 0, w * h * 4)
			SyncBmi()
			Return 0
		}

		Void Blit()
		{
			if (g_hwnd == 0)
				Return
			if (g_pixels == 0)
				Return
			if (g_bmi == 0)
				Return
			UInt_64 hdc = GetDC(g_hwnd)
			if (hdc == 0)
				Return
			StretchDIBits(hdc, 0, 0, g_width, g_height, 0, 0, g_width, g_height, g_pixels, g_bmi, 0, 13369376)
			ReleaseDC(g_hwnd, hdc)
			Return
		}

		UInt_64 MapVk(UInt_64 vk)
		{
			if (vk == 8)
				Return 65288
			if (vk == 9)
				Return 65289
			if (vk == 13)
				Return 65293
			if (vk == 27)
				Return 65307
			if (vk == 33)
				Return 65365
			if (vk == 34)
				Return 65366
			if (vk == 35)
				Return 65367
			if (vk == 36)
				Return 65360
			if (vk == 37)
				Return 65361
			if (vk == 38)
				Return 65362
			if (vk == 39)
				Return 65363
			if (vk == 40)
				Return 65364
			if (vk == 46)
				Return 65535
			if (vk == 114)
				Return 65472
			if (vk >= 65)
			{
				if (vk <= 90)
					Return vk + 32
			}
			Return vk
		}

		Void HandleKey(UInt_64 sym, UInt_64 utf)
		{
			g_kb_pending = 1
			g_dirty = 2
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

			Return
		}

		Void OnChar(UInt_64 ch)
		{
			if (Xkb.CtrlDown() != 0)
				Return
			if (ch < 32)
				Return
			if (ch >= 127)
				Return
			HandleKey(ch, ch)
			Return
		}

		Void OnKeyDown(UInt_64 vk)
		{
			UInt_64 sym = MapVk(vk)
			Xkb.Note(sym, 0)
			if (Xkb.CtrlDown() != 0)
			{
				HandleKey(sym, 0)
				Return
			}
			/* Printable keys arrive again as WM_CHAR. */
			if (sym >= 32)
			{
				if (sym < 127)
					Return
			}
			HandleKey(sym, 0)
			Return
		}

		Void OnMouse(UInt_64 lp)
		{
			UInt_64 x = lp & 65535
			UInt_64 y = (lp >> 16) & 65535
			if (x > 32767)
				x = 0
			if (y > 32767)
				y = 0
			g_ptr_x = x
			g_ptr_y = y
			g_ptr_inside = 1
			Return
		}

		UInt_64 WndProc(UInt_64 hwnd, UInt_64 msg, UInt_64 wp, UInt_64 lp)
		{
			if (msg == 2)
			{
				g_running = 0
				PostQuitMessage(0)
				Return 0
			}
			if (msg == 16)
			{
				g_running = 0
				Return 0
			}
			if (msg == 5)
			{
				UInt_64 w = lp & 65535
				UInt_64 h = (lp >> 16) & 65535
				if (wp == 1)
					g_maximized = 0
				if (wp == 2)
					g_maximized = 1
				EnsurePixels(w, h)
				g_dirty = 2
				Return 0
			}
			if (msg == 15)
			{
				Blit()
				Return DefWindowProcA(hwnd, msg, wp, lp)
			}
			if (msg == 512)
			{
				OnMouse(lp)
				Return 0
			}
			if (msg == 513)
			{
				OnMouse(lp)
				g_ptr_buttons = 1
				UInt_64 now = GetTickCount64()
				UInt_64 dbl = 0
				if (g_last_click_ms != 0)
				{
					UInt_64 dt = now - g_last_click_ms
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
				g_ptr_click = 1
				if (dbl != 0)
					g_ptr_dblclick = 1
				g_last_click_ms = now
				g_last_click_x = g_ptr_x
				g_last_click_y = g_ptr_y
				g_dirty = 2
				SetCapture(hwnd)
				Return 0
			}
			if (msg == 514)
			{
				g_ptr_buttons = 0
				ReleaseCapture()
				if (g_dirty < 1)
					g_dirty = 1
				Return 0
			}
			if (msg == 522)
			{
				UInt_64 delta = (wp >> 16) & 65535
				if (delta > 32767)
					g_wheel_up = g_wheel_up + 1
				else
					g_wheel_down = g_wheel_down + 1
				g_dirty = 2
				Return 0
			}
			if (msg == 526)
			{
				UInt_64 delta = (wp >> 16) & 65535
				if (delta > 32767)
					g_wheel_left = g_wheel_left + 1
				else
					g_wheel_right = g_wheel_right + 1
				Return 0
			}
			if (msg == 256)
			{
				OnKeyDown(wp)
				Return 0
			}
			if (msg == 258)
			{
				OnChar(wp)
				Return 0
			}
			if (msg == 32)
			{
				Return 1
			}
			Return DefWindowProcA(hwnd, msg, wp, lp)
		}

		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			if (w != 0)
				g_width = w
			if (h != 0)
				g_height = h
			UInt_64 inst = GetModuleHandleA(0)
			UInt_64 wc = malloc(72)
			if (wc == 0)
				Return 1
			memset(wc, 0, 72)
			UInt_64 *q = (UInt_64 *)wc
			/* CS_HREDRAW | CS_VREDRAW | CS_DBLCLKS in the low 32 bits of the first word. */
			q[0] = 11
			UInt_64 proc = 0
			proc = FnAddr(WndProc)
			q[1] = proc
			q[3] = inst
			UInt_64 cursor = LoadCursorA(0, 32512)
			q[5] = cursor
			Char_8 cls[] = "ArctyxStudio"
			UInt_64 clsAddr = cls
			q[8] = clsAddr
			RegisterClassA(wc)
			free(wc)
			UInt_64 rect = malloc(16)
			if (rect == 0)
				Return 1
			memset(rect, 0, 16)
			UInt_64 *rq = (UInt_64 *)rect
			/* RECT is four 32-bit ints: right in the high half of word 0, bottom in word 1. */
			rq[0] = 0
			UInt_64 whpack = g_height
			whpack = whpack << 32
			whpack = whpack | g_width
			rq[1] = whpack
			AdjustWindowRect(rect, 13565952, 0)
			UInt_64 left = rq[0]
			left = left & 4294967295
			UInt_64 top = rq[0] >> 32
			UInt_64 packed = rq[1]
			UInt_64 right = packed & 4294967295
			UInt_64 bottom = packed >> 32
			UInt_64 ww = right - left
			UInt_64 hh = bottom - top
			free(rect)
			g_hwnd = CreateWindowExA(0, cls, title, 13565952, 80, 60, ww, hh, 0, 0, inst, 0)
			if (g_hwnd == 0)
			{
				Char_8 err[] = "CreateWindow failed"
				Console.WriteLn(err, 19)
				Return 1
			}
			if (EnsurePixels(g_width, g_height) != 0)
				Return 1
			g_bmi = malloc(40)
			if (g_bmi == 0)
				Return 1
			memset(g_bmi, 0, 40)
			UInt_64 *bmi = (UInt_64 *)g_bmi
			UInt_64 hdr = g_width
			hdr = hdr << 32
			hdr = hdr | 40
			bmi[0] = hdr
			UInt_64 negh = 0
			negh = negh - g_height
			negh = negh & 4294967295
			UInt_64 planes = 2097153
			planes = planes << 32
			planes = planes | negh
			bmi[1] = planes
			g_msg = malloc(48)
			if (g_msg == 0)
				Return 1
			ShowWindow(g_hwnd, 3)
			UpdateWindow(g_hwnd)
			g_maximized = 1
			g_running = 1
			g_dirty = 2
			Return 0
		}

		Void PumpOnce()
		{
			if (g_msg == 0)
				Return
			While (PeekMessageA(g_msg, 0, 0, 0, 1) != 0)
			{
				UInt_32 *m = (UInt_32 *)(g_msg + 8)
				if (m[0] == 18)
				{
					g_running = 0
					Return
				}
				TranslateMessage(g_msg)
				DispatchMessageA(g_msg)
			}
			Return
		}

		UInt_64 Pump()
		{
			if (g_running == 0)
				Return 0
			PumpOnce()
			Return g_running
		}

		UInt_64 PumpWait(UInt_32 timeoutMs)
		{
			if (g_running == 0)
				Return 0
			PumpOnce()
			if (g_running == 0)
				Return 0
			if (PeekMessageA(g_msg, 0, 0, 0, 0) == 0)
				Sleep(timeoutMs)
			PumpOnce()
			Return g_running
		}

		Void BeginFrame()
		{
			Return
		}

		Void Present()
		{
			Blit()
			Return
		}

		Void PresentRegion(UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			Blit()
			Return
		}

		Void RequestMove()
		{
			Return
		}

		Void RequestResize(UInt_64 edges)
		{
			Return
		}

		Void Minimize()
		{
			if (g_hwnd != 0)
				ShowWindow(g_hwnd, 6)
			Return
		}

		Void ToggleMaximize()
		{
			if (g_hwnd == 0)
				Return
			if (IsZoomed(g_hwnd) != 0)
			{
				ShowWindow(g_hwnd, 9)
				g_maximized = 0
			}
			else
			{
				ShowWindow(g_hwnd, 3)
				g_maximized = 1
			}
			g_dirty = 2
			Return
		}

		UInt_64 Maximized()
		{
			if (g_hwnd == 0)
				Return g_maximized
			if (IsZoomed(g_hwnd) != 0)
				Return 1
			Return 0
		}

		Void RequestClose()
		{
			g_running = 0
			Return
		}

		Void Close()
		{
			g_running = 0
			if (g_hwnd != 0)
			{
				DestroyWindow(g_hwnd)
				g_hwnd = 0
			}
			if (g_pixels != 0)
			{
				free(g_pixels)
				g_pixels = 0
			}
			if (g_bmi != 0)
			{
				free(g_bmi)
				g_bmi = 0
			}
			if (g_msg != 0)
			{
				free(g_msg)
				g_msg = 0
			}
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
			Return 1
		}

		UInt_64 HasPointer()
		{
			Return 1
		}

		UInt_64 HasKeyboard()
		{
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
			Return
		}

		Void SetCursorKind(UInt_64 kind)
		{
			UInt_64 id = 32512
			if (kind == 2)
				id = 32513
			elif (kind == 11)
				id = 32645
			elif (kind == 12)
				id = 32644
			elif (kind == 13)
				id = 32644
			elif (kind == 14)
				id = 32644
			elif (kind == 15)
				id = 32643
			elif (kind == 16)
				id = 32642
			elif (kind == 17)
				id = 32643
			elif (kind == 18)
				id = 32642
			SetCursor(LoadCursorA(0, id))
			g_cursor_kind = kind
			Return
		}
	}
}
