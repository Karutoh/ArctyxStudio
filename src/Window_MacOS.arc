/* Cocoa software-framebuffer window. */
#include "../../../CLionProjects/Arctyx/std/Console.arc"
#include "Libc.arc"
#include "Cocoa.arc"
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
			UInt_64 w = ehs::Cocoa::Width()
			UInt_64 h = ehs::Cocoa::Height()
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
			g_pixels = ehs::Cocoa::Pixels()
			Return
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


		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			UInt_64 ow = w
			UInt_64 oh = h
			if (ehs::Setup::HasWindow() != 0)
			{
				ow = ehs::Setup::WindowWidth()
				oh = ehs::Setup::WindowHeight()
				if (ow < 640)
					ow = 640
				if (oh < 400)
					oh = 400
			}
			else
			{
				UInt_64 dw = ehs::Cocoa::ScreenW()
				UInt_64 dh = ehs::Cocoa::ScreenH()
				if (dw != 0)
				{
					if (dh != 0)
					{
						ow = dw * 3 / 4
						oh = dh * 3 / 4
						if (ow < 640)
							ow = 640
						if (oh < 400)
							oh = 400
						if (ow > dw)
							ow = dw
						if (oh > dh)
							oh = dh
					}
				}
			}
			UInt_64 rc = ehs::Cocoa::Open(title, ow, oh)
			if (rc != 0)
			{
				Char_8 fail[] = "Cocoa window failed"
				ehs::Console::WriteLn(fail, 19)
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
				UInt_64 sym = ehs::Cocoa::TakeKey()
				if (sym == 0)
					Return
				UInt_64 utf = ehs::Cocoa::KeyUtf()
				ehs::Xkb::Note(sym, utf)
				HandleKey(sym, utf)
			}
			Return
		}

		UInt_64 Pump()
		{
			if (g_running == 0)
				Return 0
			UInt_64 alive = ehs::Cocoa::Pump(0)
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
			UInt_64 alive = ehs::Cocoa::Pump(timeoutMs)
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
			ehs::Cocoa::Present()
			Return
		}

		Void PresentRegion(UInt_64 x, UInt_64 y, UInt_64 w, UInt_64 h)
		{
			ehs::Cocoa::Present()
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
			ehs::Cocoa::Minimize()
			Return
		}

		Void ToggleMaximize()
		{
			ehs::Cocoa::ToggleMax()
			g_dirty = 2
			Return
		}

		UInt_64 Maximized()
		{
			Return ehs::Cocoa::Maximized()
		}

		Void RequestClose()
		{
			g_running = 0
			Return
		}

		Void Close()
		{
			g_running = 0
			UInt_64 maxed = ehs::Cocoa::Maximized()
			ehs::Setup::SetWindow(maxed, g_width, g_height, g_width, g_height, 0, 0)
			ehs::Cocoa::Close()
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
			Return ehs::Cocoa::MouseX()
		}

		UInt_64 MouseY()
		{
			Return ehs::Cocoa::MouseY()
		}

		UInt_64 MouseInside()
		{
			Return ehs::Cocoa::MouseInside()
		}

		UInt_64 MouseButtons()
		{
			Return ehs::Cocoa::MouseButtons()
		}

		UInt_64 TakeClick()
		{
			Return ehs::Cocoa::TakeClick()
		}

		UInt_64 TakeDoubleClick()
		{
			Return ehs::Cocoa::TakeDbl()
		}

		UInt_64 TakeWheelDown()
		{
			Return ehs::Cocoa::TakeWd()
		}

		UInt_64 TakeWheelUp()
		{
			Return ehs::Cocoa::TakeWu()
		}

		UInt_64 TakeWheelRight()
		{
			Return ehs::Cocoa::TakeWr()
		}

		UInt_64 TakeWheelLeft()
		{
			Return ehs::Cocoa::TakeWl()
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
			ehs::Cocoa::SetCursor(kind)
			Return
		}
	}
}
