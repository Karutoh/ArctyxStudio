/* Rolling console text for Build/Run output. */
#include "Libc.arc"

Namespace ehs
{
	Namespace OutLog
	{
		UInt_64 CAP = 8192
		UInt_64 g_buf = 0
		UInt_64 g_len = 0
		UInt_64 g_ready = 0

		UInt_64 Init()
		{
			if (g_ready != 0)
				Return 0
			g_buf = Libc.Malloc(CAP)
			if (g_buf == 0)
				Return 1
			Libc.Memset(g_buf, 0, CAP)
			g_len = 0
			g_ready = 1
			Return 0
		}

		Void Clear()
		{
			if (g_buf == 0)
				Return
			Libc.Memset(g_buf, 0, CAP)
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
				n = Libc.StrLen(s)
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
	}
}
