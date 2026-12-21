/* Git status/commit helpers for the Studio version-control tab. */
#include "Libc.arc"
#include "Project.arc"

Extern "kernel32.dll" UInt_32 CreateProcessA(Char_8 *app, Char_8 *cmd, UInt_64 pa, UInt_64 ta, UInt_32 inherit, UInt_32 flags, UInt_64 env, Char_8 *cwd, UInt_64 si, UInt_64 pi)
Extern "kernel32.dll" UInt_32 WaitForSingleObject(UInt_64 handle, UInt_32 ms)
Extern "kernel32.dll" UInt_32 GetExitCodeProcess(UInt_64 handle, UInt_64 *code)
Extern "kernel32.dll" UInt_32 CloseHandle(UInt_64 handle)
Extern "kernel32.dll" UInt_32 SetHandleInformation(UInt_64 handle, UInt_32 mask, UInt_32 flags)

Namespace ehs
{
	Namespace Git
	{
#include "GitCore.arc"

		UInt_64 FindGitBin()
		{
			Char_8 a[] = "C:\\Program Files\\Git\\cmd\\git.exe"
			Char_8 b[] = "C:\\Program Files\\Git\\bin\\git.exe"
			Char_8 c[] = "C:\\Program Files (x86)\\Git\\cmd\\git.exe"
			if (access(a, 0) == 0)
			{
				CopyZ(g_git_bin, a, 256)
				Return 0
			}
			if (access(b, 0) == 0)
			{
				CopyZ(g_git_bin, b, 256)
				Return 0
			}
			if (access(c, 0) == 0)
			{
				CopyZ(g_git_bin, c, 256)
				Return 0
			}
			CopyZ(g_git_bin, g_git_name, 256)
			Return 0
		}

		Void AppendCmd(Char_8 *dst, UInt_64 cap, Char_8 *src)
		{
			UInt_64 n = 0
			While (n + 1 < cap)
			{
				if (dst[n] == 0)
					Break
				++n
			}
			if (n != 0)
			{
				if (n + 1 < cap)
				{
					dst[n] = 32
					++n
				}
			}
			UInt_64 needQuote = 0
			UInt_64 i = 0
			While (src[i] != 0)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				if (ch == 32)
					needQuote = 1
				++i
			}
			if (needQuote != 0)
			{
				if (n + 1 < cap)
				{
					dst[n] = 34
					++n
				}
			}
			i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				if (ch == 0)
					Break
				if (ch == 34)
					ch = 39
				dst[n] = ch
				++n
				++i
			}
			if (needQuote != 0)
			{
				if (n + 1 < cap)
				{
					dst[n] = 34
					++n
				}
			}
			dst[n] = 0
			Return
		}

		UInt_64 RunGitArgv(UInt_64 argv)
		{
			if (EnsureOut() != 0)
				Return 1
			g_out_n = 0
			Char_8 *op = (Char_8 *)g_out
			op[0] = 0
			UInt_64 pfds = ehs::Libc::Malloc(8)
			if (pfds == 0)
				Return 1
			UInt_32 *fds = (UInt_32 *)pfds
			fds[0] = 0
			fds[1] = 0
			UInt_64 pr = pipe(pfds)
			if (pr != 0)
			{
				ehs::Libc::Free(pfds)
				Return 1
			}
			UInt_64 rfd = fds[0]
			UInt_64 wfd = fds[1]
			UInt_64 wh = FdHandle(wfd)
			if (wh == 0)
			{
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			SetHandleInformation(wh, 1, 1)
			UInt_64 si = ehs::Libc::Malloc(104)
			UInt_64 pi = ehs::Libc::Malloc(24)
			if (si == 0)
			{
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			if (pi == 0)
			{
				ehs::Libc::Free(si)
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			ehs::Libc::Memset(si, 0, 104)
			ehs::Libc::Memset(pi, 0, 24)
			UInt_32 *sb = (UInt_32 *)si
			sb[0] = 104
			sb[15] = 256
			UInt_64 *sp = (UInt_64 *)si
			sp[10] = wh
			sp[11] = wh
			sp[12] = wh
			g_cmd[0] = 0
			FindGitBin()
			UInt_64 *a = (UInt_64 *)argv
			a[0] = g_git_bin
			UInt_64 ai = 0
			While (ai < 16)
			{
				if (a[ai] == 0)
					Break
				AppendCmd(g_cmd, 1024, (Char_8 *)a[ai])
				++ai
			}
			/* CREATE_NO_WINDOW — GUI Studio must not flash a console. */
			UInt_32 ok = CreateProcessA(0, g_cmd, 0, 0, 1, 134217728, 0, 0, si, pi)
			ehs::Libc::Free(si)
			close(wfd)
			if (ok == 0)
			{
				ehs::Libc::Free(pi)
				close(rfd)
				ehs::Libc::Free(pfds)
				SetNote(g_note_nogit)
				Return 1
			}
			UInt_64 *pp = (UInt_64 *)pi
			UInt_64 proc = pp[0]
			CloseHandle(pp[1])
			ehs::Libc::Free(pi)
			Char_8 chunk[256]
			While (1)
			{
				UInt_64 n = read(rfd, chunk, 255)
				if (n == 0)
					Break
				if (n > 9223372036854775807)
					Break
				AppendOut(chunk, n)
			}
			WaitForSingleObject(proc, 4294967295)
			UInt_64 codeBuf = ehs::Libc::Malloc(8)
			UInt_64 code = 1
			if (codeBuf != 0)
			{
				UInt_64 *c = (UInt_64 *)codeBuf
				c[0] = 1
				GetExitCodeProcess(proc, c)
				code = c[0] & 255
				ehs::Libc::Free(codeBuf)
			}
			CloseHandle(proc)
			close(rfd)
			ehs::Libc::Free(pfds)
			g_last_rc = code
			Return code
		}

		Char_8 g_nulldev[] = "NUL"

#include "GitOps.arc"
	}
}
