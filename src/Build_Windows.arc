/* Compile/run via ArctyxTools (CreateProcess + pipe capture). */
#include "Libc.arc"
#include "OutLog.arc"
#include "BuildLog.arc"
#include "Buffer.arc"

Extern "kernel32.dll" UInt_32 CreateProcessA(Char_8 *app, Char_8 *cmd, UInt_64 pa, UInt_64 ta, UInt_32 inherit, UInt_32 flags, UInt_64 env, Char_8 *cwd, UInt_64 si, UInt_64 pi)
Extern "kernel32.dll" UInt_32 WaitForSingleObject(UInt_64 handle, UInt_32 ms)
Extern "kernel32.dll" UInt_32 GetExitCodeProcess(UInt_64 handle, UInt_64 *code)
Extern "kernel32.dll" UInt_32 TerminateProcess(UInt_64 handle, UInt_32 code)
Extern "kernel32.dll" UInt_32 CloseHandle(UInt_64 handle)
Extern "kernel32.dll" UInt_32 SetHandleInformation(UInt_64 handle, UInt_32 mask, UInt_32 flags)
Extern "kernel32.dll" UInt_32 PeekNamedPipe(UInt_64 pipe, UInt_64 buf, UInt_32 size, UInt_64 read, UInt_64 avail, UInt_64 left)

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
		UInt_64 g_proc = 0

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
				If (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void SetDefaults()
		{
			CopyZ(g_arch, g_arch_x64, 16)
			CopyZ(g_target, g_tgt_win, 16)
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
			If (g_ready == 0)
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
			If (g_run_on != 0)
				KillRun()
			If (g_cap_wfd != 0)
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
			If (exe != 0)
			{
				If (exe[0] != 0)
					ehs::OutLog::AppendZ(exe)
			}
			ehs::OutLog::AppendZ(g_msg_nl)
			UInt_64 pfds = ehs::Libc::Malloc(8)
			If (pfds == 0)
				Return 1
			UInt_32 *fds = (UInt_32 *)pfds
			fds[0] = 0
			fds[1] = 0
			UInt_64 pr = pipe2(pfds, ehs::Libc::O_NONBLOCK)
			If (pr != 0)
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
			If (g_cap_wfd != 0)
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
			If (g_cap_wfd != 0)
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
			If (g_run_on == 0)
			{
				If (g_run_rfd == 0)
				{
					If (g_cap_wfd == 0)
						Return
				}
			}
			DrainRunPipe()
			CloseRunPipe()
			If (g_cap_wfd != 0)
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
			If (path == 0)
				Return
			UInt_64 i = 0
			While (i + 1 < 512)
			{
				UInt_64 ch = path[i]
				ch = ch & 255
				g_prefer_out[i] = ch
				If (ch == 0)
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
			If (v >= 100)
			{
				line[p] = 48 + (v / 100)
				++p
			}
			If (v >= 10)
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
			If (i == 0)
				Return g_arch_x64
			Return g_arch_a64
		}

		UInt_64 TargetCount()
		{
			Return 3
		}

		Char_8 *TargetAt(UInt_64 i)
		{
			If (i == 0)
				Return g_tgt_linux
			If (i == 1)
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
			If (i == 0)
				Return g_mode_debug
			Return g_mode_release
		}

		Char_8 *Mode()
		{
			Ensure()
			If (g_debug != 0)
				Return g_mode_debug
			Return g_mode_release
		}

		Void SetModeAt(UInt_64 i)
		{
			Ensure()
			If (i == 0)
				g_debug = 1
			Else
				g_debug = 0
			Return
		}

		Void SetGui(UInt_64 on)
		{
			Ensure()
			g_gui = 0
			If (on != 0)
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
			If (g_locked != 0)
				Return
			Char_8 env[] = "ARCTYX_TOOLS"
			Char_8 *e = getenv(env)
			If (e != 0)
			{
				UInt_64 i = 0
				While (i + 1 < 512)
				{
					UInt_64 ch = e[i]
					ch = ch & 255
					g_tools[i] = ch
					If (ch == 0)
						Return
					++i
				}
				g_tools[511] = 0
				Return
			}
			Char_8 def[] = "ArctyxTools.exe"
			UInt_64 j = 0
			While (j + 1 < 512)
			{
				UInt_64 ch2 = def[j]
				ch2 = ch2 & 255
				g_tools[j] = ch2
				If (ch2 == 0)
					Return
				++j
			}
			g_tools[511] = 0
			Return
		}

		Void ResolveHeap()
		{
			Ensure()
			If (g_locked != 0)
				Return
			Char_8 env[] = "ARCTYX_HEAP"
			Char_8 *e = getenv(env)
			If (e != 0)
			{
				UInt_64 i = 0
				While (i + 1 < 512)
				{
					UInt_64 ch = e[i]
					ch = ch & 255
					g_heap[i] = ch
					If (ch == 0)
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
				If (ch2 == 0)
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
				If (ch == 0)
					Break
				If (ch == 46)
					lastDot = i
				++i
			}
			If (lastDot != 18446744073709551615)
				g_out[lastDot] = 0
			Else
			{
				/* append .out */
				UInt_64 n = ehs::Libc::StrLen(g_out)
				If (n + 5 < 512)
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
			If (g_prefer_out[0] != 0)
			{
				CopyZ(g_out, g_prefer_out, 512)
				g_prefer_out[0] = 0
				Return
			}
			ExeFromSrc(src)
			Return
		}


		Void AppendZCmd(Char_8 *dst, UInt_64 cap, Char_8 *src)
		{
			UInt_64 n = 0
			While (n + 1 < cap)
			{
				If (dst[n] == 0)
					Break
				++n
			}
			If (n + 1 < cap)
			{
				dst[n] = 32
				++n
			}
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				dst[n] = ch
				If (ch == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		Void BuildCmd(Char_8 *dst, UInt_64 cap, UInt_64 argv)
		{
			dst[0] = 0
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			While (i < 16)
			{
				If (a[i] == 0)
					Return
				Char_8 *arg = (Char_8 *)a[i]
				If (i == 0)
					CopyZ(dst, arg, cap)
				Else
					AppendZCmd(dst, cap, arg)
				++i
			}
			Return
		}

		UInt_64 SpawnPiped(Char_8 *app, UInt_64 argv, UInt_64 rfd, UInt_64 wfd)
		{
			UInt_64 wh = FdHandle(wfd)
			If (wh == 0)
				Return 0
			SetHandleInformation(wh, 1, 1)
			UInt_64 si = ehs::Libc::Malloc(104)
			UInt_64 pi = ehs::Libc::Malloc(24)
			If (si == 0)
				Return 0
			If (pi == 0)
			{
				ehs::Libc::Free(si)
				Return 0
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
			Char_8 cmd[1024]
			BuildCmd(cmd, 1024, argv)
			UInt_32 ok = CreateProcessA(app, cmd, 0, 0, 1, 134217728, 0, 0, si, pi)
			ehs::Libc::Free(si)
			If (ok == 0)
			{
				ehs::Libc::Free(pi)
				Return 0
			}
			UInt_64 *pp = (UInt_64 *)pi
			UInt_64 proc = pp[0]
			CloseHandle(pp[1])
			ehs::Libc::Free(pi)
			Return proc
		}

		UInt_64 ProcAlive(UInt_64 proc)
		{
			If (proc == 0)
				Return 0
			UInt_32 w = WaitForSingleObject(proc, 0)
			If (w == 258)
				Return 1
			Return 0
		}

		UInt_64 ProcCode(UInt_64 proc)
		{
			UInt_64 buf = ehs::Libc::Malloc(8)
			If (buf == 0)
				Return 1
			UInt_64 *c = (UInt_64 *)buf
			c[0] = 1
			GetExitCodeProcess(proc, c)
			UInt_64 code = c[0] & 255
			ehs::Libc::Free(buf)
			Return code
		}

		UInt_64 RunCapture(Char_8 *argv0, UInt_64 argv)
		{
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
			UInt_64 proc = SpawnPiped(argv0, argv, rfd, wfd)
			close(wfd)
			ehs::Libc::Free(pfds)
			If (proc == 0)
			{
				close(rfd)
				Return 1
			}
			Char_8 chunk[256]
			While (1)
			{
				If (ProcAlive(proc) == 0)
				{
					UInt_64 n = read(rfd, chunk, 255)
					If (n == 0)
						Break
					If (n > 9223372036854775807)
						Break
					chunk[n] = 0
					ehs::BuildLog::Append(chunk, n)
					Continue
				}
				UInt_64 n2 = read(rfd, chunk, 255)
				If (n2 == 0)
					Break
				If (n2 > 9223372036854775807)
					Break
				chunk[n2] = 0
				ehs::BuildLog::Append(chunk, n2)
			}
			WaitForSingleObject(proc, 4294967295)
			UInt_64 code = ProcCode(proc)
			CloseHandle(proc)
			close(rfd)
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
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			a[i] = g_tools
			++i
			If (g_debug != 0)
			{
				a[i] = g_flag_g
				++i
			}
			If (g_gui != 0)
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
			If (rc == 0)
			{
				chmod(g_out, 493)
				ehs::BuildLog::AppendZ(g_msg_ok)
			}
			Else
			{
				ehs::BuildLog::AppendZ(g_msg_bad)
				Char_8 digits[8]
				UInt_64 p = 0
				UInt_64 v = rc & 255
				If (v >= 100)
				{
					digits[p] = 48 + (v / 100)
					++p
				}
				If (v >= 10)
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
			If (path[0] == 0)
			{
				Char_8 err[] = "No file path — save or open a .arc first\n"
				ehs::BuildLog::Init()
				ehs::BuildLog::AppendZ(err)
				Return 1
			}
			If (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()
			Return CompilePath(path)
		}

		/* Compile an explicit path (project entry). */
		UInt_64 CompileEntry(Char_8 *path)
		{
			If (path == 0)
				Return CompileBuffer()
			If (path[0] == 0)
				Return CompileBuffer()
			If (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()
			Return CompilePath(path)
		}

		Void CloseRunPipe()
		{
			If (g_run_rfd != 0)
			{
				close(g_run_rfd)
				g_run_rfd = 0
			}
			Return
		}

		Void DrainRunPipe()
		{
			If (g_run_rfd == 0)
				Return
			Char_8 chunk[256]
			While (1)
			{
				UInt_64 n = read(g_run_rfd, chunk, 255)
				If (n == 0)
					Break
				If (n > 9223372036854775807)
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
			If (g_run_on == 0)
				Return
			If (g_proc != 0)
			{
				TerminateProcess(g_proc, 1)
				WaitForSingleObject(g_proc, 2000)
				CloseHandle(g_proc)
				g_proc = 0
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

		UInt_64 PollRun()
		{
			If (g_run_on == 0)
				Return 0
			UInt_64 dirty = 0
			If (g_run_rfd != 0)
			{
				Char_8 chunk[256]
				While (PipeAvail(g_run_rfd) != 0)
				{
					UInt_64 n = read(g_run_rfd, chunk, 255)
					If (n == 0)
						Break
					If (n > 9223372036854775807)
						Break
					chunk[n] = 0
					ehs::OutLog::Append(chunk, n)
					dirty = 1
				}
			}
			If (g_proc == 0)
				Return dirty
			If (ProcAlive(g_proc) != 0)
				Return dirty
			UInt_64 code = ProcCode(g_proc)
			CloseHandle(g_proc)
			g_proc = 0
			FinishRun(code)
			Return 1
		}

		UInt_64 RunOut()
		{
			If (g_run_on != 0)
				KillRun()
			If (g_prefer_out[0] != 0)
			{
				CopyZ(g_out, g_prefer_out, 512)
				g_prefer_out[0] = 0
			}
			If (g_out[0] == 0)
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
			UInt_64 argv = ehs::Libc::Malloc(16)
			If (argv == 0)
			{
				close(rfd)
				close(wfd)
				ehs::Libc::Free(pfds)
				Return 1
			}
			UInt_64 *a = (UInt_64 *)argv
			a[0] = g_out
			a[1] = 0
			UInt_64 proc = SpawnPiped(g_out, argv, rfd, wfd)
			If (proc == 0)
			{
				/* Try with .exe when the project output omitted it. */
				Char_8 exe[520]
				CopyZ(exe, g_out, 512)
				UInt_64 n = ehs::Libc::StrLen(exe)
				If (n + 5 < 520)
				{
					exe[n] = 46
					exe[n+1] = 101
					exe[n+2] = 120
					exe[n+3] = 101
					exe[n+4] = 0
					a[0] = exe
					proc = SpawnPiped(exe, argv, rfd, wfd)
				}
			}
			ehs::Libc::Free(argv)
			close(wfd)
			ehs::Libc::Free(pfds)
			If (proc == 0)
			{
				close(rfd)
				Return 1
			}
			g_proc = proc
			g_run_pid = 1
			g_run_rfd = rfd
			g_run_on = 1
			Return 0
		}
	}
}
