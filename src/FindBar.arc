/* Find/replace bar — selection + clipboard on both fields. */
#include "Libc.arc"
#include "Clipboard.arc"

Namespace ehs
{
	Namespace FindBar
	{
		UInt_64 CAP = 64
		UInt_64 HIST_MAX = 32
		UInt_64 g_open = 0
		/* 0 none, 1 find field, 2 replace field. */
		UInt_64 g_focus = 0
		UInt_64 g_expand = 0
		UInt_64 g_case = 0
		UInt_64 g_len = 0
		Char_8 g_text[64]
		UInt_64 g_cur = 0
		UInt_64 g_anc = 0
		UInt_64 g_rlen = 0
		Char_8 g_repl[64]
		UInt_64 g_rcur = 0
		UInt_64 g_ranc = 0
		/* Snapshots of both fields (find || replace per slot). */
		Char_8 g_h_find[2048]
		Char_8 g_h_repl[2048]
		UInt_64 g_h_len[32]
		UInt_64 g_h_cur[32]
		UInt_64 g_h_anc[32]
		UInt_64 g_h_rlen[32]
		UInt_64 g_h_rcur[32]
		UInt_64 g_h_ranc[32]
		UInt_64 g_h_focus[32]
		UInt_64 g_h_n = 0
		UInt_64 g_h_i = 0
		UInt_64 g_h_lock = 0

		Char_8 *HistFind(UInt_64 i)
		{
			Char_8 *base = g_h_find
			Return base + i * CAP
		}

		Char_8 *HistRepl(UInt_64 i)
		{
			Char_8 *base = g_h_repl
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
			g_repl[0] = 0
			g_rlen = 0
			g_rcur = 0
			g_ranc = 0
			ClearHistory()
			Return
		}

		Void Copy64(Char_8 *dst, Char_8 *src)
		{
			UInt_64 k = 0
			While (k < CAP)
			{
				dst[k] = src[k]
				++k
			}
			Return
		}

		Void SaveSlot(UInt_64 idx)
		{
			Copy64(HistFind(idx), g_text)
			Copy64(HistRepl(idx), g_repl)
			g_h_len[idx] = g_len
			g_h_cur[idx] = g_cur
			g_h_anc[idx] = g_anc
			g_h_rlen[idx] = g_rlen
			g_h_rcur[idx] = g_rcur
			g_h_ranc[idx] = g_ranc
			g_h_focus[idx] = g_focus
			Return
		}

		Void ApplySlot(UInt_64 idx)
		{
			Copy64(g_text, HistFind(idx))
			Copy64(g_repl, HistRepl(idx))
			g_len = g_h_len[idx]
			g_cur = g_h_cur[idx]
			g_anc = g_h_anc[idx]
			g_rlen = g_h_rlen[idx]
			g_rcur = g_h_rcur[idx]
			g_ranc = g_h_ranc[idx]
			UInt_64 foc = g_h_focus[idx]
			If (foc != 0)
				g_focus = foc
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
					Copy64(HistFind(j), HistFind(j + 1))
					Copy64(HistRepl(j), HistRepl(j + 1))
					g_h_len[j] = g_h_len[j + 1]
					g_h_cur[j] = g_h_cur[j + 1]
					g_h_anc[j] = g_h_anc[j + 1]
					g_h_rlen[j] = g_h_rlen[j + 1]
					g_h_rcur[j] = g_h_rcur[j + 1]
					g_h_ranc[j] = g_h_ranc[j + 1]
					g_h_focus[j] = g_h_focus[j + 1]
					++j
				}
				g_h_n = HIST_MAX - 1
				g_h_i = g_h_n
			}
			SaveSlot(g_h_n)
			g_h_n = g_h_n + 1
			g_h_i = g_h_n
			Return
		}

		Void Undo()
		{
			If (g_h_i == 0)
				Return
			If (g_h_i == g_h_n)
			{
				If (g_h_n < HIST_MAX)
				{
					SaveSlot(g_h_n)
					g_h_n = g_h_n + 1
				}
			}
			g_h_i = g_h_i - 1
			g_h_lock = 1
			ApplySlot(g_h_i)
			g_h_lock = 0
			Return
		}

		Void Redo()
		{
			If (g_h_i + 1 >= g_h_n)
				Return
			g_h_i = g_h_i + 1
			g_h_lock = 1
			ApplySlot(g_h_i)
			g_h_lock = 0
			Return
		}

		Void Focus()
		{
			g_open = 1
			g_focus = 1
			g_cur = g_len
			g_anc = g_len
			Return
		}

		Void FocusReplace()
		{
			g_open = 1
			g_expand = 1
			g_focus = 2
			g_rcur = g_rlen
			g_ranc = g_rlen
			Return
		}

		Void Blur()
		{
			g_focus = 0
			g_anc = g_cur
			g_ranc = g_rcur
			Return
		}

		Void Close()
		{
			g_open = 0
			g_focus = 0
			g_expand = 0
			Return
		}

		Void ToggleExpand()
		{
			If (g_expand != 0)
			{
				g_expand = 0
				If (g_focus == 2)
					g_focus = 1
			}
			Else
				g_expand = 1
			Return
		}

		UInt_64 IsOpen()
		{
			Return g_open
		}

		UInt_64 IsExpanded()
		{
			Return g_expand
		}

		UInt_64 Focused()
		{
			If (g_focus != 0)
				Return 1
			Return 0
		}

		UInt_64 FindFocused()
		{
			If (g_focus == 1)
				Return 1
			Return 0
		}

		UInt_64 ReplaceFocused()
		{
			If (g_focus == 2)
				Return 1
			Return 0
		}

		Char_8 *Text()
		{
			Return g_text
		}

		UInt_64 Len()
		{
			Return g_len
		}

		Char_8 *ReplaceText()
		{
			Return g_repl
		}

		UInt_64 ReplaceLen()
		{
			Return g_rlen
		}

		UInt_64 CaseSensitive()
		{
			Return g_case
		}

		Void ToggleCase()
		{
			If (g_case != 0)
				g_case = 0
			Else
				g_case = 1
			Return
		}

		UInt_64 Cursor()
		{
			If (g_focus == 2)
				Return g_rcur
			Return g_cur
		}

		UInt_64 HasSel()
		{
			If (g_focus == 2)
			{
				If (g_ranc != g_rcur)
					Return 1
				Return 0
			}
			If (g_anc != g_cur)
				Return 1
			Return 0
		}

		UInt_64 SelStart()
		{
			If (g_focus == 2)
			{
				If (g_ranc < g_rcur)
					Return g_ranc
				Return g_rcur
			}
			If (g_anc < g_cur)
				Return g_anc
			Return g_cur
		}

		UInt_64 SelEnd()
		{
			If (g_focus == 2)
			{
				If (g_ranc > g_rcur)
					Return g_ranc
				Return g_rcur
			}
			If (g_anc > g_cur)
				Return g_anc
			Return g_cur
		}

		Void SelectAll()
		{
			If (g_focus == 2)
			{
				g_ranc = 0
				g_rcur = g_rlen
				Return
			}
			g_anc = 0
			g_cur = g_len
			Return
		}

		Void SetCursor(UInt_64 pos)
		{
			If (g_focus == 2)
			{
				If (pos > g_rlen)
					pos = g_rlen
				g_rcur = pos
				g_ranc = pos
				Return
			}
			If (pos > g_len)
				pos = g_len
			g_cur = pos
			g_anc = pos
			Return
		}

		Void ExtendTo(UInt_64 pos)
		{
			If (g_focus == 2)
			{
				If (pos > g_rlen)
					pos = g_rlen
				g_rcur = pos
				Return
			}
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
			If (g_focus == 2)
			{
				UInt_64 a = SelStart()
				UInt_64 b = SelEnd()
				UInt_64 gap = b - a
				UInt_64 i = a
				While (b < g_rlen)
				{
					g_repl[i] = g_repl[b]
					++i
					++b
				}
				g_rlen = g_rlen - gap
				g_repl[g_rlen] = 0
				g_rcur = a
				g_ranc = a
				Return 1
			}
			UInt_64 a2 = SelStart()
			UInt_64 b2 = SelEnd()
			UInt_64 gap2 = b2 - a2
			UInt_64 j = a2
			While (b2 < g_len)
			{
				g_text[j] = g_text[b2]
				++j
				++b2
			}
			g_len = g_len - gap2
			g_text[g_len] = 0
			g_cur = a2
			g_anc = a2
			Return 1
		}

		Void MoveLeft(UInt_64 extend)
		{
			If (g_focus == 2)
			{
				If (extend == 0)
				{
					If (HasSel() != 0)
					{
						g_rcur = SelStart()
						g_ranc = g_rcur
						Return
					}
				}
				If (g_rcur > 0)
					g_rcur = g_rcur - 1
				If (extend == 0)
					g_ranc = g_rcur
				Return
			}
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
			If (g_focus == 2)
			{
				If (extend == 0)
				{
					If (HasSel() != 0)
					{
						g_rcur = SelEnd()
						g_ranc = g_rcur
						Return
					}
				}
				If (g_rcur < g_rlen)
					g_rcur = g_rcur + 1
				If (extend == 0)
					g_ranc = g_rcur
				Return
			}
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
			If (g_focus == 2)
			{
				If (g_rlen + 1 >= CAP)
					Return
				UInt_64 i = g_rlen
				While (i > g_rcur)
				{
					g_repl[i] = g_repl[i - 1]
					i = i - 1
				}
				g_repl[g_rcur] = ch
				g_rlen = g_rlen + 1
				g_rcur = g_rcur + 1
				g_ranc = g_rcur
				g_repl[g_rlen] = 0
				Return
			}
			If (g_len + 1 >= CAP)
				Return
			UInt_64 j = g_len
			While (j > g_cur)
			{
				g_text[j] = g_text[j - 1]
				j = j - 1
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
			If (g_focus == 2)
			{
				If (g_rcur == 0)
					Return
				PushHist()
				UInt_64 i = g_rcur - 1
				While (i + 1 < g_rlen)
				{
					g_repl[i] = g_repl[i + 1]
					++i
				}
				g_rlen = g_rlen - 1
				g_rcur = g_rcur - 1
				g_ranc = g_rcur
				g_repl[g_rlen] = 0
				Return
			}
			If (g_cur == 0)
				Return
			PushHist()
			UInt_64 j = g_cur - 1
			While (j + 1 < g_len)
			{
				g_text[j] = g_text[j + 1]
				++j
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
			If (g_focus == 2)
				ehs::Clipboard::Set(g_repl + a, n)
			Else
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
				InsertChar(ch)
				++i
			}
			g_h_lock = 0
			Return
		}
	}
}
