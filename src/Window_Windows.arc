/* Win32 software-framebuffer window for Arctyx Studio. */
#include "../../../CLionProjects/Arctyx/std/Console.arc"
#include "Libc.arc"
#include "Xkb.arc"
#include "Buffer.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Git.arc"
#include "Decoration.arc"
#include "Setup.arc"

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
Extern "user32.dll" UInt_16 GetAsyncKeyState(UInt_32 vk)
Extern "user32.dll" UInt_32 IsZoomed(UInt_64 hwnd)
Extern "user32.dll" UInt_64 SendMessageA(UInt_64 hwnd, UInt_32 msg, UInt_64 wp, UInt_64 lp)
Extern "user32.dll" UInt_32 GetCursorPos(UInt_64 point)
Extern "user32.dll" UInt_32 GetSystemMetrics(UInt_32 index)
Extern "user32.dll" UInt_32 GetWindowRect(UInt_64 hwnd, UInt_64 rect)
Extern "user32.dll" UInt_32 SystemParametersInfoA(UInt_32 action, UInt_32 uiParam, UInt_64 pvParam, UInt_32 winIni)
Extern "dwmapi.dll" UInt_32 DwmExtendFrameIntoClientArea(UInt_64 hwnd, UInt_64 margins)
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
		UInt_64 g_live_paint = 0
		UInt_64 g_width = 960
		UInt_64 g_height = 600
		UInt_64 g_restore_w = 960
		UInt_64 g_restore_h = 600
		UInt_64 g_pos_x = 80
		UInt_64 g_pos_y = 60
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
		UInt_64 g_hold_vk = 0
		UInt_64 g_hold_utf = 0
		UInt_64 g_hold_down = 0
		UInt_64 g_hold_last = 0
		UInt_64 g_maximized = 0
		UInt_64 g_cursor_kind = 0
		UInt_64 g_bmi = 0
		UInt_64 g_msg = 0
		UInt_64 g_client_rc = 0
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

		Void SyncToClient()
		{
			if (g_hwnd == 0)
				Return
			if (g_client_rc == 0)
				g_client_rc = malloc(16)
			if (g_client_rc == 0)
				Return
			GetClientRect(g_hwnd, g_client_rc)
			UInt_32 *cp = (UInt_32 *)g_client_rc
			UInt_64 cw = cp[2]
			UInt_64 ch = cp[3]
			if (cw > cp[0])
				cw = cw - cp[0]
			if (ch > cp[1])
				ch = ch - cp[1]
			if (cw == 0)
				Return
			if (ch == 0)
				Return
			if (cw == g_width)
			{
				if (ch == g_height)
					Return
			}
			EnsurePixels(cw, ch)
			g_dirty = 2
			Return
		}

		Void LivePaint()
		{
			if (g_live_paint != 0)
				Return
			g_live_paint = 1
			ehs::Ui::Render()
			Blit()
			g_live_paint = 0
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
			if (ehs::Xkb::CtrlDown() != 0)
			{
				if (sym == 115 || sym == 83)
				{
					ehs::Buffer::Save()
					Return
				}
				if (sym == 102 || sym == 70)
				{
					ehs::WatchBar::Blur()
					ehs::FindBar::Focus()
					Return
				}
				/* Ctrl+G — Find Next (same as F3). */
				if (sym == 103 || sym == 71)
				{
					ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
					Return
				}
				/* Ctrl+A / C / X / V — focused field, console/build selection, else editor. */
				if (sym == 97 || sym == 65)
				{
					if (ehs::FindBar::Focused() != 0)
						ehs::FindBar::SelectAll()
					elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::SelectAll()
					elif (ehs::Ui::ConFocused() != 0)
						ehs::Ui::ConSelectAll()
					else
					{
						Char_8 *p = ehs::Buffer::Path()
						if (p[0] != 0)
							ehs::Buffer::SelectAll()
					}
					Return
				}
				if (sym == 99 || sym == 67)
				{
					if (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Copy()
					elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Copy()
					elif (ehs::Ui::ConHasSel() != 0)
						ehs::Ui::ConCopy()
					else
						ehs::Buffer::Copy()
					Return
				}
				if (sym == 120 || sym == 88)
				{
					if (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Cut()
					elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Cut()
					elif (ehs::Ui::ConFocused() != 0)
						Return
					else
						ehs::Buffer::Cut()
					Return
				}
				if (sym == 118 || sym == 86)
				{
					if (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Paste()
					elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Paste()
					elif (ehs::Ui::ConFocused() != 0)
						Return
					else
						ehs::Buffer::Paste()
					Return
				}
				/* Ctrl+Z undo; Ctrl+Y or Ctrl+Shift+Z redo. */
				if (sym == 122 || sym == 90)
				{
					if (ehs::Xkb::ShiftDown() != 0)
					{
						if (ehs::FindBar::Focused() != 0)
							ehs::FindBar::Redo()
						elif (ehs::WatchBar::Focused() != 0)
							ehs::WatchBar::Redo()
						else
							ehs::Buffer::Redo()
					}
					else
					{
						if (ehs::FindBar::Focused() != 0)
							ehs::FindBar::Undo()
						elif (ehs::WatchBar::Focused() != 0)
							ehs::WatchBar::Undo()
						else
							ehs::Buffer::Undo()
					}
					Return
				}
				if (sym == 121 || sym == 89)
				{
					if (ehs::FindBar::Focused() != 0)
						ehs::FindBar::Redo()
					elif (ehs::WatchBar::Focused() != 0)
						ehs::WatchBar::Redo()
					else
						ehs::Buffer::Redo()
					Return
				}
				Return
			}
			/* F3 — Find Next. */
			if (sym == 65472)
			{
				ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
				Return
			}
			if (ehs::Git::MsgFocused() != 0)
			{
				if (sym == 65307)
				{
					ehs::Git::BlurMsg()
					Return
				}
				if (sym == 65288)
				{
					ehs::Git::Backspace()
					Return
				}
				if (sym == 65361)
				{
					ehs::Git::MoveLeft()
					Return
				}
				if (sym == 65363)
				{
					ehs::Git::MoveRight()
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					ehs::Git::RequestCommit()
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						ehs::Git::InsertChar(utf)
				}
				Return
			}
			if (ehs::WatchSizeBar::Focused() != 0)
			{
				if (sym == 65307)
				{
					ehs::WatchSizeBar::Blur()
					Return
				}
				if (sym == 65288)
				{
					ehs::WatchSizeBar::Backspace()
					Return
				}
				if (sym == 65361)
				{
					ehs::WatchSizeBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					ehs::WatchSizeBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					ehs::WatchSizeBar::RequestCommit()
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						ehs::WatchSizeBar::InsertChar(utf)
				}
				Return
			}
			if (ehs::WatchBar::Focused() != 0)
			{
				if (sym == 65307)
				{
					ehs::WatchBar::Blur()
					Return
				}
				if (sym == 65288)
				{
					ehs::WatchBar::Backspace()
					Return
				}
				if (sym == 65361)
				{
					ehs::WatchBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					ehs::WatchBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					ehs::WatchBar::RequestCommit()
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						ehs::WatchBar::InsertChar(utf)
				}
				Return
			}
			if (ehs::FindBar::Focused() != 0)
			{
				if (sym == 65307)
				{
					ehs::FindBar::Close()
					Return
				}
				if (sym == 65288)
				{
					ehs::FindBar::Backspace()
					Return
				}
				if (sym == 65361)
				{
					ehs::FindBar::MoveLeft(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65363)
				{
					ehs::FindBar::MoveRight(ehs::Xkb::ShiftDown())
					Return
				}
				if (sym == 65293 || sym == 65290)
				{
					if (ehs::FindBar::ReplaceFocused() != 0)
						ehs::Buffer::ReplaceNext(ehs::FindBar::Text(), ehs::FindBar::ReplaceText(), ehs::FindBar::CaseSensitive())
					else
						ehs::Buffer::FindNext(ehs::FindBar::Text(), ehs::FindBar::CaseSensitive())
					Return
				}
				if (utf >= 32)
				{
					if (utf < 127)
						ehs::FindBar::InsertChar(utf)
				}
				Return
			}
			/* No open document (all tabs closed) — ignore editor keys. */
			Char_8 *edPath = ehs::Buffer::Path()
			if (edPath[0] == 0)
				Return
			if (sym == 65288)
			{
				ehs::Buffer::Backspace()
				Return
			}
			if (sym == 65535)
			{
				ehs::Buffer::DeleteForward()
				Return
			}
			if (sym == 65293 || sym == 65290)
			{
				ehs::Buffer::InsertNewline()
				Return
			}
			/* XKB_KEY_Tab — InsertChar already accepts '\t' (display expands to TAB_STOP). */
			if (sym == 65289)
			{
				ehs::Buffer::InsertChar(9)
				Return
			}
			UInt_64 shift = ehs::Xkb::ShiftDown()
			if (sym == 65361)
			{
				ehs::Buffer::MoveLeft(shift)
				Return
			}
			if (sym == 65363)
			{
				ehs::Buffer::MoveRight(shift)
				Return
			}
			if (sym == 65362)
			{
				ehs::Buffer::MoveUp(shift)
				Return
			}
			if (sym == 65364)
			{
				ehs::Buffer::MoveDown(shift)
				Return
			}
			/* Page_Up / Page_Down — move caret by a view page. */
			if (sym == 65365)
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
			if (sym == 65366)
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
			if (sym == 65360)
			{
				ehs::Buffer::MoveHome(shift)
				Return
			}
			if (sym == 65367)
			{
				ehs::Buffer::MoveEnd(shift)
				Return
			}
			if (utf >= 32)
			{
				if (utf < 127)
					ehs::Buffer::InsertChar(utf)
			}
			Return

			Return
		}

		Void NoteKeyHold(UInt_64 vk)
		{
			UInt_64 now = GetTickCount64()
			if (g_hold_vk != vk)
			{
				g_hold_vk = vk
				g_hold_utf = 0
				g_hold_down = now
			}
			g_hold_last = now
			Return
		}

		Void ClearKeyHold()
		{
			g_hold_vk = 0
			g_hold_utf = 0
			g_hold_down = 0
			g_hold_last = 0
			Return
		}

		Void RepeatHeldKey()
		{
			if (g_hold_vk == 0)
				Return
			UInt_32 vk32 = g_hold_vk
			UInt_64 st = GetAsyncKeyState(vk32)
			if ((st & 32768) == 0)
			{
				ClearKeyHold()
				Return
			}
			UInt_64 now = GetTickCount64()
			if (now < g_hold_down)
				Return
			if (now - g_hold_down < 400)
				Return
			if (now < g_hold_last)
				Return
			if (now - g_hold_last < 33)
				Return
			g_hold_last = now
			if (ehs::Xkb::CtrlDown() != 0)
				Return
			if (g_hold_utf >= 32)
			{
				if (g_hold_utf < 127)
				{
					HandleKey(g_hold_utf, g_hold_utf)
					Return
				}
			}
			UInt_64 sym = MapVk(g_hold_vk)
			HandleKey(sym, 0)
			Return
		}

		Void OnChar(UInt_64 ch)
		{
			if (ehs::Xkb::CtrlDown() != 0)
				Return
			if (ch < 32)
				Return
			if (ch >= 127)
				Return
			if (g_hold_vk != 0)
			{
				g_hold_utf = ch
				g_hold_last = GetTickCount64()
			}
			HandleKey(ch, ch)
			Return
		}

		Void OnKeyDown(UInt_64 vk)
		{
			NoteKeyHold(vk)
			UInt_64 sym = MapVk(vk)
			ehs::Xkb::Note(sym, 0)
			if (ehs::Xkb::CtrlDown() != 0)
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
			if (msg == 8)
			{
				ClearKeyHold()
				Return DefWindowProcA(hwnd, msg, wp, lp)
			}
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
			if (msg == 3)
			{
				if (IsZoomed(hwnd) == 0)
				{
					UInt_64 wr = malloc(16)
					if (wr != 0)
					{
						GetWindowRect(hwnd, wr)
						UInt_32 *rp = (UInt_32 *)wr
						g_pos_x = rp[0]
						g_pos_y = rp[1]
						free(wr)
					}
				}
				Return DefWindowProcA(hwnd, msg, wp, lp)
			}
			/* WM_ERASEBKGND — skip the default black erase; the framebuffer is painted in WM_PAINT. */
			if (msg == 20)
				Return 1
			if (msg == 5)
			{
				UInt_64 w = lp & 65535
				UInt_64 h = (lp >> 16) & 65535
				if (wp == 1)
					g_maximized = 0
				if (wp == 2)
					g_maximized = 1
				if (g_maximized == 0)
				{
					if (w >= 640)
						g_restore_w = w
					if (h >= 400)
						g_restore_h = h
				}
				EnsurePixels(w, h)
				g_dirty = 2
				LivePaint()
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
					if (dt < 500)
					{
						UInt_64 near = 1
						if (g_ptr_x > g_last_click_x + 16)
							near = 0
						if (g_last_click_x > g_ptr_x + 16)
							near = 0
						if (g_ptr_y > g_last_click_y + 16)
							near = 0
						if (g_last_click_y > g_ptr_y + 16)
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
			/* WM_LBUTTONDBLCLK — CS_DBLCLKS delivers the second press here, not as WM_LBUTTONDOWN. */
			if (msg == 515)
			{
				OnMouse(lp)
				g_ptr_buttons = 1
				g_ptr_click = 1
				g_ptr_dblclick = 1
				g_last_click_ms = GetTickCount64()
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
				/* WM_MOUSEWHEEL: positive delta is away from the user (scroll up). */
				UInt_64 delta = (wp >> 16) & 65535
				if (delta > 32767)
					g_wheel_down = g_wheel_down + 1
				else
					g_wheel_up = g_wheel_up + 1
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
			if (msg == 257)
			{
				if (wp == g_hold_vk)
					ClearKeyHold()
				Return 0
			}
			if (msg == 258)
			{
				OnChar(wp)
				Return 0
			}
			if (msg == 261)
			{
				if (wp == g_hold_vk)
					ClearKeyHold()
				Return 0
			}
			if (msg == 32)
			{
				SetCursorKind(g_cursor_kind)
				Return 1
			}
			/* WM_NCCALCSIZE — drop the native caption and frame. */
			if (msg == 131)
			{
				if (wp != 0)
				{
					if (IsZoomed(hwnd) != 0)
					{
						UInt_32 *rc = (UInt_32 *)lp
						UInt_32 frameX = GetSystemMetrics(32) + GetSystemMetrics(92)
						UInt_32 frameY = GetSystemMetrics(33) + GetSystemMetrics(92)
						rc[0] = rc[0] + frameX
						rc[1] = rc[1] + frameY
						rc[2] = rc[2] - frameX
						rc[3] = rc[3] - frameY
					}
					Return 0
				}
			}
			/* WM_NCPAINT — keep the native frame from drawing. */
			if (msg == 133)
				Return 0
			/* WM_NCACTIVATE — keep activation, skip the native caption paint.
			   NCCALCSIZE makes the client cover the whole window, so DefWindowProc
			   would otherwise draw the title bar on top of Studio chrome. */
			if (msg == 134)
			{
				UInt_64 r = DefWindowProcA(hwnd, msg, wp, 18446744073709551615)
				LivePaint()
				Return r
			}
			/* WM_ACTIVATE — DWM can still restyle the frame after NCACTIVATE. */
			if (msg == 6)
			{
				UInt_64 r = DefWindowProcA(hwnd, msg, wp, lp)
				LivePaint()
				Return r
			}
			/* WM_NCUAHDRAWCAPTION / WM_NCUAHDRAWFRAME — themed caption paint. */
			if (msg == 174)
				Return 0
			if (msg == 175)
				Return 0
			/* WM_SETTEXT / WM_SETICON — keep the taskbar title, then restore chrome. */
			if (msg == 12)
			{
				UInt_64 r = DefWindowProcA(hwnd, msg, wp, lp)
				LivePaint()
				Return r
			}
			if (msg == 128)
			{
				UInt_64 r = DefWindowProcA(hwnd, msg, wp, lp)
				LivePaint()
				Return r
			}
			Return DefWindowProcA(hwnd, msg, wp, lp)
		}

		Void DisplayWorkArea(UInt_64 out)
		{
			UInt_32 *r = (UInt_32 *)out
			r[0] = 0
			r[1] = 0
			r[2] = GetSystemMetrics(0)
			r[3] = GetSystemMetrics(1)
			UInt_32 ok = SystemParametersInfoA(48, 0, out, 0)
			if (ok == 0)
			{
				r[0] = 0
				r[1] = 0
				r[2] = GetSystemMetrics(0)
				r[3] = GetSystemMetrics(1)
			}
			Return
		}

		Void FirstLaunchSize()
		{
			UInt_64 wr = malloc(16)
			if (wr == 0)
				Return
			DisplayWorkArea(wr)
			UInt_32 *r = (UInt_32 *)wr
			UInt_64 left = r[0]
			UInt_64 top = r[1]
			UInt_64 right = r[2]
			UInt_64 bottom = r[3]
			free(wr)
			UInt_64 dw = 1920
			UInt_64 dh = 1080
			if (right > left)
				dw = right - left
			if (bottom > top)
				dh = bottom - top
			UInt_64 ww = dw * 3 / 4
			UInt_64 hh = dh * 3 / 4
			if (ww < 640)
				ww = 640
			if (hh < 400)
				hh = 400
			if (ww > dw)
				ww = dw
			if (hh > dh)
				hh = dh
			g_width = ww
			g_height = hh
			g_restore_w = ww
			g_restore_h = hh
			g_pos_x = left
			g_pos_y = top
			if (dw > ww)
				g_pos_x = left + (dw - ww) / 2
			if (dh > hh)
				g_pos_y = top + (dh - hh) / 2
			g_maximized = 0
			Return
		}

		Void LoadGeometry()
		{
			if (ehs::Setup::HasWindow() == 0)
			{
				FirstLaunchSize()
				Return
			}
			UInt_64 sw = ehs::Setup::WindowWidth()
			UInt_64 sh = ehs::Setup::WindowHeight()
			UInt_64 rw = ehs::Setup::WindowRestoreW()
			UInt_64 rh = ehs::Setup::WindowRestoreH()
			if (sw < 640)
				sw = 640
			if (sh < 400)
				sh = 400
			if (rw < 640)
				rw = sw
			if (rh < 400)
				rh = sh
			g_width = sw
			g_height = sh
			g_restore_w = rw
			g_restore_h = rh
			g_pos_x = ehs::Setup::WindowX()
			g_pos_y = ehs::Setup::WindowY()
			g_maximized = ehs::Setup::WindowMaximized()
			Return
		}

		Void SaveGeometry()
		{
			if (g_hwnd == 0)
				Return
			UInt_64 wr = malloc(16)
			if (wr != 0)
			{
				GetWindowRect(g_hwnd, wr)
				UInt_32 *rp = (UInt_32 *)wr
				if (IsZoomed(g_hwnd) == 0)
				{
					g_pos_x = rp[0]
					g_pos_y = rp[1]
				}
				free(wr)
			}
			UInt_64 maxed = 0
			if (IsZoomed(g_hwnd) != 0)
				maxed = 1
			UInt_64 sw = g_width
			UInt_64 sh = g_height
			if (maxed != 0)
			{
				sw = g_restore_w
				sh = g_restore_h
			}
			ehs::Setup::SetWindow(maxed, sw, sh, g_restore_w, g_restore_h, g_pos_x, g_pos_y)
			Return
		}

		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			LoadGeometry()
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
			/* WS_OVERLAPPEDWINDOW; NCCALCSIZE removes the visible caption. */
			g_hwnd = CreateWindowExA(0, cls, title, 13565952, g_pos_x, g_pos_y, g_width, g_height, 0, 0, inst, 0)
			if (g_hwnd == 0)
			{
				Char_8 err[] = "CreateWindow failed"
				ehs::Console::WriteLn(err, 19)
				Return 1
			}
			UInt_64 margins = malloc(16)
			if (margins != 0)
			{
				UInt_32 *mg = (UInt_32 *)margins
				mg[0] = 1
				mg[1] = 1
				mg[2] = 1
				mg[3] = 1
				DwmExtendFrameIntoClientArea(g_hwnd, margins)
				free(margins)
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
			if (g_maximized != 0)
				ShowWindow(g_hwnd, 3)
			else
				ShowWindow(g_hwnd, 5)
			UpdateWindow(g_hwnd)
			SyncToClient()
			if (IsZoomed(g_hwnd) != 0)
				g_maximized = 1
			else
				g_maximized = 0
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
			RepeatHeldKey()
			/* Client size can settle after the first WM_SIZE; keep hits in sync. */
			SyncToClient()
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

		UInt_64 CursorLParam()
		{
			UInt_64 pt = malloc(8)
			if (pt == 0)
				Return 0
			memset(pt, 0, 8)
			GetCursorPos(pt)
			UInt_32 *p = (UInt_32 *)pt
			UInt_64 packed = p[1]
			packed = packed << 32
			packed = packed | p[0]
			free(pt)
			Return packed
		}

		Void BeginNcDrag(UInt_64 hit)
		{
			if (g_hwnd == 0)
				Return
			ReleaseCapture()
			SendMessageA(g_hwnd, 161, hit, CursorLParam())
			Return
		}

		Void RequestMove()
		{
			BeginNcDrag(2)
			Return
		}

		Void RequestResize(UInt_64 edges)
		{
			UInt_64 hit = 0
			if (edges == 1)
				hit = 12
			elif (edges == 2)
				hit = 15
			elif (edges == 4)
				hit = 10
			elif (edges == 5)
				hit = 13
			elif (edges == 6)
				hit = 16
			elif (edges == 8)
				hit = 11
			elif (edges == 9)
				hit = 14
			elif (edges == 10)
				hit = 17
			if (hit == 0)
				Return
			BeginNcDrag(hit)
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
			SaveGeometry()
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
			/* IDC_ARROW / IDC_IBEAM, then size cursors for kind = 10 + edge:
			   11/12 NS, 14/18 WE, 15/20 NWSE, 16/19 NESW. */
			UInt_64 id = 32512
			if (kind == 2)
				id = 32513
			elif (kind == 11)
				id = 32645
			elif (kind == 12)
				id = 32645
			elif (kind == 14)
				id = 32644
			elif (kind == 18)
				id = 32644
			elif (kind == 15)
				id = 32642
			elif (kind == 20)
				id = 32642
			elif (kind == 16)
				id = 32643
			elif (kind == 19)
				id = 32643
			SetCursor(LoadCursorA(0, id))
			g_cursor_kind = kind
			Return
		}
	}
}
