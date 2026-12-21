/* In-process clipboard with optional wl-copy / wl-paste sync. */
#include "Libc.arc"

Namespace ehs
{
	Namespace Clipboard
	{
		UInt_64 CAP = 65536
		Char_8 g_data[65536]
		UInt_64 g_len = 0
		Char_8 g_tmp[] = "/tmp/arctyx_clip"
		Char_8 g_cmd_copy[] = "wl-copy < /tmp/arctyx_clip 2>/dev/null"
		Char_8 g_cmd_paste[] = "wl-paste -n > /tmp/arctyx_clip 2>/dev/null"

		Char_8 *Text()
		{
			Return g_data
		}

		UInt_64 Len()
		{
			Return g_len
		}

		Void Clear()
		{
			g_data[0] = 0
			g_len = 0
			Return
		}

		/* Push bytes to the system clipboard when wl-copy is available. */
		Void PushSystem()
		{
			UInt_64 flags = ehs::Libc::O_WRONLY
			flags = flags + ehs::Libc::O_CREAT
			flags = flags + ehs::Libc::O_TRUNC
			UInt_64 fd = ehs::Libc::OpenFile(g_tmp, flags, 420)
			If (fd > 9223372036854775807)
				Return
			If (g_len != 0)
				write(fd, g_data, g_len)
			close(fd)
			system(g_cmd_copy)
			unlink(g_tmp)
			Return
		}

		/* Replace clipboard contents and sync outward. */
		Void Set(Char_8 *src, UInt_64 n)
		{
			If (src == 0)
			{
				Clear()
				Return
			}
			If (n >= CAP)
				n = CAP - 1
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				g_data[i] = ch
				++i
			}
			g_data[i] = 0
			g_len = i
			PushSystem()
			Return
		}

		/* Prefer wl-paste when present; keep prior contents on failure. */
		UInt_64 Pull()
		{
			UInt_64 rc = system(g_cmd_paste)
			If (rc != 0)
				Return g_len
			UInt_64 fd = ehs::Libc::OpenFile(g_tmp, ehs::Libc::O_RDONLY, 0)
			If (fd > 9223372036854775807)
				Return g_len
			UInt_64 n = read(fd, g_data, CAP - 1)
			close(fd)
			unlink(g_tmp)
			If (n > CAP)
				Return g_len
			g_len = n
			g_data[g_len] = 0
			Return g_len
		}
	}
}
