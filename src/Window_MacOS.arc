/* Cocoa software-framebuffer window. */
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

		Void SyncSize()
		{
			UInt_64 w = ehs::Cocoa::Width()
			UInt_64 h = ehs::Cocoa::Height()
			If (w != g_width)
			{
				g_width = w
				g_dirty = 2
			}
			If (h != g_height)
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

			Return
		}


		UInt_64 Open(Char_8 *title, UInt_32 w, UInt_32 h)
		{
			UInt_64 ow = w
			UInt_64 oh = h
			If (ehs::Setup::HasWindow() != 0)
			{
				ow = ehs::Setup::WindowWidth()
				oh = ehs::Setup::WindowHeight()
				If (ow < 640)
					ow = 640
				If (oh < 400)
					oh = 400
			}
			Else
			{
				UInt_64 dw = ehs::Cocoa::ScreenW()
				UInt_64 dh = ehs::Cocoa::ScreenH()
				If (dw != 0)
				{
					If (dh != 0)
					{
						ow = dw * 3 / 4
						oh = dh * 3 / 4
						If (ow < 640)
							ow = 640
						If (oh < 400)
							oh = 400
						If (ow > dw)
							ow = dw
						If (oh > dh)
							oh = dh
					}
				}
			}
			UInt_64 rc = ehs::Cocoa::Open(title, ow, oh)
			If (rc != 0)
			{
				Console::WriteLn("Cocoa window failed")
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
				If (sym == 0)
					Return
				UInt_64 utf = ehs::Cocoa::KeyUtf()
				ehs::Xkb::Note(sym, utf)
				HandleKey(sym, utf)
			}
			Return
		}

		UInt_64 Pump()
		{
			If (g_running == 0)
				Return 0
			UInt_64 alive = ehs::Cocoa::Pump(0)
			If (alive == 0)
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
			If (g_running == 0)
				Return 0
			UInt_64 alive = ehs::Cocoa::Pump(timeoutMs)
			If (alive == 0)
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

		UInt_64 TakeRightClick()
		{
			Return ehs::Cocoa::TakeRightClick()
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
