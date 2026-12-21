/* Rolling console text for compiler/linker output. */
#include "Libc.arc"

Namespace ehs
{
	Namespace BuildLog
	{
		UInt_64 CAP = 8192
		UInt_64 g_buf = 0
		UInt_64 g_len = 0
		UInt_64 g_ready = 0

		UInt_64 Init()
		{
			If (g_ready != 0)
				Return 0
			g_buf = ehs::Libc::Malloc(CAP)
			If (g_buf == 0)
				Return 1
			ehs::Libc::Memset(g_buf, 0, CAP)
			g_len = 0
			g_ready = 1
			Return 0
		}

		Void Clear()
		{
			If (g_buf == 0)
				Return
			ehs::Libc::Memset(g_buf, 0, CAP)
			g_len = 0
			Return
		}

		Void Append(Char_8 *s, UInt_64 n)
		{
			If (Init() != 0)
				Return
			If (s == 0)
				Return
			If (n == 0)
				n = ehs::Libc::StrLen(s)
			If (n == 0)
				Return
			If (g_len + n >= CAP)
			{
				/* drop oldest half */
				UInt_64 keep = CAP / 2
				memmove(g_buf, g_buf + g_len - keep, keep)
				g_len = keep
				Char_8 *p = (Char_8 *)g_buf
				p[g_len] = 0
			}
			memcpy(g_buf + g_len, s, n)
			g_len = g_len + n
			Char_8 *q = (Char_8 *)g_buf
			q[g_len] = 0
			Return
		}

		Void AppendZ(Char_8 *s)
		{
			Append(s, 0)
			Return
		}

		UInt_64 Data()
		{
			Return g_buf
		}

		UInt_64 Len()
		{
			Return g_len
		}

		/* Number of display lines (final partial line counts). */
		UInt_64 LineCount()
		{
			If (g_buf == 0)
				Return 0
			If (g_len == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 n = 1
			UInt_64 i = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				If (ch == 10)
				{
					If (i + 1 < g_len)
						n = n + 1
				}
				++i
			}
			Return n
		}

		/* Longest line length in characters (tabs count as 1). */
		UInt_64 MaxCols()
		{
			If (g_buf == 0)
				Return 1
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 maxc = 1
			UInt_64 col = 0
			UInt_64 i = 0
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

		/* Copy 0-based line into dst (NUL-terminated). Returns length. */
		UInt_64 CopyLine(UInt_64 idx, Char_8 *dst, UInt_64 cap)
		{
			If (dst == 0)
				Return 0
			If (cap == 0)
				Return 0
			dst[0] = 0
			If (g_buf == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 line = 0
			UInt_64 i = 0
			While (i < g_len)
			{
				If (line == idx)
					Break
				UInt_64 ch = p[i]
				ch = ch & 255
				++i
				If (ch == 10)
					line = line + 1
			}
			If (line != idx)
				Return 0
			UInt_64 n = 0
			While (i < g_len)
			{
				UInt_64 ch2 = p[i]
				ch2 = ch2 & 255
				If (ch2 == 10)
					Break
				If (n + 1 >= cap)
					Break
				dst[n] = ch2
				++n
				++i
			}
			dst[n] = 0
			Return n
		}
	}
}
