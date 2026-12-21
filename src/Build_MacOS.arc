/* Compile/run via ArctyxTools (fork + pipe capture) on macOS. */
#include "Libc.arc"
#include "OutLog.arc"
#include "BuildLog.arc"
#include "Buffer.arc"

Namespace ehs
{
	Namespace Build
	{
		Char_8 g_arch[16]
		Char_8 g_target[16]
		Char_8 g_tools[512]
		Char_8 g_heap[512]
		Char_8 g_out[512]
		/* One-shot override used by project builds (PreferOut). */
		Char_8 g_prefer_out[512]
		UInt_64 g_debug = 1
		UInt_64 g_gui = 0
		UInt_64 g_ready = 0
		UInt_64 g_locked = 0
		UInt_64 g_last_rc = 0
		UInt_64 g_has_exit = 0
		/* Async RunOut — polled from ehs::Ui::Tick so the Stop button can kill it. */
		UInt_64 g_run_pid = 0
		UInt_64 g_run_rfd = 0
		UInt_64 g_run_on = 0
		/* Write end while setting up a capture (child dup2); parent closes after fork. */
		UInt_64 g_cap_wfd = 0

		Char_8 g_flag_g[] = "-g"
		Char_8 g_msg_term[] = "[Process terminated]\n"
		Char_8 g_msg_dbg[] = "Debugging "
		Char_8 g_flag_arch[] = "--arch"
		Char_8 g_flag_tgt[] = "--target"
		Char_8 g_flag_heap[] = "--heap"
		Char_8 g_flag_gui[] = "--gui"
		/* Stable option labels (locals expire after return). */
		Char_8 g_arch_x64[] = "x64"
		Char_8 g_arch_a64[] = "aarch64"
		Char_8 g_tgt_linux[] = "linux"
		Char_8 g_tgt_win[] = "windows"
		Char_8 g_tgt_mac[] = "macos"
		Char_8 g_mode_debug[] = "debug"
		Char_8 g_mode_release[] = "release"
		Char_8 g_msg_comp[] = "=== Compile "
		Char_8 g_msg_arrow[] = " → "
		Char_8 g_msg_comp_end[] = " ===\n"
		Char_8 g_msg_ok[] = "[Compile succeeded — exit 0]\n"
		Char_8 g_msg_bad[] = "[Compile failed — exit "
		Char_8 g_msg_run[] = "Running "
		Char_8 g_msg_nl[] = "\n"
		Char_8 g_msg_no_out[] = "No output binary — Build first\n"

		Void CopyZ(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			UInt_64 i = 0
			While (i + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[i] = ch
				if (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void SetDefaults()
		{
			CopyZ(g_arch, g_arch_x64, 16)
			CopyZ(g_target, g_tgt_mac, 16)
			g_tools[0] = 0
			g_heap[0] = 0
			g_out[0] = 0
			g_prefer_out[0] = 0
			g_debug = 1
			g_gui = 0
			g_ready = 1
			g_locked = 0
			g_last_rc = 0
			g_has_exit = 0
			g_run_pid = 0
			g_run_rfd = 0
			g_run_on = 0
			g_cap_wfd = 0
			Return
		}

		Void Ensure()
		{
			if (g_ready == 0)
				SetDefaults()
			Return
		}

		UInt_64 IsRunning()
		{
			Return g_run_on
		}

		UInt_64 CaptureReadFd()
		{
			Return g_run_rfd
		}

		UInt_64 CaptureWriteFd()
		{
			Return g_cap_wfd
		}

		/* Open a non-blocking stdout/stderr pipe for a debuggee (Debugger owns waitpid). */
		UInt_64 BeginIoCapture(Char_8 *exe)
		{
			Ensure()
			if (g_run_on != 0)
				KillRun()
			if (g_cap_wfd != 0)
			{
				close(g_cap_wfd)
				g_cap_wfd = 0
			}
			CloseRunPipe()
			g_has_exit = 0
			g_run_pid = 0
			ehs::OutLog::Init()
			ehs::OutLog::Clear()
			ehs::OutLog::AppendZ(g_msg_dbg)
			if (exe != 0)
			{
				if (exe[0] != 0)
					ehs::OutLog::AppendZ(exe)
			}
			ehs::OutLog::AppendZ(g_msg_nl)
			UInt_64 pfds = ehs::Libc::Malloc(8)
			if (pfds == 0)
				Return 1
			UInt_32 *fds = (UInt_32 *)pfds
			fds[0] = 0
			fds[1] = 0
			UInt_64 pr = pipe2(pfds, ehs::Libc::O_NONBLOCK)
			if (pr != 0)
			{
				ehs::Libc::Free(pfds)
				Return 1
			}
			g_run_rfd = fds[0]
			g_cap_wfd = fds[1]
			ehs::Libc::Free(pfds)
			g_run_on = 1
			Return 0
		}

		Void CaptureParentDone()
		{
			if (g_cap_wfd != 0)
			{
				close(g_cap_wfd)
				g_cap_wfd = 0
			}
			Return
		}

		Void FinishIoCapture(UInt_64 code)
		{
			DrainRunPipe()
			CloseRunPipe()
			if (g_cap_wfd != 0)
			{
				close(g_cap_wfd)
				g_cap_wfd = 0
			}
			g_run_on = 0
			g_run_pid = 0
			AppendExitLine(code)
			Return
		}

		Void AbortIoCapture()
		{
			if (g_run_on == 0)
			{
				if (g_run_rfd == 0)
				{
					if (g_cap_wfd == 0)
						Return
				}
			}
			DrainRunPipe()
			CloseRunPipe()
			if (g_cap_wfd != 0)
			{
				close(g_cap_wfd)
				g_cap_wfd = 0
			}
			g_run_on = 0
			g_run_pid = 0
			g_last_rc = 137
			g_has_exit = 1
			ehs::OutLog::AppendZ(g_msg_term)
			Return
		}

		/* Prefer this absolute output path on the next CompilePath/RunOut. */
		Void PreferOut(Char_8 *path)
		{
			Ensure()
			g_prefer_out[0] = 0
			if (path == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < 512)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				g_prefer_out[i] = ch
				if (ch == 0)
					Return
				++i
			}
			g_prefer_out[511] = 0
			Return
		}

		Char_8 *LastExe()
		{
			Return g_out
		}

		UInt_64 HasExit()
		{
			Return g_has_exit
		}

		UInt_64 LastRc()
		{
			Return g_last_rc
		}

		/* Manual console clear — drops run/debug log and the return badge. */
		Void ClearConsole()
		{
			ehs::OutLog::Init()
			ehs::OutLog::Clear()
			g_has_exit = 0
			g_last_rc = 0
			Return
		}

		/* Manual build-output clear. */
		Void ClearBuild()
		{
			ehs::BuildLog::Init()
			ehs::BuildLog::Clear()
			g_has_exit = 0
			g_last_rc = 0
			Return
		}

		Void AppendExitLine(UInt_64 code)
		{
			g_last_rc = code
			g_has_exit = 1
			Char_8 line[48]
			/* "[Process exited with code N]\n" */
			line[0] = 91
			line[1] = 80
			line[2] = 114
			line[3] = 111
			line[4] = 99
			line[5] = 101
			line[6] = 115
			line[7] = 115
			line[8] = 32
			line[9] = 101
			line[10] = 120
			line[11] = 105
			line[12] = 116
			line[13] = 101
			line[14] = 100
			line[15] = 32
			line[16] = 119
			line[17] = 105
			line[18] = 116
			line[19] = 104
			line[20] = 32
			line[21] = 99
			line[22] = 111
			line[23] = 100
			line[24] = 101
			line[25] = 32
			UInt_64 p = 26
			UInt_64 v = code & 255
			if (v >= 100)
			{
				line[p] = 48 + (v / 100)
				++p
			}
			if (v >= 10)
			{
				line[p] = 48 + ((v / 10) % 10)
				++p
			}
			line[p] = 48 + (v % 10)
			++p
			line[p] = 93
			++p
			line[p] = 10
			++p
			line[p] = 0
			ehs::OutLog::AppendZ(line)
			Return
		}

		Char_8 *Arch()
		{
			Ensure()
			Return g_arch
		}

		Char_8 *Target()
		{
			Ensure()
			Return g_target
		}

		UInt_64 ArchCount()
		{
			Return 2
		}

		Char_8 *ArchAt(UInt_64 i)
		{
			if (i == 0)
				Return g_arch_x64
			Return g_arch_a64
		}

		UInt_64 TargetCount()
		{
			Return 3
		}

		Char_8 *TargetAt(UInt_64 i)
		{
			if (i == 0)
				Return g_tgt_linux
			if (i == 1)
				Return g_tgt_win
			Return g_tgt_mac
		}

		Void SetArchAt(UInt_64 i)
		{
			Ensure()
			CopyZ(g_arch, ArchAt(i), 16)
			Return
		}

		Void SetTargetAt(UInt_64 i)
		{
			Ensure()
			CopyZ(g_target, TargetAt(i), 16)
			Return
		}

		UInt_64 IsDebug()
		{
			Ensure()
			Return g_debug
		}

		UInt_64 ModeCount()
		{
			Return 2
		}

		Char_8 *ModeAt(UInt_64 i)
		{
			if (i == 0)
				Return g_mode_debug
			Return g_mode_release
		}

		Char_8 *Mode()
		{
			Ensure()
			if (g_debug != 0)
				Return g_mode_debug
			Return g_mode_release
		}

		Void SetModeAt(UInt_64 i)
		{
			Ensure()
			if (i == 0)
				g_debug = 1
			else
				g_debug = 0
			Return
		}

		Void SetGui(UInt_64 on)
		{
			Ensure()
			g_gui = 0
			if (on != 0)
				g_gui = 1
			Return
		}

		Void LockPaths(Char_8 *tools, Char_8 *heap)
		{
			Ensure()
			CopyZ(g_tools, tools, 512)
			CopyZ(g_heap, heap, 512)
			g_locked = 1
			Return
		}

		Void ResolveTools()
		{
			Ensure()
			if (g_locked != 0)
				Return
			Char_8 env[] = "ARCTYX_TOOLS"
			Char_8 *e = getenv(env)
			if (e != 0)
			{
				UInt_64 i = 0
				While (i + 1 < 512)
				{
					UInt_64 ch = e[i]
					ch = ch & 255
					g_tools[i] = ch
					if (ch == 0)
						Return
					++i
				}
				g_tools[511] = 0
				Return
			}
			Char_8 def[] = "ArctyxTools"
			UInt_64 j = 0
			While (j + 1 < 512)
			{
				UInt_64 ch2 = def[j]
				ch2 = ch2 & 255
				g_tools[j] = ch2
				if (ch2 == 0)
					Return
				++j
			}
			g_tools[511] = 0
			Return
		}

		Void ResolveHeap()
		{
			Ensure()
			if (g_locked != 0)
				Return
			Char_8 env[] = "ARCTYX_HEAP"
			Char_8 *e = getenv(env)
			if (e != 0)
			{
				UInt_64 i = 0
				While (i + 1 < 512)
				{
					UInt_64 ch = e[i]
					ch = ch & 255
					g_heap[i] = ch
					if (ch == 0)
						Return
					++i
				}
				g_heap[511] = 0
				Return
			}
			Char_8 def[] = "Heap"
			UInt_64 j = 0
			While (j + 1 < 512)
			{
				UInt_64 ch2 = def[j]
				ch2 = ch2 & 255
				g_heap[j] = ch2
				if (ch2 == 0)
					Return
				++j
			}
			g_heap[511] = 0
			Return
		}

		Void ExeFromSrc(Char_8 *src)
		{
			UInt_64 i = 0
			UInt_64 lastDot = 18446744073709551615
			While (i + 1 < 512)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				g_out[i] = ch
				if (ch == 0)
					Break
				if (ch == 46)
					lastDot = i
				++i
			}
			if (lastDot != 18446744073709551615)
				g_out[lastDot] = 0
			else
			{
				/* append .out */
				UInt_64 n = ehs::Libc::StrLen(g_out)
				if (n + 5 < 512)
				{
					g_out[n] = 46
					g_out[n + 1] = 111
					g_out[n + 2] = 117
					g_out[n + 3] = 116
					g_out[n + 4] = 0
				}
			}
			Return
		}

		Void ResolveOut(Char_8 *src)
		{
			if (g_prefer_out[0] != 0)
			{
				CopyZ(g_out, g_prefer_out, 512)
				g_prefer_out[0] = 0
				Return
			}
			ExeFromSrc(src)
			Return
		}

		UInt_64 RunCapture(Char_8 *argv0, UInt_64 argv)
		{
			/* pipe(2) writes two 32-bit fds */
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
			UInt_64 pid = fork()
			if (pid == 0)
			{
				close(rfd)
				dup2(wfd, 1)
				dup2(wfd, 2)
				close(wfd)
				execv(argv0, argv)
				exit(127)
			}
			if (pid > 9223372036854775807)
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
				if (n == 0)
					Break
				if (n > 9223372036854775807)
					Break
				chunk[n] = 0
				ehs::BuildLog::Append(chunk, n)
			}
			close(rfd)
			ehs::Libc::Free(pfds)
			UInt_64 stbuf = ehs::Libc::Malloc(8)
			if (stbuf == 0)
				Return 1
			UInt_64 *st = (UInt_64 *)stbuf
			st[0] = 0
			waitpid(pid, stbuf, 0)
			UInt_64 status = st[0]
			ehs::Libc::Free(stbuf)
			UInt_64 code = status >> 8
			code = code & 255
			Return code
		}

		UInt_64 CompilePath(Char_8 *src)
		{
			ehs::BuildLog::Init()
			ehs::BuildLog::Clear()
			g_has_exit = 0
			g_last_rc = 0
			ResolveTools()
			ResolveHeap()
			ResolveOut(src)
			ehs::BuildLog::AppendZ(g_msg_comp)
			ehs::BuildLog::AppendZ(src)
			ehs::BuildLog::AppendZ(g_msg_arrow)
			ehs::BuildLog::AppendZ(g_out)
			ehs::BuildLog::AppendZ(g_msg_comp_end)

			/* argv: tools, [-g], [--gui], --arch, arch, --target, target, --heap, heap, src, out, NULL */
			UInt_64 argv = ehs::Libc::Malloc(96)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			a[i] = g_tools
			++i
			if (g_debug != 0)
			{
				a[i] = g_flag_g
				++i
			}
			if (g_gui != 0)
			{
				a[i] = g_flag_gui
				++i
			}
			a[i] = g_flag_arch
			++i
			a[i] = g_arch
			++i
			a[i] = g_flag_tgt
			++i
			a[i] = g_target
			++i
			a[i] = g_flag_heap
			++i
			a[i] = g_heap
			++i
			a[i] = src
			++i
			a[i] = g_out
			++i
			a[i] = 0

			UInt_64 rc = RunCapture(g_tools, argv)
			ehs::Libc::Free(argv)
			if (rc == 0)
			{
				chmod(g_out, 493)
				ehs::BuildLog::AppendZ(g_msg_ok)
			}
			else
			{
				ehs::BuildLog::AppendZ(g_msg_bad)
				Char_8 digits[8]
				UInt_64 p = 0
				UInt_64 v = rc & 255
				if (v >= 100)
				{
					digits[p] = 48 + (v / 100)
					++p
				}
				if (v >= 10)
				{
					digits[p] = 48 + ((v / 10) % 10)
					++p
				}
				digits[p] = 48 + (v % 10)
				++p
				digits[p] = 93
				++p
				digits[p] = 10
				++p
				digits[p] = 0
				ehs::BuildLog::AppendZ(digits)
			}
			g_last_rc = rc
			g_has_exit = 1
			Return rc
		}

		UInt_64 CompileBuffer()
		{
			Char_8 *path = ehs::Buffer::Path()
			if (path[0] == 0)
			{
				Char_8 err[] = "No file path — save or open a .arc first\n"
				ehs::BuildLog::Init()
				ehs::BuildLog::AppendZ(err)
				Return 1
			}
			if (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()
			Return CompilePath(path)
		}

		/* Compile an explicit path (project entry). */
		UInt_64 CompileEntry(Char_8 *path)
		{
			if (path == 0)
				Return CompileBuffer()
			if (path[0] == 0)
				Return CompileBuffer()
			if (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()
			Return CompilePath(path)
		}

		Void CloseRunPipe()
		{
			if (g_run_rfd != 0)
			{
				close(g_run_rfd)
				g_run_rfd = 0
			}
			Return
		}

		Void DrainRunPipe()
		{
			if (g_run_rfd == 0)
				Return
			Char_8 chunk[256]
			While (1)
			{
				UInt_64 n = read(g_run_rfd, chunk, 255)
				if (n == 0)
					Break
				if (n > 9223372036854775807)
					Break
				chunk[n] = 0
				ehs::OutLog::Append(chunk, n)
			}
			Return
		}

		Void FinishRun(UInt_64 code)
		{
			DrainRunPipe()
			CloseRunPipe()
			g_run_pid = 0
			g_run_on = 0
			AppendExitLine(code)
			Return
		}

		Void KillRun()
		{
			if (g_run_on == 0)
				Return
			if (g_run_pid != 0)
			{
				kill(g_run_pid, 9)
				UInt_64 stbuf = ehs::Libc::Malloc(8)
				if (stbuf != 0)
				{
					UInt_64 *st = (UInt_64 *)stbuf
					st[0] = 0
					waitpid(g_run_pid, stbuf, 0)
					ehs::Libc::Free(stbuf)
				}
			}
			DrainRunPipe()
			CloseRunPipe()
			g_run_pid = 0
			g_run_on = 0
			g_last_rc = 137
			g_has_exit = 1
			ehs::OutLog::AppendZ(g_msg_term)
			Return
		}

		/* Non-blocking poll — returns 1 if console/UI should refresh. */
		UInt_64 PollRun()
		{
			if (g_run_on == 0)
				Return 0
			UInt_64 dirty = 0
			if (g_run_rfd != 0)
			{
				Char_8 chunk[256]
				While (1)
				{
					UInt_64 n = read(g_run_rfd, chunk, 255)
					if (n == 0)
						Break
					if (n > 9223372036854775807)
						Break
					chunk[n] = 0
					ehs::OutLog::Append(chunk, n)
					dirty = 1
				}
			}
			if (g_run_pid == 0)
				Return dirty
			UInt_64 stbuf = ehs::Libc::Malloc(8)
			if (stbuf == 0)
				Return dirty
			UInt_64 *st = (UInt_64 *)stbuf
			st[0] = 0
			UInt_64 r = waitpid(g_run_pid, stbuf, 1)
			UInt_64 status = st[0]
			ehs::Libc::Free(stbuf)
			if (r == 0)
				Return dirty
			if (r > 9223372036854775807)
				Return dirty
			UInt_64 code = status >> 8
			code = code & 255
			FinishRun(code)
			Return 1
		}

		UInt_64 RunOut()
		{
			if (g_run_on != 0)
				KillRun()
			if (g_prefer_out[0] != 0)
			{
				CopyZ(g_out, g_prefer_out, 512)
				g_prefer_out[0] = 0
			}
			if (g_out[0] == 0)
			{
				ehs::OutLog::AppendZ(g_msg_no_out)
				Return 1
			}
			ehs::OutLog::Init()
			ehs::OutLog::Clear()
			g_has_exit = 0
			ehs::OutLog::AppendZ(g_msg_run)
			ehs::OutLog::AppendZ(g_out)
			ehs::OutLog::AppendZ(g_msg_nl)

			UInt_64 pfds = ehs::Libc::Malloc(8)
			if (pfds == 0)
				Return 1
			UInt_32 *fds = (UInt_32 *)pfds
			fds[0] = 0
			fds[1] = 0
			/* O_NONBLOCK so PollRun never blocks the UI. */
			UInt_64 pr = pipe2(pfds, ehs::Libc::O_NONBLOCK)
			if (pr != 0)
			{
				ehs::Libc::Free(pfds)
				Return 1
			}
			UInt_64 rfd = fds[0]
			UInt_64 wfd = fds[1]
			UInt_64 argv = ehs::Libc::Malloc(16)
			if (argv == 0)
			{
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			UInt_64 *a = (UInt_64 *)argv
			a[0] = g_out
			a[1] = 0
			UInt_64 pid = fork()
			if (pid == 0)
			{
				close(rfd)
				dup2(wfd, 1)
				dup2(wfd, 2)
				close(wfd)
				execv(g_out, argv)
				exit(127)
			}
			ehs::Libc::Free(argv)
			close(wfd)
			ehs::Libc::Free(pfds)
			if (pid > 9223372036854775807)
			{
				close(rfd)
				Return 1
			}
			if (pid == 0)
			{
				close(rfd)
				Return 1
			}
			g_run_pid = pid
			g_run_rfd = rfd
			g_run_on = 1
			Return 0
		}
	}
}
