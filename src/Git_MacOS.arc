/* Git status/commit helpers for the Studio version-control tab. */
#include "Libc.arc"
#include "Project.arc"

Namespace ehs
{
	Namespace Git
	{
#include "GitCore.arc"

		UInt_64 FindGitBin()
		{
			Char_8 brew[] = "/opt/homebrew/bin/git"
			Char_8 usr[] = "/usr/bin/git"
			Char_8 local[] = "/usr/local/bin/git"
			If (access(brew, 0) == 0)
			{
				g_git_bin = brew
				Return 0
			}
			If (access(usr, 0) == 0)
			{
				g_git_bin = usr
				Return 0
			}
			If (access(local, 0) == 0)
			{
				g_git_bin = local
				Return 0
			}
			g_git_bin = usr
			Return 0
		}

		UInt_64 RunGitArgv(UInt_64 argv)
		{
			If (EnsureOut() != 0)
				Return 1
			g_out_n = 0
			Char_8 *op = (Char_8 *)g_out
			op[0] = 0
			FindGitBin()
			UInt_64 *a = (UInt_64 *)argv
			Char_8 *binp = g_git_bin
			a[0] = binp
			UInt_64 pfds = ehs::Libc::Malloc(8)
			If (pfds == 0)
				Return 1
			UInt_32 *fds = (UInt_32 *)pfds
			fds[0] = 0
			fds[1] = 0
			UInt_64 pr = pipe(pfds)
			If (pr != 0)
			{
				ehs::Libc::Free(pfds)
				Return 1
			}
			UInt_64 rfd = fds[0]
			UInt_64 wfd = fds[1]
			UInt_64 pid = fork()
			If (pid == 0)
			{
				close(rfd)
				dup2(wfd, 1)
				dup2(wfd, 2)
				close(wfd)
				Char_8 *binp2 = g_git_bin
				execv(binp2, argv)
				exit(127)
			}
			If (pid > 9223372036854775807)
			{
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			close(wfd)
			Char_8 chunk[256]
			While (1)
			{
				UInt_64 n = read(rfd, chunk, 255)
				If (n == 0)
					Break
				If (n > 9223372036854775807)
					Break
				AppendOut(chunk, n)
			}
			close(rfd)
			ehs::Libc::Free(pfds)
			UInt_64 stbuf = ehs::Libc::Malloc(8)
			If (stbuf == 0)
				Return 1
			UInt_64 *st = (UInt_64 *)stbuf
			st[0] = 0
			waitpid(pid, stbuf, 0)
			UInt_64 status = st[0]
			ehs::Libc::Free(stbuf)
			UInt_64 code = status >> 8
			code = code & 255
			g_last_rc = code
			Return code
		}

		Char_8 g_nulldev[] = "/dev/null"

#include "GitOps.arc"
	}
}
