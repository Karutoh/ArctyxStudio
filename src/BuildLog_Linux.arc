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
			if (g_ready != 0)
				Return 0
			g_buf = ehs::Libc::Malloc(CAP)
			if (g_buf == 0)
				Return 1
			ehs::Libc::Memset(g_buf, 0, CAP)
			g_len = 0
			g_ready = 1
			Return 0
		}

		Void Clear()
		{
			if (g_buf == 0)
				Return
			ehs::Libc::Memset(g_buf, 0, CAP)
			g_len = 0
			Return
		}

		Void Append(Char_8 *s, UInt_64 n)
		{
			if (Init() != 0)
				Return
			if (s == 0)
				Return
			if (n == 0)
				n = ehs::Libc::StrLen(s)
			if (n == 0)
				Return
			if (g_len + n >= CAP)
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
			if (g_buf == 0)
				Return 0
			if (g_len == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 n = 1
			UInt_64 i = 0
			While (i < g_len)
			{
				UInt_64 ch = p[i]
				ch = ch & 255
				if (ch == 10)
				{
					if (i + 1 < g_len)
						n = n + 1
				}
				++i
			}
			Return n
		}

		/* Longest line length in characters (tabs count as 1). */
		UInt_64 MaxCols()
		{
			if (g_buf == 0)
				Return 1
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 maxc = 1
			UInt_64 col = 0
			UInt_64 i = 0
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

		/* Copy 0-based line into dst (NUL-terminated). Returns length. */
		UInt_64 CopyLine(UInt_64 idx, Char_8 *dst, UInt_64 cap)
		{
			if (dst == 0)
				Return 0
			if (cap == 0)
				Return 0
			dst[0] = 0
			if (g_buf == 0)
				Return 0
			Char_8 *p = (Char_8 *)g_buf
			UInt_64 line = 0
			UInt_64 i = 0
			While (i < g_len)
			{
				if (line == idx)
					Break
				UInt_64 ch = p[i]
				ch = ch & 255
				++i
				if (ch == 10)
					line = line + 1
			}
			if (line != idx)
				Return 0
			UInt_64 n = 0
			While (i < g_len)
			{
				UInt_64 ch2 = p[i]
				ch2 = ch2 & 255
				if (ch2 == 10)
					Break
				if (n + 1 >= cap)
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
