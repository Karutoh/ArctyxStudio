/* Watch-list identifier entry — selection + clipboard like FindBar. */
#include "Libc.arc"
#include "Clipboard.arc"

Namespace ehs
{
	Namespace WatchBar
	{
		UInt_64 CAP = 64
		UInt_64 HIST_MAX = 32
		UInt_64 g_focus = 0
		UInt_64 g_len = 0
		UInt_64 g_cur = 0
		UInt_64 g_anc = 0
		UInt_64 g_commit = 0
		Char_8 g_text[64]
		Char_8 g_h_text[2048]
		UInt_64 g_h_len[32]
		UInt_64 g_h_cur[32]
		UInt_64 g_h_anc[32]
		UInt_64 g_h_n = 0
		UInt_64 g_h_i = 0
		UInt_64 g_h_lock = 0

		Char_8 *HistSlot(UInt_64 i)
		{
			Char_8 *base = g_h_text
			Return base + i * CAP
		}

		Void ClearHistory()
		{
			g_h_n = 0
			g_h_i = 0
			Return
		}

		Void Clear()
		{
			g_text[0] = 0
			g_len = 0
			g_cur = 0
			g_anc = 0
			ClearHistory()
			Return
		}

		Void SetText(Char_8 *s)
		{
			Clear()
			If (s == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < CAP)
			{
				UInt_64 ch = s[i] & 255
				If (ch == 0)
					Break
				g_text[i] = ch
				++i
			}
			g_text[i] = 0
			g_len = i
			g_cur = i
			g_anc = i
			Return
		}

		Void CopySlot(Char_8 *dst, Char_8 *src)
		{
			UInt_64 k = 0
			While (k < CAP)
			{
				dst[k] = src[k]
				++k
			}
			Return
		}

		Void PushHist()
		{
			If (g_h_lock != 0)
				Return
			g_h_n = g_h_i
			If (g_h_n >= HIST_MAX)
			{
				UInt_64 j = 0
				While (j + 1 < HIST_MAX)
				{
					CopySlot(HistSlot(j), HistSlot(j + 1))
					g_h_len[j] = g_h_len[j + 1]
					g_h_cur[j] = g_h_cur[j + 1]
					g_h_anc[j] = g_h_anc[j + 1]
					++j
				}
				g_h_n = HIST_MAX - 1
				g_h_i = g_h_n
			}
			UInt_64 idx = g_h_n
			CopySlot(HistSlot(idx), g_text)
			g_h_len[idx] = g_len
			g_h_cur[idx] = g_cur
			g_h_anc[idx] = g_anc
			g_h_n = g_h_n + 1
			g_h_i = g_h_n
			Return
		}

		Void ApplyHist(UInt_64 idx)
		{
			CopySlot(g_text, HistSlot(idx))
			g_len = g_h_len[idx]
			g_cur = g_h_cur[idx]
			g_anc = g_h_anc[idx]
			Return
		}

		Void Undo()
		{
			If (g_h_i == 0)
				Return
			/* Snapshot current tip once so redo can restore it. */
			If (g_h_i == g_h_n)
			{
				If (g_h_n < HIST_MAX)
				{
					UInt_64 idx = g_h_n
					CopySlot(HistSlot(idx), g_text)
					g_h_len[idx] = g_len
					g_h_cur[idx] = g_cur
					g_h_anc[idx] = g_anc
					g_h_n = g_h_n + 1
				}
			}
			g_h_i = g_h_i - 1
			g_h_lock = 1
			ApplyHist(g_h_i)
			g_h_lock = 0
			Return
		}

		Void Redo()
		{
			If (g_h_i + 1 >= g_h_n)
				Return
			g_h_i = g_h_i + 1
			g_h_lock = 1
			ApplyHist(g_h_i)
			g_h_lock = 0
			Return
		}

		Void Focus()
		{
			g_focus = 1
			g_cur = g_len
			g_anc = g_len
			Return
		}

		Void Blur()
		{
			g_focus = 0
			g_anc = g_cur
			Return
		}

		UInt_64 Focused()
		{
			Return g_focus
		}

		Void RequestCommit()
		{
			g_commit = 1
			Return
		}

		UInt_64 TakeCommit()
		{
			UInt_64 c = g_commit
			g_commit = 0
			Return c
		}

		Char_8 *Text()
		{
			Return g_text
		}

		UInt_64 Len()
		{
			Return g_len
		}

		UInt_64 Cursor()
		{
			Return g_cur
		}

		UInt_64 HasSel()
		{
			If (g_anc != g_cur)
				Return 1
			Return 0
		}

		UInt_64 SelStart()
		{
			If (g_anc < g_cur)
				Return g_anc
			Return g_cur
		}

		UInt_64 SelEnd()
		{
			If (g_anc > g_cur)
				Return g_anc
			Return g_cur
		}

		Void ClearSel()
		{
			g_anc = g_cur
			Return
		}

		Void SelectAll()
		{
			g_anc = 0
			g_cur = g_len
			Return
		}

		Void SetCursor(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			g_cur = pos
			g_anc = pos
			Return
		}

		Void ExtendTo(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			g_cur = pos
			Return
		}

		UInt_64 DeleteSelection()
		{
			If (HasSel() == 0)
				Return 0
			PushHist()
			UInt_64 a = SelStart()
			UInt_64 b = SelEnd()
			UInt_64 gap = b - a
			UInt_64 i = a
			While (b < g_len)
			{
				g_text[i] = g_text[b]
				++i
				++b
			}
			g_len = g_len - gap
			g_text[g_len] = 0
			g_cur = a
			g_anc = a
			Return 1
		}

		Void MoveLeft(UInt_64 extend)
		{
			If (extend == 0)
			{
				If (HasSel() != 0)
				{
					g_cur = SelStart()
					g_anc = g_cur
					Return
				}
			}
			If (g_cur > 0)
				g_cur = g_cur - 1
			If (extend == 0)
				g_anc = g_cur
			Return
		}

		Void MoveRight(UInt_64 extend)
		{
			If (extend == 0)
			{
				If (HasSel() != 0)
				{
					g_cur = SelEnd()
					g_anc = g_cur
					Return
				}
			}
			If (g_cur < g_len)
				g_cur = g_cur + 1
			If (extend == 0)
				g_anc = g_cur
			Return
		}

		Void InsertChar(UInt_64 ch)
		{
			ch = ch & 255
			If (ch < 32)
				Return
			If (ch >= 127)
				Return
			If (HasSel() != 0)
				DeleteSelection()
			Else
				PushHist()
			If (g_len + 1 >= CAP)
				Return
			UInt_64 i = g_len
			While (i > g_cur)
			{
				g_text[i] = g_text[i - 1]
				i = i - 1
			}
			g_text[g_cur] = ch
			g_len = g_len + 1
			g_cur = g_cur + 1
			g_anc = g_cur
			g_text[g_len] = 0
			Return
		}

		Void Backspace()
		{
			If (HasSel() != 0)
			{
				DeleteSelection()
				Return
			}
			If (g_cur == 0)
				Return
			PushHist()
			UInt_64 i = g_cur - 1
			While (i + 1 < g_len)
			{
				g_text[i] = g_text[i + 1]
				++i
			}
			g_len = g_len - 1
			g_cur = g_cur - 1
			g_anc = g_cur
			g_text[g_len] = 0
			Return
		}

		Void Copy()
		{
			If (HasSel() == 0)
				Return
			UInt_64 a = SelStart()
			UInt_64 n = SelEnd() - a
			ehs::Clipboard::Set(g_text + a, n)
			Return
		}

		Void Cut()
		{
			If (HasSel() == 0)
				Return
			Copy()
			DeleteSelection()
			Return
		}

		Void Paste()
		{
			ehs::Clipboard::Pull()
			UInt_64 n = ehs::Clipboard::Len()
			If (n == 0)
				Return
			If (HasSel() != 0)
				DeleteSelection()
			Else
				PushHist()
			g_h_lock = 1
			Char_8 *src = ehs::Clipboard::Text()
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				If (ch < 32)
					Break
				If (ch >= 127)
					Break
				If (g_len + 1 >= CAP)
					Break
				InsertChar(ch)
				++i
			}
			g_h_lock = 0
			Return
		}
	}
}
