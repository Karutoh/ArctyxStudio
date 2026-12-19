/* Cocoa software-framebuffer window via libarctyx_mac.dylib. */
#include "../../Arctyx/std/Console.arc"
#include "Libc.arc"
#include "Xkb.arc"
#include "Buffer.arc"
#include "FindBar.arc"
#include "WatchBar.arc"
#include "WatchSizeBar.arc"
#include "Decoration.arc"

Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_open(Char_8 *title, UInt_64 w, UInt_64 h)
Extern "libarctyx_mac.dylib" Void arctx_mac_close()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_pump(UInt_64 timeoutMs)
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_pixels()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_width()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_height()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_mouse_x()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_mouse_y()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_mouse_inside()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_mouse_buttons()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_click()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_dbl()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_wd()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_wu()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_wr()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_wl()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_take_key()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_key_utf()
Extern "libarctyx_mac.dylib" Void arctx_mac_present()
Extern "libarctyx_mac.dylib" Void arctx_mac_minimize()
Extern "libarctyx_mac.dylib" Void arctx_mac_toggle_max()
Extern "libarctyx_mac.dylib" UInt_64 arctx_mac_maximized()
Extern "libarctyx_mac.dylib" Void arctx_mac_set_cursor(UInt_64 kind)

Namespace ehs
{
	Namespace Window
	{
		UInt_64 g_running = 0
		UInt_64 g_dirty = 2
		UInt_64 g_width = 960
		UInt_64 g_height = 600
		UInt_64 g_pixels = 0
		UInt_64 g_kb_pending = 0
		UInt_64 g_kb_key = 0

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

		Void SyncSize()
		{
			UInt_64 w = arctx_mac_width()
			UInt_64 h = arctx_mac_height()
			if (w != g_width)
			{
				g_width = w
				g_dirty = 2
			}
			if (h != g_height)
			{
				g_height = h
				g_dirty = 2
			}
			g_pixels = arctx_mac_pixels()
			Return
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


		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			UInt_64 rc = arctx_mac_open(title, w, h)
			if (rc != 0)
			{
				Char_8 fail[] = "Cocoa window failed"
				Console.WriteLn(fail, 19)
				Return 1
			}
			SyncSize()
			g_running = 1
			g_dirty = 2
			Return 0
		}

		Void DrainKeys()
		{
			While (1)
			{
				UInt_64 sym = arctx_mac_take_key()
				if (sym == 0)
					Return
				UInt_64 utf = arctx_mac_key_utf()
				Xkb.Note(sym, utf)
				HandleKey(sym, utf)
			}
			Return
		}

		UInt_64 Pump()
		{
			if (g_running == 0)
				Return 0
			UInt_64 alive = arctx_mac_pump(0)
			if (alive == 0)
			{
				g_running = 0
				Return 0
			}
			SyncSize()
			DrainKeys()
			Return 1
		}

		UInt_64 PumpWait(UInt_32 timeoutMs)
		{
			if (g_running == 0)
				Return 0
			UInt_64 alive = arctx_mac_pump(timeoutMs)
			if (alive == 0)
			{
				g_running = 0
				Return 0
			}
			SyncSize()
			DrainKeys()
			Return 1
		}

		Void BeginFrame()
		{
			Return
		}

		Void Present()
		{
			arctx_mac_present()
			Return
		}

		Void PresentRegion(UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			arctx_mac_present()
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
			arctx_mac_minimize()
			Return
		}

		Void ToggleMaximize()
		{
			arctx_mac_toggle_max()
			g_dirty = 2
			Return
		}

		UInt_64 Maximized()
		{
			Return arctx_mac_maximized()
		}

		Void RequestClose()
		{
			g_running = 0
			Return
		}

		Void Close()
		{
			g_running = 0
			arctx_mac_close()
			g_pixels = 0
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
			Return arctx_mac_mouse_x()
		}

		UInt_64 MouseY()
		{
			Return arctx_mac_mouse_y()
		}

		UInt_64 MouseInside()
		{
			Return arctx_mac_mouse_inside()
		}

		UInt_64 MouseButtons()
		{
			Return arctx_mac_mouse_buttons()
		}

		UInt_64 TakeClick()
		{
			Return arctx_mac_take_click()
		}

		UInt_64 TakeDoubleClick()
		{
			Return arctx_mac_take_dbl()
		}

		UInt_64 TakeWheelDown()
		{
			Return arctx_mac_take_wd()
		}

		UInt_64 TakeWheelUp()
		{
			Return arctx_mac_take_wu()
		}

		UInt_64 TakeWheelRight()
		{
			Return arctx_mac_take_wr()
		}

		UInt_64 TakeWheelLeft()
		{
			Return arctx_mac_take_wl()
		}

		Void InjectClick(UInt_64 x, UInt_64 y)
		{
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
			Return 0
		}

		Void InjectKey(UInt_64 key)
		{
			HandleKey(key, key)
			Return
		}

		Void SetCursorKind(UInt_64 kind)
		{
			arctx_mac_set_cursor(kind)
			Return
		}
	}
}
