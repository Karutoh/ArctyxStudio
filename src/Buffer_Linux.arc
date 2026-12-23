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
		Str_8 g_path
		UInt_64 g_ready = 0
		/* Last disk snapshot while waiting for an external write to settle. */
		UInt_64 g_disk = 0
		UInt_64 g_pend = 0
		UInt_64 g_pend_len = 0
		UInt_64 g_pend_on = 0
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
			If (g_h_pos_heap == 0)
			{
				g_h_pos_heap = ehs::Libc::Malloc(HIST_BYTES)
				If (g_h_pos_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_pos_heap, 0, HIST_BYTES)
			}
			If (g_h_old_heap == 0)
			{
				g_h_old_heap = ehs::Libc::Malloc(HIST_BYTES)
				If (g_h_old_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_old_heap, 0, HIST_BYTES)
			}
			If (g_h_new_heap == 0)
			{
				g_h_new_heap = ehs::Libc::Malloc(HIST_BYTES)
				If (g_h_new_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_new_heap, 0, HIST_BYTES)
			}
			If (g_h_blob_heap == 0)
			{
				g_h_blob_heap = ehs::Libc::Malloc(HIST_BYTES)
				If (g_h_blob_heap == 0)
					Return 1
				ehs::Libc::Memset(g_h_blob_heap, 0, HIST_BYTES)
			}
			If (g_h_cur_heap == 0)
			{
				g_h_cur_heap = ehs::Libc::Malloc(HIST_BYTES)
				If (g_h_cur_heap == 0)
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
			If (n == 0)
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
			If (n == 0)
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
			If (g_data == 0)
				Return 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			UInt_64 col = 0
			UInt_64 maxc = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
				{
					If (col > maxc)
						maxc = col
					col = 0
				}
				Elif (ch == 9)
					col = col + TabAdvance(col)
				Else
					col = col + 1
				++i
			}
			If (col > maxc)
				maxc = col
			If (maxc == 0)
				maxc = 1
			Return maxc
		}

		UInt_64 MaxVScroll()
		{
			UInt_64 lines = LineCount()
			If (lines > g_view_lines)
				Return lines - g_view_lines
			Return 0
		}

		UInt_64 MaxHScroll()
		{
			UInt_64 cols = MaxCols()
			If (cols > g_view_cols)
				Return cols - g_view_cols
			Return 0
		}

		Void ClampScroll()
		{
			UInt_64 maxScroll = MaxVScroll()
			If (g_scroll > maxScroll)
				g_scroll = maxScroll
			UInt_64 maxH = MaxHScroll()
			If (g_hscroll > maxH)
				g_hscroll = maxH
			Return
		}

		/* Positive down = later lines; up = earlier. Does not chase the caret. */
		Void ScrollBy(UInt_64 down, UInt_64 up)
		{
			If (down != 0)
				g_scroll = g_scroll + down
			If (up != 0)
			{
				If (g_scroll > up)
					g_scroll = g_scroll - up
				Else
					g_scroll = 0
			}
			ClampScroll()
			Return
		}

		Void ScrollHBy(UInt_64 right, UInt_64 left)
		{
			If (right != 0)
				g_hscroll = g_hscroll + right
			If (left != 0)
			{
				If (g_hscroll > left)
					g_hscroll = g_hscroll - left
				Else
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
			If (curLine > 0)
				top = curLine - 1
			If (top < g_scroll)
				g_scroll = top
			If (curLine > g_scroll + g_view_lines)
				g_scroll = curLine - g_view_lines
			UInt_64 col = ColAt(g_cursor)
			If (col < g_hscroll)
				g_hscroll = col
			If (col >= g_hscroll + g_view_cols)
			{
				If (col + 1 > g_view_cols)
					g_hscroll = col + 1 - g_view_cols
				Else
					g_hscroll = 0
			}
			ClampScroll()
			Return
		}

		UInt_64 Init()
		{
			If (g_ready != 0)
				Return 0
			g_data = ehs::Libc::Malloc(CAP)
			If (g_data == 0)
				Return 1
			ehs::Libc::Memset(g_data, 0, CAP)
			g_len = 0
			g_cursor = 0
			g_anchor = 0
			g_modified = 0
			g_scroll = 0
			g_hscroll = 0
			g_path = ""
			If (EnsureHistHeaps() != 0)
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
			If (g_anchor != g_cursor)
				Return 1
			Return 0
		}

		UInt_64 SelStart()
		{
			If (g_anchor < g_cursor)
				Return g_anchor
			Return g_cursor
		}

		UInt_64 SelEnd()
		{
			If (g_anchor > g_cursor)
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

		UInt_64 SelSpansLines()
		{
			If (HasSel() == 0)
				Return 0
			If (g_data == 0)
				Return 0
			UInt_64 a = SelStart()
			UInt_64 b = SelEnd()
			Char_8 *p = (Char_8 *)g_data
			While (a < b)
			{
				UInt_64 ch = p[a]
				ch = ch & 255
				If (ch == 10)
					Return 1
				a = a + 1
			}
			Return 0
		}

		UInt_64 SelBlockLast()
		{
			If (HasSel() == 0)
				Return g_cursor
			UInt_64 b = SelEnd()
			If (b > SelStart())
			{
				If (b > 0)
				{
					Char_8 *p = (Char_8 *)g_data
					UInt_64 ch = p[b - 1]
					ch = ch & 255
					If (ch == 10)
						b = b - 1
				}
			}
			Return b
		}

		UInt_64 UnindentWidth(UInt_64 lineStart)
		{
			If (g_data == 0)
				Return 0
			If (lineStart >= g_len)
				Return 0
			Char_8 *p = (Char_8 *)g_data
			UInt_64 ch = p[lineStart]
			ch = ch & 255
			If (ch == 9)
				Return 1
			UInt_64 n = 0
			While (n < TAB_STOP)
			{
				If (lineStart + n >= g_len)
					Break
				UInt_64 sp = p[lineStart + n]
				sp = sp & 255
				If (sp != 32)
					Break
				n = n + 1
			}
			Return n
		}

		UInt_64 ShiftAfterIndent(UInt_64 pos, UInt_64 start, UInt_64 lastStart)
		{
			If (pos < start)
				Return pos
			UInt_64 added = 0
			UInt_64 line = start
			While (line <= lastStart)
			{
				If (line <= pos)
					added = added + 1
				UInt_64 le = LineEnd(line)
				If (le >= g_len)
					Break
				line = le + 1
			}
			Return pos + added
		}

		UInt_64 ShiftAfterUnindent(UInt_64 pos, UInt_64 start, UInt_64 lastStart)
		{
			If (pos < start)
				Return pos
			UInt_64 line = start
			While (line <= lastStart)
			{
				UInt_64 width = UnindentWidth(line)
				If (pos > line)
				{
					If (pos < line + width)
						pos = line
					Else
						pos = pos - width
				}
				UInt_64 le = LineEnd(line)
				If (le >= g_len)
					Break
				line = le + 1
			}
			Return pos
		}

		Void IndentLines()
		{
			If (g_data == 0)
				Return
			UInt_64 hadSel = HasSel()
			UInt_64 oldA = g_anchor
			UInt_64 oldC = g_cursor
			UInt_64 first = g_cursor
			If (hadSel != 0)
				first = SelStart()
			UInt_64 last = SelBlockLast()
			UInt_64 start = LineStart(first)
			UInt_64 lastStart = LineStart(last)
			UInt_64 blockEnd = LineEnd(last)
			UInt_64 oldLen = blockEnd - start
			UInt_64 nLines = 0
			UInt_64 line = start
			While (line <= lastStart)
			{
				nLines = nLines + 1
				UInt_64 le = LineEnd(line)
				If (le >= g_len)
					Break
				line = le + 1
			}
			UInt_64 newLen = oldLen + nLines
			UInt_64 buf = ehs::Libc::Malloc(newLen + 1)
			If (buf == 0)
				Return
			Char_8 *src = (Char_8 *)g_data
			Char_8 *dst = (Char_8 *)buf
			UInt_64 si = start
			UInt_64 di = 0
			UInt_64 atLine = 1
			While (si < blockEnd)
			{
				If (atLine != 0)
				{
					dst[di] = 9
					di = di + 1
					atLine = 0
				}
				UInt_64 ch = src[si]
				ch = ch & 255
				dst[di] = ch
				di = di + 1
				si = si + 1
				If (ch == 10)
					atLine = 1
			}
			If (atLine != 0)
			{
				If (blockEnd == start)
				{
					dst[di] = 9
					di = di + 1
				}
				Elif (blockEnd > start)
				{
					UInt_64 prev = src[blockEnd - 1]
					prev = prev & 255
					If (prev == 10)
					{
						dst[di] = 9
						di = di + 1
					}
				}
			}
			dst[di] = 0
			UInt_64 newA = ShiftAfterIndent(oldA, start, lastStart)
			UInt_64 newC = ShiftAfterIndent(oldC, start, lastStart)
			If (Replace(start, oldLen, dst, di) == 0)
			{
				g_anchor = newA
				g_cursor = newC
				If (hadSel == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
			}
			ehs::Libc::Free(buf)
			Return
		}

		Void UnindentLines()
		{
			If (g_data == 0)
				Return
			UInt_64 hadSel = HasSel()
			UInt_64 oldA = g_anchor
			UInt_64 oldC = g_cursor
			UInt_64 first = g_cursor
			If (hadSel != 0)
				first = SelStart()
			UInt_64 last = SelBlockLast()
			UInt_64 start = LineStart(first)
			UInt_64 lastStart = LineStart(last)
			UInt_64 blockEnd = LineEnd(last)
			UInt_64 oldLen = blockEnd - start
			UInt_64 removed = 0
			UInt_64 line = start
			While (line <= lastStart)
			{
				removed = removed + UnindentWidth(line)
				UInt_64 le = LineEnd(line)
				If (le >= g_len)
					Break
				line = le + 1
			}
			If (removed == 0)
				Return
			UInt_64 newLen = oldLen - removed
			UInt_64 buf = ehs::Libc::Malloc(newLen + 1)
			If (buf == 0)
				Return
			Char_8 *src = (Char_8 *)g_data
			Char_8 *dst = (Char_8 *)buf
			UInt_64 si = start
			UInt_64 di = 0
			line = start
			While (line <= lastStart)
			{
				UInt_64 width = UnindentWidth(line)
				UInt_64 le = LineEnd(line)
				si = line + width
				While (si < le)
				{
					dst[di] = src[si]
					di = di + 1
					si = si + 1
				}
				If (le < blockEnd)
				{
					dst[di] = 10
					di = di + 1
				}
				If (le >= g_len)
					Break
				line = le + 1
			}
			dst[di] = 0
			UInt_64 newA = ShiftAfterUnindent(oldA, start, lastStart)
			UInt_64 newC = ShiftAfterUnindent(oldC, start, lastStart)
			If (Replace(start, oldLen, dst, di) == 0)
			{
				g_anchor = newA
				g_cursor = newC
				If (hadSel == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
			}
			ehs::Libc::Free(buf)
			Return
		}

		UInt_64 BlobSep(UInt_64 ch)
		{
			ch = ch & 255
			If (ch == 32)
				Return 1
			If (ch == 9)
				Return 1
			If (ch == 10)
				Return 1
			If (ch == 13)
				Return 1
			If (ch == 46)
				Return 1
			If (ch == 44)
				Return 1
			/* Encapsulators: () [] {} <> "" '' */
			If (ch == 40)
				Return 1
			If (ch == 41)
				Return 1
			If (ch == 91)
				Return 1
			If (ch == 93)
				Return 1
			If (ch == 123)
				Return 1
			If (ch == 125)
				Return 1
			If (ch == 60)
				Return 1
			If (ch == 62)
				Return 1
			If (ch == 34)
				Return 1
			If (ch == 39)
				Return 1
			/* Operators: = + - * / % ! & | ^ ~ : */
			If (ch == 61)
				Return 1
			If (ch == 43)
				Return 1
			If (ch == 45)
				Return 1
			If (ch == 42)
				Return 1
			If (ch == 47)
				Return 1
			If (ch == 37)
				Return 1
			If (ch == 33)
				Return 1
			If (ch == 38)
				Return 1
			If (ch == 124)
				Return 1
			If (ch == 94)
				Return 1
			If (ch == 126)
				Return 1
			If (ch == 58)
				Return 1
			Return 0
		}

		/* 1 when index sits on either byte of a two-character separator. */
		UInt_64 PairSepAt(Char_8 *p, UInt_64 i, UInt_64 a, UInt_64 b)
		{
			If (p == 0)
				Return 0
			If (i >= g_len)
				Return 0
			UInt_64 ch = p[i]
			ch = ch & 255
			If (ch == a)
			{
				UInt_64 n = i + 1
				If (n < g_len)
				{
					UInt_64 nx = p[n]
					nx = nx & 255
					If (nx == b)
						Return 1
				}
			}
			If (ch == b)
			{
				If (i > 0)
				{
					UInt_64 prev = p[i - 1]
					prev = prev & 255
					If (prev == a)
						Return 1
				}
			}
			Return 0
		}

		UInt_64 TwoCharOpAt(Char_8 *p, UInt_64 i)
		{
			If (PairSepAt(p, i, 43, 43) != 0)
				Return 1
			If (PairSepAt(p, i, 45, 45) != 0)
				Return 1
			If (PairSepAt(p, i, 45, 62) != 0)
				Return 1
			If (PairSepAt(p, i, 60, 61) != 0)
				Return 1
			If (PairSepAt(p, i, 62, 61) != 0)
				Return 1
			If (PairSepAt(p, i, 61, 61) != 0)
				Return 1
			If (PairSepAt(p, i, 33, 61) != 0)
				Return 1
			If (PairSepAt(p, i, 38, 38) != 0)
				Return 1
			If (PairSepAt(p, i, 124, 124) != 0)
				Return 1
			If (PairSepAt(p, i, 60, 60) != 0)
				Return 1
			If (PairSepAt(p, i, 62, 62) != 0)
				Return 1
			If (PairSepAt(p, i, 58, 58) != 0)
				Return 1
			Return 0
		}

		/* Start index of the two-character operator covering i, or i when none. */
		UInt_64 TwoCharOpStart(Char_8 *p, UInt_64 i)
		{
			If (i > 0)
			{
				If (TwoCharOpAt(p, i - 1) != 0)
				{
					If (TwoCharOpAt(p, i) != 0)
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
			If (i >= g_len)
				Return 1
			UInt_64 ch = p[i]
			If (BlobSep(ch) != 0)
				Return 1
			If (ArrowSepAt(p, i) != 0)
				Return 1
			If (ColonSepAt(p, i) != 0)
				Return 1
			Return 0
		}

		/* Select the blob around pos. Spaces, tabs, newlines, encapsulators, and operators split blobs. */
		Void SelectBlob(UInt_64 pos)
		{
			If (g_data == 0)
				Return
			If (g_len == 0)
			{
				g_cursor = 0
				g_anchor = 0
				Return
			}
			If (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 at = pos
			If (at >= g_len)
				at = g_len - 1
			UInt_64 seed = p[at]
			seed = seed & 255
			UInt_64 lo = at
			UInt_64 hi = at + 1
			If (BlobBoundAt(p, at) != 0)
			{
				If (seed != 10)
				{
					If (seed != 13)
					{
						If (TwoCharOpAt(p, at) != 0)
						{
							lo = TwoCharOpStart(p, at)
							hi = lo + 2
							If (hi > g_len)
								hi = g_len
						}
						Elif (seed == 32)
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								If (left != 32)
								{
									If (left != 9)
										Break
								}
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								If (right != 32)
								{
									If (right != 9)
										Break
								}
								hi = hi + 1
							}
						}
						Elif (seed == 9)
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								If (left != 32)
								{
									If (left != 9)
										Break
								}
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								If (right != 32)
								{
									If (right != 9)
										Break
								}
								hi = hi + 1
							}
						}
						Else
						{
							While (lo > 0)
							{
								UInt_64 left = p[lo - 1]
								left = left & 255
								If (left != seed)
									Break
								lo = lo - 1
							}
							While (hi < g_len)
							{
								UInt_64 right = p[hi]
								right = right & 255
								If (right != seed)
									Break
								hi = hi + 1
							}
						}
					}
				}
			}
			Else
			{
				While (lo > 0)
				{
					If (BlobBoundAt(p, lo - 1) != 0)
						Break
					lo = lo - 1
				}
				While (hi < g_len)
				{
					If (BlobBoundAt(p, hi) != 0)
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
			If (HasSel() == 0)
				Return 0
			UInt_64 a = SelStart()
			UInt_64 b = SelEnd()
			UInt_64 n = b - a
			If (Replace(a, n, 0, 0) != 0)
				Return 0
			g_cursor = a
			g_anchor = a
			EnsureCursorVisible()
			Return 1
		}

		Void Copy()
		{
			If (HasSel() == 0)
				Return
			UInt_64 a = SelStart()
			UInt_64 n = SelEnd() - a
			Char_8 *p = (Char_8 *)g_data
			ehs::Clipboard::Set(p + a, n)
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
			Char_8 *src = ehs::Clipboard::Text()
			If (HasSel() != 0)
			{
				UInt_64 a = SelStart()
				UInt_64 sn = SelEnd() - a
				If (Replace(a, sn, src, n) != 0)
					Return
				g_cursor = a + n
				g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			If (Replace(g_cursor, 0, src, n) != 0)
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
			Char_8 *p = g_path
			Return p
		}

		Void HistFreeAt(UInt_64 i)
		{
			If (i >= HIST_MAX)
				Return
			If (g_h_blob_heap == 0)
				Return
			UInt_64 b = HistBlob(i)
			If (b != 0)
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
			If (g_data == 0)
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
			If (g_h_lock != 0)
				Return 0
			If (EnsureHistHeaps() != 0)
				Return 1
			HistTruncateRedo()
			If (g_h_n >= HIST_MAX)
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
				If (g_h_i != 0)
					g_h_i = g_h_i - 1
			}
			UInt_64 idx = g_h_n
			UInt_64 blobLen = oldLen + tlen
			UInt_64 blob = 0
			If (blobLen != 0)
			{
				blob = ehs::Libc::Malloc(blobLen)
				If (blob == 0)
					Return 1
				If (oldLen != 0)
					ehs::Libc::Memcpy(blob, g_data + pos, oldLen)
				If (tlen != 0)
				{
					If (textAddr != 0)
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
			If (g_h_i == 0)
				Return
			If (g_h_blob_heap == 0)
				Return
			g_h_i = g_h_i - 1
			UInt_64 idx = g_h_i
			UInt_64 pos = HistPos(idx)
			UInt_64 oldLen = HistOld(idx)
			UInt_64 newLen = HistNew(idx)
			UInt_64 baddr = HistBlob(idx)
			g_h_lock = 1
			If (Replace(pos, newLen, (Char_8 *)baddr, oldLen) == 0)
			{
				g_cursor = HistCur(idx)
				If (g_cursor > g_len)
					g_cursor = g_len
				g_anchor = g_cursor
				EnsureCursorVisible()
			}
			g_h_lock = 0
			Return
		}

		Void Redo()
		{
			If (g_h_i >= g_h_n)
				Return
			If (g_h_blob_heap == 0)
				Return
			UInt_64 idx = g_h_i
			UInt_64 pos = HistPos(idx)
			UInt_64 oldLen = HistOld(idx)
			UInt_64 newLen = HistNew(idx)
			UInt_64 baddr = HistBlob(idx)
			UInt_64 naddr = baddr
			If (baddr != 0)
				naddr = baddr + oldLen
			g_h_lock = 1
			If (Replace(pos, oldLen, (Char_8 *)naddr, newLen) == 0)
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
			If (path == 0)
			{
				g_path = ""
				Return
			}
			g_path = path
			Return
		}

		UInt_64 Save()
		{
			If (g_path.Len() == 0)
				Return 1
			UInt_64 flags = ehs::Libc::O_WRONLY
			flags = flags + ehs::Libc::O_CREAT
			flags = flags + ehs::Libc::O_TRUNC
			Char_8 *pathp = g_path
			UInt_64 fd = ehs::Libc::OpenFile(pathp, flags, 420)
			If (fd > 9223372036854775807)
				Return 1
			UInt_64 n = write(fd, g_data, g_len)
			close(fd)
			If (n != g_len)
				Return 1
			g_modified = 0
			Return 0
		}

		UInt_64 Replace(UInt_64 pos, UInt_64 oldLen, Char_8 *text, UInt_64 tlen)
		{
			If (g_data == 0)
				Return 1
			If (pos > g_len)
				Return 1
			If (pos + oldLen > g_len)
				oldLen = g_len - pos
			UInt_64 newLen = g_len - oldLen
			newLen = newLen + tlen
			If (newLen >= CAP)
				Return 1
			If (g_h_lock == 0)
			{
				If (HistPush(pos, oldLen, (UInt_64)text, tlen) != 0)
					Return 1
			}
			UInt_64 tail = g_len - pos
			tail = tail - oldLen
			UInt_64 dst = g_data + pos + tlen
			UInt_64 src = g_data + pos + oldLen
			If (tail != 0)
				memmove(dst, src, tail)
			If (tlen != 0 && text != 0)
				memcpy(g_data + pos, text, tlen)
			g_len = newLen
			Char_8 *p = (Char_8 *)g_data
			p[g_len] = 0
			g_modified = 1
			If (g_path.Len() != 0)
				Save()
			Return 0
		}

		Void InsertChar(UInt_64 ch)
		{
			ch = ch & 255
			If (ch < 32)
			{
				If (ch != 10)
				{
					If (ch != 9)
						Return
				}
			}
			Char_8 tmp[2]
			tmp[0] = ch
			tmp[1] = 0
			If (HasSel() != 0)
			{
				UInt_64 a = SelStart()
				UInt_64 n = SelEnd() - a
				If (Replace(a, n, tmp, 1) == 0)
				{
					g_cursor = a + 1
					g_anchor = g_cursor
					EnsureCursorVisible()
				}
				Return
			}
			If (Replace(g_cursor, 0, tmp, 1) == 0)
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
			If (g_data == 0)
				Return
			If (HasSel() != 0)
				DeleteSelection()
			If (g_data == 0)
				Return
			Char_8 *p = (Char_8 *)g_data
			UInt_64 start = LineStart(g_cursor)
			UInt_64 baseLen = 0
			UInt_64 i = start
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
					Break
				If (ch != 32)
				{
					If (ch != 9)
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
				If (prev != 32)
				{
					If (prev != 9)
					{
						If (prev == 123)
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
				If (nxt == 10)
					Break
				If (nxt != 32)
				{
					If (nxt != 9)
					{
						If (nxt == 125)
							closeBrace = 1
						Break
					}
				}
				++k
			}
			If (baseLen > 200)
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
			If (extra != 0)
			{
				tmp[tlen] = 9
				++tlen
			}
			UInt_64 caretOff = tlen
			If (extra != 0)
			{
				If (closeBrace != 0)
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
			If (Replace(at, 0, tmp, tlen) == 0)
			{
				g_cursor = at + caretOff
				g_anchor = g_cursor
				EnsureCursorVisible()
			}
			Return
		}

		Void Backspace()
		{
			If (HasSel() != 0)
			{
				DeleteSelection()
				Return
			}
			If (g_cursor == 0)
				Return
			UInt_64 pos = g_cursor - 1
			If (Replace(pos, 1, 0, 0) == 0)
			{
				g_cursor = pos
				g_anchor = pos
				EnsureCursorVisible()
			}
			Return
		}

		Void DeleteForward()
		{
			If (HasSel() != 0)
			{
				DeleteSelection()
				Return
			}
			If (g_cursor >= g_len)
				Return
			Replace(g_cursor, 1, 0, 0)
			g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		/* extend=1 keeps the selection anchor (Shift+arrow). */
		Void MoveLeft(UInt_64 extend)
		{
			If (extend == 0)
			{
				If (HasSel() != 0)
				{
					g_cursor = SelStart()
					g_anchor = g_cursor
					EnsureCursorVisible()
					Return
				}
			}
			If (g_cursor > 0)
				g_cursor = g_cursor - 1
			If (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveRight(UInt_64 extend)
		{
			If (extend == 0)
			{
				If (HasSel() != 0)
				{
					g_cursor = SelEnd()
					g_anchor = g_cursor
					EnsureCursorVisible()
					Return
				}
			}
			If (g_cursor < g_len)
				g_cursor = g_cursor + 1
			If (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		UInt_64 LineStart(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			While (pos > 0)
			{
				UInt_64 ch = p[pos - 1]
				ch = ch & 255
				If (ch == 10)
					Return pos
				pos = pos - 1
			}
			Return 0
		}

		UInt_64 LineEnd(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			While (pos < g_len)
			{
				UInt_64 ch = p[pos]
				ch = ch & 255
				If (ch == 10)
					Return pos
				pos = pos + 1
			}
			Return g_len
		}

		Void MoveHome(UInt_64 extend)
		{
			g_cursor = LineStart(g_cursor)
			If (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveEnd(UInt_64 extend)
		{
			g_cursor = LineEnd(g_cursor)
			If (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		/* Display column (tabs expand to TAB_STOP). */
		UInt_64 ColAt(UInt_64 pos)
		{
			UInt_64 start = LineStart(pos)
			If (pos > g_len)
				pos = g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 col = 0
			UInt_64 i = start
			While (i < pos)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 9)
					col = col + TabAdvance(col)
				Else
					col = col + 1
				++i
			}
			Return col
		}

		/* Byte offset on a line for a display column. */
		UInt_64 PosAtCol(UInt_64 lineStart, UInt_64 col)
		{
			If (lineStart > g_len)
				Return g_len
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = lineStart
			UInt_64 c = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
					Break
				If (c >= col)
					Return i
				If (ch == 9)
					c = c + TabAdvance(c)
				Else
					c = c + 1
				++i
			}
			Return i
		}

		Void MoveUp(UInt_64 extend)
		{
			UInt_64 col = ColAt(g_cursor)
			UInt_64 start = LineStart(g_cursor)
			If (start == 0)
			{
				g_cursor = 0
				If (extend == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			UInt_64 prevEnd = start - 1
			UInt_64 prevStart = LineStart(prevEnd)
			g_cursor = PosAtCol(prevStart, col)
			If (extend == 0)
				g_anchor = g_cursor
			EnsureCursorVisible()
			Return
		}

		Void MoveDown(UInt_64 extend)
		{
			UInt_64 col = ColAt(g_cursor)
			UInt_64 end = LineEnd(g_cursor)
			If (end >= g_len)
			{
				g_cursor = g_len
				If (extend == 0)
					g_anchor = g_cursor
				EnsureCursorVisible()
				Return
			}
			UInt_64 nextStart = end + 1
			g_cursor = PosAtCol(nextStart, col)
			If (extend == 0)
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
				If (ch == 10)
					n = n + 1
				++i
			}
			If (g_len == 0)
				Return 1
			Return n
		}

		/* 1 if the buffer ends with a newline (real trailing empty line). */
		UInt_64 EndsWithNewline()
		{
			If (g_len == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_data
			UInt_64 ch = p[g_len - 1]
			ch = ch & 255
			If (ch == 10)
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
				If (ch == 10)
					n = n + 1
				++i
			}
			Return n
		}

		/* Collapse selection to pos. */
		Void SetCursor(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			g_cursor = pos
			g_anchor = pos
			EnsureCursorVisible()
			Return
		}

		/* Move caret to pos without moving the selection anchor. */
		Void ExtendTo(UInt_64 pos)
		{
			If (pos > g_len)
				pos = g_len
			g_cursor = pos
			EnsureCursorVisible()
			Return
		}

		/* 1-based line → byte offset of line start. */
		UInt_64 OffsetOfLine(UInt_64 lineNo)
		{
			If (lineNo <= 1)
				Return 0
			UInt_64 n = 1
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
				{
					n = n + 1
					If (n == lineNo)
						Return i + 1
				}
				++i
			}
			Return g_len
		}

		/* Fill dest with one line starting at byte offset; returns next offset (past newline) or ~0. */
		UInt_64 CopyLine(UInt_64 offset, Char_8 *dest, UInt_64 destCap)
		{
			If (offset >= g_len)
			{
				If (destCap != 0)
					dest[0] = 0
				Return 18446744073709551615
			}
			Char_8 *p = (Char_8 *)g_data
			UInt_64 i = 0
			While (offset < g_len)
			{
				UInt_64 ch = p[offset]
				ch = ch & 255
				If (ch == 10)
				{
					If (i < destCap)
						dest[i] = 0
					Return offset + 1
				}
				If (ch == 13)
				{
					++offset
					Continue
				}
				If (i + 1 < destCap)
				{
					dest[i] = ch
					++i
				}
				++offset
			}
			If (i < destCap)
				dest[i] = 0
			Return g_len
		}

			/* Drop CR so Windows CRLF files do not show a trailing space on each line. */
			UInt_64 StripCR(UInt_64 buf, UInt_64 n)
			{
				Char_8 *p = (Char_8 *)buf
				UInt_64 r = 0
				UInt_64 w = 0
				While (r < n)
				{
					UInt_64 ch = p[r]
					ch = ch & 255
					If (ch != 13)
					{
						p[w] = ch
						++w
					}
					++r
				}
				p[w] = 0
				Return w
			}

			UInt_64 Load(Char_8 *path)
		{
			If (Init() != 0)
				Return 1
			UInt_64 fd = ehs::Libc::OpenFile(path, ehs::Libc::O_RDONLY, 0)
			If (fd > 9223372036854775807)
				Return 1
			UInt_64 n = read(fd, g_data, CAP - 1)
			close(fd)
			If (n > CAP)
				Return 1
			n = StripCR(g_data, n)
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
			g_pend_on = 0
			g_pend_len = 0
			Return 0
		}

		UInt_64 EnsureDiskBufs()
		{
			If (g_disk == 0)
			{
				g_disk = ehs::Libc::Malloc(CAP)
				If (g_disk == 0)
					Return 1
			}
			If (g_pend == 0)
			{
				g_pend = ehs::Libc::Malloc(CAP)
				If (g_pend == 0)
					Return 1
			}
			Return 0
		}

		UInt_64 BytesEq(UInt_64 a, UInt_64 b, UInt_64 n)
		{
			Char_8 *pa = (Char_8 *)a
			Char_8 *pb = (Char_8 *)b
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 ca = pa[i]
				ca = ca & 255
				UInt_64 cb = pb[i]
				cb = cb & 255
				If (ca != cb)
					Return 0
				++i
			}
			Return 1
		}

		/* 1 if the open file changed on disk and the editor now shows that text. */
		UInt_64 ReloadFromDisk()
		{
			If (g_path.Len() == 0)
				Return 0
			If (Init() != 0)
				Return 0
			If (EnsureDiskBufs() != 0)
				Return 0
			Char_8 *pathp = g_path
			UInt_64 fd = ehs::Libc::OpenFile(pathp, ehs::Libc::O_RDONLY, 0)
			If (fd > 9223372036854775807)
				Return 0
			UInt_64 n = read(fd, g_disk, CAP - 1)
			close(fd)
			If (n > CAP)
				Return 0
			n = StripCR(g_disk, n)
			Char_8 *disk = (Char_8 *)g_disk
			disk[n] = 0
			If (n == g_len)
			{
				If (BytesEq(g_disk, g_data, n) != 0)
				{
					g_pend_on = 0
					g_pend_len = 0
					Return 0
				}
			}
			If (g_modified != 0)
				Return 0
			If (g_pend_on != 0)
			{
				If (n == g_pend_len)
				{
					If (BytesEq(g_disk, g_pend, n) != 0)
					{
						UInt_64 cur = g_cursor
						UInt_64 anc = g_anchor
						UInt_64 scr = g_scroll
						UInt_64 hscr = g_hscroll
						If (n != 0)
							ehs::Libc::Memcpy(g_data, g_disk, n)
						g_len = n
						Char_8 *p = (Char_8 *)g_data
						p[g_len] = 0
						If (cur > g_len)
							cur = g_len
						If (anc > g_len)
							anc = g_len
						g_cursor = cur
						g_anchor = anc
						g_scroll = scr
						g_hscroll = hscr
						ClampScroll()
						g_modified = 0
						ClearHistory()
						g_pend_on = 0
						g_pend_len = 0
						Return 1
					}
				}
			}
			If (n != 0)
				ehs::Libc::Memcpy(g_pend, g_disk, n)
			g_pend_len = n
			g_pend_on = 1
			Return 0
		}

		/* Fold ASCII A–Z → a–z for case-insensitive find. */
		UInt_64 FoldAscii(UInt_64 ch)
		{
			ch = ch & 255
			If (ch >= 65)
			{
				If (ch <= 90)
					ch = ch + 32
			}
			Return ch
		}

		/* 1 if needle matches at pos (caseSens: 1 = exact, 0 = ignore case). */
		UInt_64 MatchAt(UInt_64 pos, Char_8 *needle, UInt_64 nlen, UInt_64 caseSens)
		{
			If (caseSens != 0)
			{
				UInt_64 exact = strncmp(g_data + pos, needle, nlen)
				If (exact == 0)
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
				If (fa != fb)
					Return 0
				++k
			}
			Return 1
		}

		UInt_64 FindNext(Char_8 *needle, UInt_64 caseSens)
		{
			If (needle == 0)
				Return 18446744073709551615
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			If (nlen == 0)
				Return 18446744073709551615
			If (nlen > g_len)
				Return 18446744073709551615
			UInt_64 start = g_cursor
			If (start + nlen <= g_len)
			{
				If (MatchAt(start, needle, nlen, caseSens) != 0)
					start = start + 1
			}
			If (start >= g_len)
				start = 0
			UInt_64 i = start
			While (i + nlen <= g_len)
			{
				If (MatchAt(i, needle, nlen, caseSens) != 0)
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
				If (i + nlen > g_len)
					Break
				If (MatchAt(i, needle, nlen, caseSens) != 0)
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
			If (needle == 0)
				Return 18446744073709551615
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			If (nlen == 0)
				Return 18446744073709551615
			UInt_64 rlen = 0
			If (repl != 0)
				rlen = ehs::Libc::StrLen(repl)
			If (MatchAt(g_cursor, needle, nlen, caseSens) == 0)
			{
				UInt_64 found = FindNext(needle, caseSens)
				If (found == 18446744073709551615)
					Return found
			}
			If (Replace(g_cursor, nlen, repl, rlen) != 0)
				Return 18446744073709551615
			g_cursor = g_cursor + rlen
			EnsureCursorVisible()
			FindNext(needle, caseSens)
			Return g_cursor
		}

		/* Replace every match from the start of the buffer. */
		UInt_64 ReplaceAll(Char_8 *needle, Char_8 *repl, UInt_64 caseSens)
		{
			If (needle == 0)
				Return 0
			UInt_64 nlen = ehs::Libc::StrLen(needle)
			If (nlen == 0)
				Return 0
			UInt_64 rlen = 0
			If (repl != 0)
				rlen = ehs::Libc::StrLen(repl)
			UInt_64 count = 0
			UInt_64 pos = 0
			While (pos + nlen <= g_len)
			{
				If (MatchAt(pos, needle, nlen, caseSens) != 0)
				{
					If (Replace(pos, nlen, repl, rlen) != 0)
						Break
					pos = pos + rlen
					count = count + 1
					/* Empty needle already rejected; avoid zero-width loops. */
					If (nlen == 0)
						pos = pos + 1
				}
				Else
					pos = pos + 1
			}
			If (count != 0)
			{
				g_cursor = pos
				If (g_cursor > g_len)
					g_cursor = g_len
				EnsureCursorVisible()
			}
			Return count
		}
	}
}
