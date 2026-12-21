/* In-memory text buffer for the Studio editor. */
#include "Libc.arc"
#include "Clipboard.arc"

Namespace ehs
{
	Namespace Buffer
	{
		UInt_64 CAP = 262144
		UInt_64 PATH_CAP = 512
		/* Display columns per tab — matches C++ editors / native Studio. */
		UInt_64 TAB_STOP = 4
		UInt_64 g_data = 0
		UInt_64 g_len = 0
		UInt_64 g_cursor = 0
		/* Selection anchor; HasSel when anchor != cursor. */
		UInt_64 g_anchor = 0
		UInt_64 g_modified = 0
		UInt_64 g_scroll = 0
		/* Horizontal scroll in display columns. */
		UInt_64 g_hscroll = 0
		/* Visible text rows / cols — set by the editor each paint. */
		UInt_64 g_view_lines = 1
		UInt_64 g_view_cols = 1
		Char_8 g_path[512]
		UInt_64 g_ready = 0
		/* Undo/redo — edit records (old||new bytes in a malloc blob).
		   Static UInt_64[] only stores 1 byte per index in Arctyx codegen;
		   use heap + UInt_64* so stores are full 8-byte words (see Debugger). */
		UInt_64 HIST_MAX = 128
		UInt_64 HIST_BYTES = 1024
		UInt_64 g_h_pos_heap = 0
		UInt_64 g_h_old_heap = 0
		UInt_64 g_h_new_heap = 0
		UInt_64 g_h_blob_heap = 0
		UInt_64 g_h_cur_heap = 0
		UInt_64 g_h_n = 0
		UInt_64 g_h_i = 0
		UInt_64 g_h_lock = 0

		UInt_64 EnsureHistHeaps()
		{
			if (g_h_pos_heap == 0)
			{
				g_h_pos_heap = ehs::Libc::Malloc(HIST_BYTES)
				if (g_h_pos_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_pos_heap, 0, HIST_BYTES)
			}
			if (g_h_old_heap == 0)
			{
				g_h_old_heap = ehs::Libc::Malloc(HIST_BYTES)
				if (g_h_old_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_old_heap, 0, HIST_BYTES)
			}
			if (g_h_new_heap == 0)
			{
				g_h_new_heap = ehs::Libc::Malloc(HIST_BYTES)
				if (g_h_new_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_new_heap, 0, HIST_BYTES)
			}
			if (g_h_blob_heap == 0)
			{
				g_h_blob_heap = ehs::Libc::Malloc(HIST_BYTES)
				if (g_h_blob_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_blob_heap, 0, HIST_BYTES)
			}
			if (g_h_cur_heap == 0)
			{
				g_h_cur_heap = ehs::Libc::Malloc(HIST_BYTES)
				if (g_h_cur_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_cur_heap, 0, HIST_BYTES)
			}
			Return 0
		}

		UInt_64 HistPos(UInt_64 i)
		{
			UInt_64 *p = (UInt_64 *)g_h_pos_heap
			Return p[i]
		}

		Void SetHistPos(UInt_64 i, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)g_h_pos_heap
			p[i] = v
			Return
		}

		UInt_64 HistOld(UInt_64 i)
		{
			UInt_64 *p = (UInt_64 *)g_h_old_heap
			Return p[i]
		}

		Void SetHistOld(UInt_64 i, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)g_h_old_heap
			p[i] = v
			Return
		}

		UInt_64 HistNew(UInt_64 i)
		{
			UInt_64 *p = (UInt_64 *)g_h_new_heap
			Return p[i]
		}

		Void SetHistNew(UInt_64 i, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)g_h_new_heap
			p[i] = v
			Return
		}

		UInt_64 HistBlob(UInt_64 i)
		{
			UInt_64 *p = (UInt_64 *)g_h_blob_heap
			Return p[i]
		}

		Void SetHistBlob(UInt_64 i, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)g_h_blob_heap
			p[i] = v
			Return
		}

		UInt_64 HistCur(UInt_64 i)
		{
			UInt_64 *p = (UInt_64 *)g_h_cur_heap
			Return p[i]
		}

		Void SetHistCur(UInt_64 i, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)g_h_cur_heap
			p[i] = v
			Return
		}

		UInt_64 TabAdvance(UInt_64 col)
		{
			UInt_64 m = col
			While (m >= TAB_STOP)
				m = m - TAB_STOP
			Return TAB_STOP - m
		}

		Void SetViewLines(UInt_64 n)
		{
			if (n == 0)
				n = 1
			g_view_lines = n
			Return
		}

		UInt_64 ViewLines()
		{
			Return g_view_lines
		}

		Void SetViewCols(UInt_64 n)
		{
			if (n == 0)
				n = 1
			g_view_cols = n
			Return
		}

		UInt_64 ViewCols()
		{
			Return g_view_cols
		}

		/* Longest display-column width (tabs expanded). */
		UInt_64 MaxCols()
		{
			if (g_data == 0)
				Return 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			UInt_64 col = 0
			UInt_64 maxc = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
				{
					if (col > maxc)
						maxc = col
					col = 0
				}
				elif (ch == 9)
					col = col + TabAdvance(col)
				else
					col = col + 1
				++i
			}
			if (col > maxc)
				maxc = col
			if (maxc == 0)
				maxc = 1
			Return maxc
		}

		UInt_64 MaxVScroll()
		{
			UInt_64 lines = LineCount()
			if (lines > g_view_lines)
				Return lines - g_view_lines
			Return 0
		}

		UInt_64 MaxHScroll()
		{
			UInt_64 cols = MaxCols()
			if (cols > g_view_cols)
				Return cols - g_view_cols
			Return 0
		}

		Void ClampScroll()
		{
			UInt_64 maxScroll = MaxVScroll()
			if (g_scroll > maxScroll)
				g_scroll = maxScroll
			UInt_64 maxH = MaxHScroll()
			if (g_hscroll > maxH)
				g_hscroll = maxH
			Return
		}

		/* Positive down = later lines; up = earlier. Does not chase the caret. */
		Void ScrollBy(UInt_64 down, UInt_64 up)
		{
			if (down != 0)
				g_scroll = g_scroll + down
			if (up != 0)
			{
				if (g_scroll > up)
					g_scroll = g_scroll - up
				else
					g_scroll = 0
			}
			ClampScroll()
			Return
		}

		Void ScrollHBy(UInt_64 right, UInt_64 left)
		{
			if (right != 0)
				g_hscroll = g_hscroll + right
			if (left != 0)
			{
				if (g_hscroll > left)
					g_hscroll = g_hscroll - left
				else
					g_hscroll = 0
			}
			ClampScroll()
			Return
		}

		Void SetHScroll(UInt_64 s)
		{
			g_hscroll = s
			ClampScroll()
			Return
		}

		/* After caret motion only — never from wheel/paint. */
		Void EnsureCursorVisible()
		{
			UInt_64 curLine = CursorLine()
			UInt_64 top = 0
			if (curLine > 0)
				top = curLine - 1
			if (top < g_scroll)
				g_scroll = top
			if (curLine > g_scroll + g_view_lines)
				g_scroll = curLine - g_view_lines
			UInt_64 col = ColAt(g_cursor)
			if (col < g_hscroll)
				g_hscroll = col
			if (col >= g_hscroll + g_view_cols)
			{
				if (col + 1 > g_view_cols)
					g_hscroll = col + 1 - g_view_cols
				else
					g_hscroll = 0
			}
			ClampScroll()
			Return
		}

		UInt_64 Init()
		{
			if (g_ready != 0)
				Return 0
			g_data = ehs::Libc::Malloc(CAP)
			if (g_data == 0)
				Return 1
			ehs::Libc::Memset(g_data, 0, CAP)
			g_len = 0
			g_cursor = 0
			g_anchor = 0
			g_modified = 0
			g_scroll = 0
			g_hscroll = 0
			g_path[0] = 0
			if (EnsureHistHeaps() != 0)
				Return 1
			g_h_n = 0
			g_h_i = 0
			g_ready = 1
			Return 0
		}

		UInt_64 Data()
		{
			Return g_data
		}

		UInt_64 Len()
		{
			Return g_len
		}

		UInt_64 Cursor()
		{
			Return g_cursor
		}

		UInt_64 Anchor()
		{
			Return g_anchor
		}

		UInt_64 HasSel()
		{
			if (g_anchor != g_cursor)
				Return 1
			Return 0
		}

		UInt_64 SelStart()
		{
			if (g_anchor < g_cursor)
				Return g_anchor
			Return g_cursor
		}

		UInt_64 SelEnd()
		{
			if (g_anchor > g_cursor)
				Return g_anchor
			Return g_cursor
		}

		Void ClearSel()
		{
			g_anchor = g_cursor
			Return
		}

		Void SelectAll()
		{
			g_anchor = 0
			g_cursor = g_len
			EnsureCursorVisible()
			Return
		}

		UInt_64 BlobSep(UInt_64 ch)
		{
			ch = ch & 255
			if (ch == 32)
				Return 1
			if (ch == 9)
				Return 1
			if (ch == 10)
				Return 1
			if (ch == 13)
				Return 1
			if (ch == 46)
				Return 1
			if (ch == 44)
				Return 1
			/* Encapsulators: () [] {} <> "" '' */
			if (ch == 40)
				Return 1
			if (ch == 41)
				Return 1
			if (ch == 91)
				Return 1
			if (ch == 93)
				Return 1
			if (ch == 123)
				Return 1
			if (ch == 125)
				Return 1
			if (ch == 60)
				Return 1
			if (ch == 62)
				Return 1
			if (ch == 34)
				Return 1
			if (ch == 39)
				Return 1
			/* Operators: = + - * / % ! & | ^ ~ : */
			if (ch == 61)
				Return 1
			if (ch == 43)
				Return 1
			if (ch == 45)
				Return 1
			if (ch == 42)
				Return 1
			if (ch == 47)
				Return 1
			if (ch == 37)
				Return 1
			if (ch == 33)
				Return 1
			if (ch == 38)
				Return 1
			if (ch == 124)
				Return 1
			if (ch == 94)
				Return 1
			if (ch == 126)
				Return 1
			if (ch == 58)
				Return 1
			Return 0
		}

		/* 1 when index sits on either byte of a two-character separator. */
		UInt_64 PairSepAt(Char_8 *p, UInt_64 i, UInt_64 a, UInt_64 b)
		{
			if (p == 0)
				Return 0
			if (i >= g_len)
				Return 0
			UInt_64 ch = p[i]
			ch = ch & 255
			if (ch == a)
			{
				UInt_64 n = i + 1
				if (n < g_len)
				{
					UInt_64 nx = p[n]
					nx = nx & 255
					if (nx == b)
						Return 1
				}
			}
			if (ch == b)
			{
				if (i > 0)
				{
					UInt_64 prev = p[i - 1]
					prev = prev & 255
					if (prev == a)
						Return 1
				}
			}
			Return 0
		}

		UInt_64 TwoCharOpAt(Char_8 *p, UInt_64 i)
		{
			if (PairSepAt(p, i, 43, 43) != 0)
				Return 1
			if (PairSepAt(p, i, 45, 45) != 0)
				Return 1
			if (PairSepAt(p, i, 45, 62) != 0)
				Return 1
			if (PairSepAt(p, i, 60, 61) != 0)
				Return 1
			if (PairSepAt(p, i, 62, 61) != 0)
				Return 1
			if (PairSepAt(p, i, 61, 61) != 0)
				Return 1
			if (PairSepAt(p, i, 33, 61) != 0)
				Return 1
			if (PairSepAt(p, i, 38, 38) != 0)
				Return 1
			if (PairSepAt(p, i, 124, 124) != 0)
				Return 1
			if (PairSepAt(p, i, 60, 60) != 0)
				Return 1
			if (PairSepAt(p, i, 62, 62) != 0)
				Return 1
			if (PairSepAt(p, i, 58, 58) != 0)
				Return 1
			Return 0
		}

		/* Start index of the two-character operator covering i, or i when none. */
		UInt_64 TwoCharOpStart(Char_8 *p, UInt_64 i)
		{
			if (i > 0)
			{
				if (TwoCharOpAt(p, i - 1) != 0)
				{
					if (TwoCharOpAt(p, i) != 0)
						Return i - 1
				}
			}
			Return i
		}

		/* 1 when index sits on either byte of a `->` separator. */
		UInt_64 ArrowSepAt(Char_8 *p, UInt_64 i)
		{
			Return PairSepAt(p, i, 45, 62)
		}

		/* 1 when index sits on either byte of a `::` separator. */
		UInt_64 ColonSepAt(Char_8 *p, UInt_64 i)
		{
			Return PairSepAt(p, i, 58, 58)
		}

		UInt_64 BlobBoundAt(Char_8 *p, UInt_64 i)
		{
			if (i >= g_len)
				Return 1
			UInt_64 ch = p[i]
			if (BlobSep(ch) != 0)
				Return 1
			if (ArrowSepAt(p, i) != 0)
				Return 1
			if (ColonSepAt(p, i) != 0)
				Return 1
			Return 0
		}

		/* Select the blob around pos. Spaces, tabs, newlines, encapsulators, and operators split blobs. */
		Void SelectBlob(UInt_64 pos)
		{
			if (g_data == 0)
				Return
			if (g_len == 0)
			{
				g_cursor = 0
				g_anchor = 0
				Return
			}
			if (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 at = pos
			if (at >= g_len)
				at = g_len - 1
			UInt_64 seed = p[at]
			seed = seed & 255
			UInt_64 lo = at
			UInt_64 hi = at + 1
			if (BlobBoundAt(p, at) != 0)
			{
				if (seed != 10)
				{
					if (seed != 13)
					{
						if (TwoCharOpAt(p, at) != 0)
						{
							lo = TwoCharOpStart(p, at)
							hi = lo + 2
							if (hi > g_len)
								hi = g_len
						}
						elif (seed == 32)
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								if (left != 32)
								{
									if (left != 9)
										Break
								}
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								if (right != 32)
								{
									if (right != 9)
										Break
								}
								hi = hi + 1
							}
						}
						elif (seed == 9)
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								if (left != 32)
								{
									if (left != 9)
										Break
								}
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								if (right != 32)
								{
									if (right != 9)
										Break
								}
								hi = hi + 1
							}
						}
						else
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								if (left != seed)
									Break
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								if (right != seed)
									Break
								hi = hi + 1
							}
						}
					}
				}
			}
			else
			{
				While (lo > 0)
				{
					if (BlobBoundAt(p, lo - 1) != 0)
						Break
					lo = lo - 1
				}
				While (hi < g_len)
				{
					if (BlobBoundAt(p, hi) != 0)
						Break
					hi = hi + 1
				}
			}
			g_anchor = lo
			g_cursor = hi
			EnsureCursorVisible()
			Return
		}

		/* Delete the selection if any; returns 1 if something was removed. */
		UInt_64 DeleteSelection()
		{
			if (HasSel() == 0)
				Return 0
			UInt_64 a = SelStart()
			UInt_64 b = SelEnd()
			UInt_64 n = b - a
			if (Replace(a, n, 0, 0) != 0)
				Return 0
			g_cursor = a
			g_anchor = a
			EnsureCursorVisible()
			Return 1
		}

		Void Copy()
		{
			if (HasSel() == 0)
				Return
			UInt_64 a = SelStart()
			UInt_64 n = SelEnd() - a
			Char_8 *p = (Char_8 *)g_data
			ehs::Clipboard::Set(p + a, n)
			Return
		}

		Void Cut()
		{
			if (HasSel() == 0)
				Return
			Copy()
			DeleteSelection()
			Return
		}

		Void Paste()
		{
			ehs::Clipboard::Pull()
			UInt_64 n = ehs::Clipboard::Len()
			if (n == 0)
				Return
			Char_8 *src = ehs::Clipboard::Text()
			if (HasSel() != 0)
			{
				UInt_64 a = SelStart()
				UInt_64 sn = SelEnd() - a
				if (Replace(a, sn, src, n) != 0)
					Return
				g_cursor = a + n
				g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			if (Replace(g_cursor, 0, src, n) != 0)
				Return
			g_cursor = g_cursor + n
			g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		UInt_64 Modified()
		{
			Return g_modified
		}

		UInt_64 Scroll()
		{
			Return g_scroll
		}

		Void SetScroll(UInt_64 s)
		{
			g_scroll = s
			ClampScroll()
			Return
		}

		UInt_64 HScroll()
		{
			Return g_hscroll
		}

		Char_8 *Path()
		{
			Return g_path
		}

		Void HistFreeAt(UInt_64 i)
		{
			if (i >= HIST_MAX)
				Return
			if (g_h_blob_heap == 0)
				Return
			UInt_64 b = HistBlob(i)
			if (b != 0)
			{
				ehs::Libc::Free(b)
				SetHistBlob(i, 0)
			}
			Return
		}

		Void ClearHistory()
		{
			UInt_64 i = 0
			While (i < g_h_n)
			{
				HistFreeAt(i)
				++i
			}
			g_h_n = 0
			g_h_i = 0
			Return
		}

		Void Clear()
		{
			if (g_data == 0)
				Return
			ehs::Libc::Memset(g_data, 0, CAP)
			g_len = 0
			g_cursor = 0
			g_anchor = 0
			g_modified = 0
			g_scroll = 0
			g_hscroll = 0
			ClearHistory()
			Return
		}

		/* Drop redo entries at/after g_h_i. */
		Void HistTruncateRedo()
		{
			UInt_64 i = g_h_i
			While (i < g_h_n)
			{
				HistFreeAt(i)
				++i
			}
			g_h_n = g_h_i
			Return
		}

		/* Record a Replace for undo. Returns 0 on success.
		   Blob layout: old bytes || new bytes. textAddr is a raw pointer. */
		UInt_64 HistPush(UInt_64 pos, UInt_64 oldLen, UInt_64 textAddr, UInt_64 tlen)
		{
			if (g_h_lock != 0)
				Return 0
			if (EnsureHistHeaps() != 0)
				Return 1
			HistTruncateRedo()
			if (g_h_n >= HIST_MAX)
			{
				/* Drop oldest. */
				HistFreeAt(0)
				UInt_64 j = 0
				While (j + 1 < g_h_n)
				{
					SetHistPos(j, HistPos(j + 1))
					SetHistOld(j, HistOld(j + 1))
					SetHistNew(j, HistNew(j + 1))
					SetHistBlob(j, HistBlob(j + 1))
					SetHistCur(j, HistCur(j + 1))
					++j
				}
				g_h_n = g_h_n - 1
				if (g_h_i != 0)
					g_h_i = g_h_i - 1
			}
			UInt_64 idx = g_h_n
			UInt_64 blobLen = oldLen + tlen
			UInt_64 blob = 0
			if (blobLen != 0)
			{
				blob = ehs::Libc::Malloc(blobLen)
				if (blob == 0)
					Return 1
				if (oldLen != 0)
					ehs::Libc::Memcpy(blob, g_data + pos, oldLen)
				if (tlen != 0)
				{
					if (textAddr != 0)
						ehs::Libc::Memcpy(blob + oldLen, textAddr, tlen)
				}
			}
			SetHistPos(idx, pos)
			SetHistOld(idx, oldLen)
			SetHistNew(idx, tlen)
			SetHistBlob(idx, blob)
			SetHistCur(idx, g_cursor)
			g_h_n = g_h_n + 1
			g_h_i = g_h_n
			Return 0
		}

		Void Undo()
		{
			if (g_h_i == 0)
				Return
			if (g_h_blob_heap == 0)
				Return
			g_h_i = g_h_i - 1
			UInt_64 idx = g_h_i
			UInt_64 pos = HistPos(idx)
			UInt_64 oldLen = HistOld(idx)
			UInt_64 newLen = HistNew(idx)
			UInt_64 baddr = HistBlob(idx)
			g_h_lock = 1
			if (Replace(pos, newLen, (Char_8 *)baddr, oldLen) == 0)
			{
				g_cursor = HistCur(idx)
				if (g_cursor > g_len)
					g_cursor = g_len
				g_anchor = g_cursor
				EnsureCursorVisible()
			}
			g_h_lock = 0
			Return
		}

		Void Redo()
		{
			if (g_h_i >= g_h_n)
				Return
			if (g_h_blob_heap == 0)
				Return
			UInt_64 idx = g_h_i
			UInt_64 pos = HistPos(idx)
			UInt_64 oldLen = HistOld(idx)
			UInt_64 newLen = HistNew(idx)
			UInt_64 baddr = HistBlob(idx)
			UInt_64 naddr = baddr
			if (baddr != 0)
				naddr = baddr + oldLen
			g_h_lock = 1
			if (Replace(pos, oldLen, (Char_8 *)naddr, newLen) == 0)
			{
				g_cursor = pos + newLen
				g_anchor = g_cursor
				EnsureCursorVisible()
				g_h_i = g_h_i + 1
			}
			g_h_lock = 0
			Return
		}

		Void SetPath(Char_8 *path)
		{
			if (path == 0)
			{
				g_path[0] = 0
				Return
			}
			UInt_64 i = 0
			While (i + 1 < PATH_CAP)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				g_path[i] = ch
				if (ch == 0)
					Return
				++i
			}
			g_path[PATH_CAP - 1] = 0
			Return
		}

		UInt_64 Save()
		{
			if (g_path[0] == 0)
				Return 1
			UInt_64 flags = ehs::Libc::O_WRONLY
			flags = flags + ehs::Libc::O_CREAT
			flags = flags + ehs::Libc::O_TRUNC
			UInt_64 fd = ehs::Libc::OpenFile(g_path, flags, 420)
			if (fd > 9223372036854775807)
				Return 1
			UInt_64 n = write(fd, g_data, g_len)
			close(fd)
			if (n != g_len)
				Return 1
			g_modified = 0
			Return 0
		}

		UInt_64 Replace(UInt_64 pos, UInt_64 oldLen, Char_8 *text, UInt_64 tlen)
		{
			if (g_data == 0)
				Return 1
			if (pos > g_len)
				Return 1
			if (pos + oldLen > g_len)
				oldLen = g_len - pos
			UInt_64 newLen = g_len - oldLen
			newLen = newLen + tlen
			if (newLen >= CAP)
				Return 1
			if (g_h_lock == 0)
			{
				if (HistPush(pos, oldLen, (UInt_64)text, tlen) != 0)
					Return 1
			}
			UInt_64 tail = g_len - pos
			tail = tail - oldLen
			UInt_64 dst = g_data + pos + tlen
			UInt_64 src = g_data + pos + oldLen
			if (tail != 0)
				memmove(dst, src, tail)
			if (tlen != 0 && text != 0)
				memcpy(g_data + pos, text, tlen)
			g_len = newLen
			Char_8 *p = (Char_8 *)g_data
			p[g_len] = 0
			g_modified = 1
			if (g_path[0] != 0)
				Save()
			Return 0
		}

		Void InsertChar(UInt_64 ch)
		{
			ch = ch & 255
			if (ch < 32)
			{
				if (ch != 10)
				{
					if (ch != 9)
						Return
				}
			}
			Char_8 tmp[2]
			tmp[0] = ch
			tmp[1] = 0
			if (HasSel() != 0)
			{
				UInt_64 a = SelStart()
				UInt_64 n = SelEnd() - a
				if (Replace(a, n, tmp, 1) == 0)
				{
					g_cursor = a + 1
					g_anchor = g_cursor
					EnsureCursorVisible()
				}
				Return
			}
			if (Replace(g_cursor, 0, tmp, 1) == 0)
			{
				g_cursor = g_cursor + 1
				g_anchor = g_cursor
				EnsureCursorVisible()
			}
			Return
		}

		/* Newline plus the current line indent; extra tab after '{'. */
		Void InsertNewline()
		{
			if (g_data == 0)
				Return
			if (HasSel() != 0)
				DeleteSelection()
			if (g_data == 0)
				Return
			Char_8 *p = (Char_8 *)g_data
			UInt_64 start = LineStart(g_cursor)
			UInt_64 baseLen = 0
			UInt_64 i = start
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
					Break
				if (ch != 32)
				{
					if (ch != 9)
						Break
				}
				++baseLen
				++i
			}
			UInt_64 extra = 0
			UInt_64 j = g_cursor
			While (j > start)
			{
				j = j - 1
				UInt_64 prev = p[j]
				prev = prev & 255
				if (prev != 32)
				{
					if (prev != 9)
					{
						if (prev == 123)
							extra = 1
						Break
					}
				}
			}
			UInt_64 closeBrace = 0
			UInt_64 k = g_cursor
			While (k < g_len)
			{
				UInt_64 nxt = p[k]
				nxt = nxt & 255
				if (nxt == 10)
					Break
				if (nxt != 32)
				{
					if (nxt != 9)
					{
						if (nxt == 125)
							closeBrace = 1
						Break
					}
				}
				++k
			}
			if (baseLen > 200)
				baseLen = 200
			Char_8 tmp[256]
			UInt_64 tlen = 0
			tmp[tlen] = 10
			++tlen
			i = 0
			While (i < baseLen)
			{
				tmp[tlen] = p[start + i]
				++tlen
				++i
			}
			if (extra != 0)
			{
				tmp[tlen] = 9
				++tlen
			}
			UInt_64 caretOff = tlen
			if (extra != 0)
			{
				if (closeBrace != 0)
				{
					tmp[tlen] = 10
					++tlen
					i = 0
					While (i < baseLen)
					{
						tmp[tlen] = p[start + i]
						++tlen
						++i
					}
				}
			}
			tmp[tlen] = 0
			UInt_64 at = g_cursor
			if (Replace(at, 0, tmp, tlen) == 0)
			{
				g_cursor = at + caretOff
				g_anchor = g_cursor
				EnsureCursorVisible()
			}
			Return
		}

		Void Backspace()
		{
			if (HasSel() != 0)
			{
				DeleteSelection()
				Return
			}
			if (g_cursor == 0)
				Return
			UInt_64 pos = g_cursor - 1
			if (Replace(pos, 1, 0, 0) == 0)
			{
				g_cursor = pos
				g_anchor = pos
				EnsureCursorVisible()
			}
			Return
		}

		Void DeleteForward()
		{
			if (HasSel() != 0)
			{
				DeleteSelection()
				Return
			}
			if (g_cursor >= g_len)
				Return
			Replace(g_cursor, 1, 0, 0)
			g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		/* extend=1 keeps the selection anchor (Shift+arrow). */
		Void MoveLeft(UInt_64 extend)
		{
			if (extend == 0)
			{
				if (HasSel() != 0)
				{
					g_cursor = SelStart()
					g_anchor = g_cursor
					EnsureCursorVisible()
					Return
				}
			}
			if (g_cursor > 0)
				g_cursor = g_cursor - 1
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveRight(UInt_64 extend)
		{
			if (extend == 0)
			{
				if (HasSel() != 0)
				{
					g_cursor = SelEnd()
					g_anchor = g_cursor
					EnsureCursorVisible()
					Return
				}
			}
			if (g_cursor < g_len)
				g_cursor = g_cursor + 1
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		UInt_64 LineStart(UInt_64 pos)
		{
			if (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			While (pos > 0)
			{
				UInt_64 ch = p[pos - 1]
				ch = ch & 255
				if (ch == 10)
					Return pos
				pos = pos - 1
			}
			Return 0
		}

		UInt_64 LineEnd(UInt_64 pos)
		{
			if (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			While (pos < g_len)
			{
				UInt_64 ch = p[pos]
				ch = ch & 255
				if (ch == 10)
					Return pos
				pos = pos + 1
			}
			Return g_len
		}

		Void MoveHome(UInt_64 extend)
		{
			g_cursor = LineStart(g_cursor)
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveEnd(UInt_64 extend)
		{
			g_cursor = LineEnd(g_cursor)
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		/* Display column (tabs expand to TAB_STOP). */
		UInt_64 ColAt(UInt_64 pos)
		{
			UInt_64 start = LineStart(pos)
			if (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 col = 0
			UInt_64 i = start
			While (i < pos)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 9)
					col = col + TabAdvance(col)
				else
					col = col + 1
				++i
			}
			Return col
		}

		/* Byte offset on a line for a display column. */
		UInt_64 PosAtCol(UInt_64 lineStart, UInt_64 col)
		{
			if (lineStart > g_len)
				Return g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = lineStart
			UInt_64 c = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
					Break
				if (c >= col)
					Return i
				if (ch == 9)
					c = c + TabAdvance(c)
				else
					c = c + 1
				++i
			}
			Return i
		}

		Void MoveUp(UInt_64 extend)
		{
			UInt_64 col = ColAt(g_cursor)
			UInt_64 start = LineStart(g_cursor)
			if (start == 0)
			{
				g_cursor = 0
				if (extend == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			UInt_64 prevEnd = start - 1
			UInt_64 prevStart = LineStart(prevEnd)
			g_cursor = PosAtCol(prevStart, col)
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveDown(UInt_64 extend)
		{
			UInt_64 col = ColAt(g_cursor)
			UInt_64 end = LineEnd(g_cursor)
			if (end >= g_len)
			{
				g_cursor = g_len
				if (extend == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			UInt_64 nextStart = end + 1
			g_cursor = PosAtCol(nextStart, col)
			if (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		UInt_64 LineCount()
		{
			UInt_64 n = 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
					n = n + 1
				++i
			}
			if (g_len == 0)
				Return 1
			Return n
		}

		/* 1 if the buffer ends with a newline (real trailing empty line). */
		UInt_64 EndsWithNewline()
		{
			if (g_len == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_data
			UInt_64 ch = p[g_len - 1]
			ch = ch & 255
			if (ch == 10)
				Return 1
			Return 0
		}

		UInt_64 CursorLine()
		{
			UInt_64 n = 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (i < g_cursor)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
					n = n + 1
				++i
			}
			Return n
		}

		/* Collapse selection to pos. */
		Void SetCursor(UInt_64 pos)
		{
			if (pos > g_len)
				pos = g_len
			g_cursor = pos
			g_anchor = pos
			EnsureCursorVisible()
			Return
		}

		/* Move caret to pos without moving the selection anchor. */
		Void ExtendTo(UInt_64 pos)
		{
			if (pos > g_len)
				pos = g_len
			g_cursor = pos
			EnsureCursorVisible()
			Return
		}

		/* 1-based line → byte offset of line start. */
		UInt_64 OffsetOfLine(UInt_64 lineNo)
		{
			if (lineNo <= 1)
				Return 0
			UInt_64 n = 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
				{
					n = n + 1
					if (n == lineNo)
						Return i + 1
				}
				++i
			}
			Return g_len
		}

		/* Fill dest with one line starting at byte offset; returns next offset (past newline) or ~0. */
		UInt_64 CopyLine(UInt_64 offset, Char_8 *dest, UInt_64 destCap)
		{
			if (offset >= g_len)
			{
				if (destCap != 0)
					dest[0] = 0
				Return 18446744073709551615
			}
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (offset < g_len)
			{
				UInt_64 ch = p[offset]
				ch = ch & 255
				if (ch == 10)
				{
					if (i < destCap)
						dest[i] = 0
					Return offset + 1
				}
				if (i + 1 < destCap)
				{
					dest[i] = ch
					++i
				}
				++offset
			}
			if (i < destCap)
				dest[i] = 0
			Return g_len
		}

		UInt_64 Load(Char_8 *path)
		{
			if (Init() != 0)
				Return 1
			UInt_64 fd = ehs::Libc::OpenFile(path, ehs::Libc::O_RDONLY, 0)
			if (fd > 9223372036854775807)
				Return 1
			UInt_64 n = read(fd, g_data, CAP - 1)
			close(fd)
			if (n > CAP)
				Return 1
			g_len = n
			Char_8 *p = (Char_8 *)g_data
			p[g_len] = 0
			g_cursor = 0
			g_anchor = 0
			g_scroll = 0
			g_hscroll = 0
			g_modified = 0
			ClearHistory()
			SetPath(path)
			Return 0
		}

		/* Fold ASCII A–Z → a–z for case-insensitive find. */
		UInt_64 FoldAscii(UInt_64 ch)
		{
			ch = ch & 255
			if (ch >= 65)
			{
				if (ch <= 90)
					ch = ch + 32
			}
			Return ch
		}

		/* 1 if needle matches at pos (caseSens: 1 = exact, 0 = ignore case). */
		UInt_64 MatchAt(UInt_64 pos, Char_8 *needle, UInt_64 nlen, UInt_64 caseSens)
		{
			if (caseSens != 0)
			{
				UInt_64 exact = strncmp(g_data + pos, needle, nlen)
				if (exact == 0)
					Return 1
				Return 0
			}
			Char_8 *hay = (Char_8 *)g_data
			UInt_64 k = 0
			While (k < nlen)
			{
				UInt_64 a = hay[pos + k]
				a = a & 255
				UInt_64 b = needle[k]
				b = b & 255
				UInt_64 fa = FoldAscii(a)
				UInt_64 fb = FoldAscii(b)
				if (fa != fb)
					Return 0
				++k
			}
			Return 1
		}

		UInt_64 FindNext(Char_8 *needle, UInt_64 caseSens)
		{
			if (needle == 0)
				Return 18446744073709551615
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			if (nlen == 0)
				Return 18446744073709551615
			if (nlen > g_len)
				Return 18446744073709551615
			UInt_64 start = g_cursor
			if (start + nlen <= g_len)
			{
				if (MatchAt(start, needle, nlen, caseSens) != 0)
					start = start + 1
			}
			if (start >= g_len)
				start = 0
			UInt_64 i = start
			While (i + nlen <= g_len)
			{
				if (MatchAt(i, needle, nlen, caseSens) != 0)
				{
					/* Caret at match start (ReplaceNext); select span for visibility. */
					g_cursor = i
					g_anchor = i + nlen
					EnsureCursorVisible()
					Return i
				}
				++i
			}
			i = 0
			While (i < start)
			{
				if (i + nlen > g_len)
					Break
				if (MatchAt(i, needle, nlen, caseSens) != 0)
				{
					g_cursor = i
					g_anchor = i + nlen
					EnsureCursorVisible()
					Return i
				}
				++i
			}
			Return 18446744073709551615
		}

		/* Replace current/next match; advances to the following match. */
		UInt_64 ReplaceNext(Char_8 *needle, Char_8 *repl, UInt_64 caseSens)
		{
			if (needle == 0)
				Return 18446744073709551615
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			if (nlen == 0)
				Return 18446744073709551615
			UInt_64 rlen = 0
			if (repl != 0)
				rlen = ehs::Libc::StrLen(repl)
			if (MatchAt(g_cursor, needle, nlen, caseSens) == 0)
			{
				UInt_64 found = FindNext(needle, caseSens)
				if (found == 18446744073709551615)
					Return found
			}
			if (Replace(g_cursor, nlen, repl, rlen) != 0)
				Return 18446744073709551615
			g_cursor = g_cursor + rlen
			EnsureCursorVisible()
			FindNext(needle, caseSens)
			Return g_cursor
		}

		/* Replace every match from the start of the buffer. */
		UInt_64 ReplaceAll(Char_8 *needle, Char_8 *repl, UInt_64 caseSens)
		{
			if (needle == 0)
				Return 0
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			if (nlen == 0)
				Return 0
			UInt_64 rlen = 0
			if (repl != 0)
				rlen = ehs::Libc::StrLen(repl)
			UInt_64 count = 0
			UInt_64 pos = 0
			While (pos + nlen <= g_len)
			{
				if (MatchAt(pos, needle, nlen, caseSens) != 0)
				{
					if (Replace(pos, nlen, repl, rlen) != 0)
						Break
					pos = pos + rlen
					count = count + 1
					/* Empty needle already rejected; avoid zero-width loops. */
					if (nlen == 0)
						pos = pos + 1
				}
				else
					pos = pos + 1
			}
			if (count != 0)
			{
				g_cursor = pos
				if (g_cursor > g_len)
					g_cursor = g_len
				EnsureCursorVisible()
			}
			Return count
		}
	}
}
