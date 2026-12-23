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
		Str_8 g_arch("x64")
		Str_8 g_target("windows")
		Str_8 g_tools
		Str_8 g_heap
		Str_8 g_out
		/* One-shot override used by project builds (PreferOut). */
		Str_8 g_prefer_out
		Char_8 g_pathbuf[512]
		UInt_64 g_debug = 1
		UInt_64 g_gui = 0
		/* 0 executable, 1 static library, 2 shared library */
		UInt_64 g_kind = 0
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
		Char_8 g_flag_rel[] = "--release"
		Char_8 g_msg_term[] = "[Process terminated]\n"
		Char_8 g_msg_dbg[] = "Debugging "
		Char_8 g_flag_arch[] = "--arch"
		Char_8 g_flag_tgt[] = "--target"
		Char_8 g_flag_heap[] = "--heap"
		Char_8 g_flag_gui[] = "--gui"
		Char_8 g_flag_con[] = "--console"
		Char_8 g_flag_exe[] = "--executable"
		Char_8 g_flag_lib[] = "--library"
		Char_8 g_flag_shared[] = "--shared"
		Char_8 g_flag_o[] = "-o"
		Vector<Str_8> g_links
		UInt_64 g_link_n = 0
		Char_8 g_link_tmp[512]
		Char_8 g_link_dst[512]
		Char_8 g_kind_exe[] = "Executable"
		Char_8 g_kind_lib[] = "Static Library"
		Char_8 g_kind_shared[] = "Shared Library"
		Char_8 g_kind_exe_key[] = "executable"
		Char_8 g_kind_lib_key[] = "library"
		Char_8 g_kind_shared_key[] = "shared"
		Char_8 g_gui_console[] = "Console"
		Char_8 g_gui_gui[] = "GUI"
		Char_8 g_ext_arclib[] = ".arclib"
		Char_8 g_ext_dll[] = ".dll"
		Char_8 g_ext_so[] = ".so"
		Char_8 g_ext_dylib[] = ".dylib"
		Char_8 g_ext_exe[] = ".exe"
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

		Char_8 *ArchC()
		{
			Char_8 *p = g_arch
			Return p
		}

		Char_8 *TargetC()
		{
			Char_8 *p = g_target
			Return p
		}

		Char_8 *ToolsC()
		{
			Char_8 *p = g_tools
			Return p
		}

		Char_8 *HeapC()
		{
			Char_8 *p = g_heap
			Return p
		}

		Char_8 *OutC()
		{
			Char_8 *p = g_out
			Return p
		}

		Char_8 *PreferC()
		{
			Char_8 *p = g_prefer_out
			Return p
		}

		Void SetDefaults()
		{
			g_arch = g_arch_x64
			g_target = g_tgt_win
			g_tools = ""
			g_heap = ""
			g_out = ""
			g_prefer_out = ""
			g_debug = 1
			g_gui = 0
			g_kind = 0
			g_links.Clear()
			g_link_n = 0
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
			g_prefer_out = ""
			If (path == 0)
				Return
			g_prefer_out = path
			Return
		}

		Char_8 *LastExe()
		{
			Return OutC()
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
			Return ArchC()
		}

		Char_8 *Target()
		{
			Ensure()
			Return TargetC()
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
			g_arch = ArchAt(i)
			Return
		}

		Void SetTargetAt(UInt_64 i)
		{
			Ensure()
			g_target = TargetAt(i)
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

		UInt_64 Gui()
		{
			Ensure()
			Return g_gui
		}

		UInt_64 GuiCount()
		{
			Return 2
		}

		Char_8 *GuiAt(UInt_64 i)
		{
			If (i == 1)
				Return g_gui_gui
			Return g_gui_console
		}

		Char_8 *GuiLabel()
		{
			Ensure()
			Return GuiAt(g_gui)
		}

		UInt_64 GuiIndex()
		{
			Ensure()
			Return g_gui
		}

		Void SetGuiAt(UInt_64 i)
		{
			Ensure()
			g_gui = 0
			If (i == 1)
				g_gui = 1
			Return
		}

		UInt_64 GuiChoiceVisible()
		{
			Ensure()
			If (g_kind != 0)
				Return 0
			Char_8 *tp = TargetC()
			UInt_64 i = 0
			While (i < 16)
			{
				UInt_64 ca = tp[i]
				ca = ca & 255
				UInt_64 cb = g_tgt_win[i]
				cb = cb & 255
				If (ca != cb)
					Return 0
				If (ca == 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 KindCount()
		{
			Return 3
		}

		Char_8 *KindAt(UInt_64 i)
		{
			If (i == 1)
				Return g_kind_lib
			If (i == 2)
				Return g_kind_shared
			Return g_kind_exe
		}

		Char_8 *Kind()
		{
			Ensure()
			Return KindAt(g_kind)
		}

		Char_8 *KindKey()
		{
			Ensure()
			If (g_kind == 1)
				Return g_kind_lib_key
			If (g_kind == 2)
				Return g_kind_shared_key
			Return g_kind_exe_key
		}

		UInt_64 KindIndex()
		{
			Ensure()
			Return g_kind
		}

		Void SetKindAt(UInt_64 i)
		{
			Ensure()
			g_kind = 0
			If (i == 1)
				g_kind = 1
			Elif (i == 2)
				g_kind = 2
			Return
		}

		Char_8 *LinkSlot(UInt_64 i)
		{
			If (i >= g_links.Size())
			{
				g_pathbuf[0] = 0
				Return g_pathbuf
			}
			Str_8 *slots = g_links
			Char_8 *p = slots[i]
			Return p
		}

		Void ClearLinks()
		{
			Ensure()
			g_links.Clear()
			g_link_n = 0
			Return
		}

		Void AddLink(Char_8 *path)
		{
			Ensure()
			If (path == 0)
				Return
			If (path[0] == 0)
				Return
			If (g_link_n >= 16)
				Return
			Str_8 item
			item = path
			g_links.Push(item)
			g_link_n = g_links.Size()
			Return
		}

		UInt_64 CopyFileZ(Char_8 *src, Char_8 *dst)
		{
			Char_8 modeR[] = "rb"
			Char_8 modeW[] = "wb"
			UInt_64 in = fopen(src, modeR)
			If (in == 0)
				Return 1
			UInt_64 out = fopen(dst, modeW)
			If (out == 0)
			{
				fclose(in)
				Return 1
			}
			Char_8 buf[512]
			While (1)
			{
				UInt_64 n = fread(buf, 1, 512, in)
				If (n == 0)
					Break
				fwrite(buf, 1, n, out)
			}
			fclose(in)
			fclose(out)
			Return 0
		}

		Char_8 *BaseNameZ(Char_8 *path)
		{
			UInt_64 n = 0
			UInt_64 cut = 0
			While (n < 512)
			{
				UInt_64 ch = path[n]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch == 47)
					cut = n + 1
				If (ch == 92)
					cut = n + 1
				++n
			}
			Return path + cut
		}

		Void DirnameOut(Char_8 *out, UInt_64 cap)
		{
			CopyZ(out, OutC(), cap)
			UInt_64 n = ehs::Libc::StrLen(out)
			While (n != 0)
			{
				--n
				UInt_64 ch = out[n]
				ch = ch & 255
				If (ch == 47)
				{
					out[n] = 0
					Return
				}
				If (ch == 92)
				{
					out[n] = 0
					Return
				}
			}
			out[0] = 46
			out[1] = 0
			Return
		}

		Void CopySharedLinks()
		{
			Ensure()
			UInt_64 i = 0
			While (i < g_link_n)
			{
				Char_8 *src = LinkSlot(i)
				If (EndsWithZ(src, g_ext_dll) != 0)
				{
					CopySharedOne(src)
				}
				Elif (EndsWithZ(src, g_ext_so) != 0)
				{
					CopySharedOne(src)
				}
				Elif (EndsWithZ(src, g_ext_dylib) != 0)
				{
					CopySharedOne(src)
				}
				++i
			}
			Return
		}

		Void CopySharedOne(Char_8 *src)
		{
			DirnameOut(g_link_tmp, 512)
			UInt_64 n = ehs::Libc::StrLen(g_link_tmp)
			If (n + 1 >= 512)
				Return
			g_link_tmp[n] = 47
			g_link_tmp[n + 1] = 0
			UInt_64 m = ehs::Libc::StrLen(BaseNameZ(src))
			If (n + 1 + m + 1 >= 512)
				Return
			CopyZ(g_link_dst, g_link_tmp, 512)
			UInt_64 i = 0
			Char_8 *bn = BaseNameZ(src)
			While (i < m)
			{
				UInt_64 ch = bn[i]
				ch = ch & 255
				g_link_dst[n + 1 + i] = ch
				++i
			}
			g_link_dst[n + 1 + m] = 0
			If (ehs::Libc::StrCmp(src, g_link_dst) == 0)
				Return
			CopyFileZ(src, g_link_dst)
			Return
		}

		UInt_64 EndsWithZ(Char_8 *s, Char_8 *suf)
		{
			UInt_64 n = ehs::Libc::StrLen(s)
			UInt_64 m = ehs::Libc::StrLen(suf)
			If (m == 0)
				Return 1
			If (n < m)
				Return 0
			UInt_64 i = 0
			While (i < m)
			{
				UInt_64 a = s[n - m + i]
				UInt_64 b = suf[i]
				a = a & 255
				b = b & 255
				If (a >= 65)
				{
					If (a <= 90)
						a = a + 32
				}
				If (b >= 65)
				{
					If (b <= 90)
						b = b + 32
				}
				If (a != b)
					Return 0
				++i
			}
			Return 1
		}

		Void AppendOutExt(Char_8 *ext)
		{
			If (EndsWithZ(OutC(), ext) != 0)
				Return
			CopyZ(g_pathbuf, OutC(), 512)
			UInt_64 n = ehs::Libc::StrLen(g_pathbuf)
			UInt_64 m = ehs::Libc::StrLen(ext)
			If (n + m + 1 >= 512)
				Return
			UInt_64 i = 0
			While (i < m)
			{
				UInt_64 ch = ext[i]
				ch = ch & 255
				g_pathbuf[n + i] = ch
				++i
			}
			g_pathbuf[n + m] = 0
			g_out = g_pathbuf
			Return
		}

		Void ApplyKindOut()
		{
			Ensure()
			If (g_kind == 1)
			{
				AppendOutExt(g_ext_arclib)
				Return
			}
			If (g_kind != 2)
				Return
			Char_8 win[] = "windows"
			Char_8 mac[] = "macos"
			If (ehs::Libc::StrCmp(TargetC(), win) == 0)
				AppendOutExt(g_ext_dll)
			Elif (ehs::Libc::StrCmp(TargetC(), mac) == 0)
				AppendOutExt(g_ext_dylib)
			Else
				AppendOutExt(g_ext_so)
			Return
		}

		Void LockPaths(Char_8 *tools, Char_8 *heap)
		{
			Ensure()
			If (tools == 0)
				g_tools = ""
			Else
				g_tools = tools
			If (heap == 0)
				g_heap = ""
			Else
				g_heap = heap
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
				g_tools = e
				Return
			}
			Char_8 def[] = "ArctyxTools.exe"
			g_tools = def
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
				g_heap = e
				Return
			}
			Char_8 def[] = "Heap"
			g_heap = def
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
				g_pathbuf[i] = ch
				If (ch == 0)
					Break
				If (ch == 46)
					lastDot = i
				++i
			}
			If (lastDot != 18446744073709551615)
				g_pathbuf[lastDot] = 0
			Else
			{
				/* append .out */
				UInt_64 n = ehs::Libc::StrLen(g_pathbuf)
				If (n + 5 < 512)
				{
					g_pathbuf[n] = 46
					g_pathbuf[n + 1] = 111
					g_pathbuf[n + 2] = 117
					g_pathbuf[n + 3] = 116
					g_pathbuf[n + 4] = 0
				}
			}
			g_out = g_pathbuf
			Return
		}

		Void ResolveOut(Char_8 *src)
		{
			If (g_prefer_out.Len() != 0)
			{
				g_out = PreferC()
				g_prefer_out = ""
				ApplyKindOut()
				Return
			}
			ExeFromSrc(src)
			ApplyKindOut()
			Return
		}


		UInt_64 CmdLen(Char_8 *dst)
		{
			UInt_64 n = 0
			While (dst[n] != 0)
				++n
			Return n
		}

		Void AppendQuoted(Char_8 *dst, UInt_64 cap, Char_8 *src)
		{
			UInt_64 n = CmdLen(dst)
			If (n != 0)
			{
				If (n + 1 < cap)
				{
					dst[n] = 32
					++n
				}
			}
			If (n + 1 < cap)
			{
				dst[n] = 34
				++n
			}
			UInt_64 i = 0
			UInt_64 slashes = 0
			While (src[i] != 0)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				If (ch == 92)
					++slashes
				Else
				{
					If (ch == 34)
					{
						UInt_64 k = 0
						While (k < slashes)
						{
							If (n + 1 < cap)
							{
								dst[n] = 92
								++n
							}
							If (n + 1 < cap)
							{
								dst[n] = 92
								++n
							}
							++k
						}
						If (n + 1 < cap)
						{
							dst[n] = 92
							++n
						}
						If (n + 1 < cap)
						{
							dst[n] = 34
							++n
						}
					}
					Else
					{
						UInt_64 k = 0
						While (k < slashes)
						{
							If (n + 1 < cap)
							{
								dst[n] = 92
								++n
							}
							++k
						}
						If (n + 1 < cap)
						{
							dst[n] = ch
							++n
						}
					}
					slashes = 0
				}
				++i
			}
			UInt_64 t = 0
			While (t < slashes)
			{
				If (n + 1 < cap)
				{
					dst[n] = 92
					++n
				}
				If (n + 1 < cap)
				{
					dst[n] = 92
					++n
				}
				++t
			}
			If (n + 1 < cap)
			{
				dst[n] = 34
				++n
			}
			If (n < cap)
				dst[n] = 0
			Else
				dst[cap - 1] = 0
			Return
		}

		Void BuildCmd(Char_8 *dst, UInt_64 cap, UInt_64 argv)
		{
			dst[0] = 0
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			While (i < 64)
			{
				If (a[i] == 0)
					Return
				AppendQuoted(dst, cap, (Char_8 *)a[i])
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
			Char_8 cmd[4096]
			BuildCmd(cmd, 4096, argv)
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
			ehs::BuildLog::AppendZ(OutC())
			ehs::BuildLog::AppendZ(g_msg_comp_end)

			/* argv: tools, -g|--release, [--gui|--console], --executable|--library|--shared, --arch, arch, --target, target, --heap, heap, -o, out, [lib]*, src, NULL */
			UInt_64 argv = ehs::Libc::Malloc(512)
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			a[i] = ToolsC()
			++i
			If (g_debug != 0)
			{
				a[i] = g_flag_g
				++i
			}
			Else
			{
				a[i] = g_flag_rel
				++i
			}
			If (GuiChoiceVisible() != 0)
			{
				If (g_gui != 0)
				{
					a[i] = g_flag_gui
					++i
				}
				Else
				{
					a[i] = g_flag_con
					++i
				}
			}
			If (g_kind == 1)
			{
				a[i] = g_flag_lib
				++i
			}
			Elif (g_kind == 2)
			{
				a[i] = g_flag_shared
				++i
			}
			Else
			{
				a[i] = g_flag_exe
				++i
			}
			a[i] = g_flag_arch
			++i
			a[i] = ArchC()
			++i
			a[i] = g_flag_tgt
			++i
			a[i] = TargetC()
			++i
			a[i] = g_flag_heap
			++i
			a[i] = HeapC()
			++i
			a[i] = g_flag_o
			++i
			a[i] = OutC()
			++i
			UInt_64 li = 0
			While (li < g_link_n)
			{
				a[i] = LinkSlot(li)
				++i
				++li
			}
			a[i] = src
			++i
			a[i] = 0

			UInt_64 rc = RunCapture(ToolsC(), argv)
			ehs::Libc::Free(argv)
			If (rc == 0)
			{
				chmod(OutC(), 493)
				CopySharedLinks()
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

		/* Compile a project by passing the .arctyx to ArctyxTools. */
		UInt_64 CompileProject(Char_8 *path)
		{
			If (path == 0)
				Return CompileBuffer()
			If (path[0] == 0)
				Return CompileBuffer()
			If (ehs::Buffer::Modified() != 0)
				ehs::Buffer::Save()

			ehs::BuildLog::Init()
			ehs::BuildLog::Clear()
			g_has_exit = 0
			g_last_rc = 0
			ResolveTools()
			ResolveHeap()
			ResolveOut(path)
			If (g_kind == 0)
			{
				Char_8 win[] = "windows"
				If (ehs::Libc::StrCmp(TargetC(), win) == 0)
					AppendOutExt(g_ext_exe)
			}
			ehs::BuildLog::AppendZ(g_msg_comp)
			ehs::BuildLog::AppendZ(path)
			ehs::BuildLog::AppendZ(g_msg_arrow)
			ehs::BuildLog::AppendZ(OutC())
			ehs::BuildLog::AppendZ(g_msg_comp_end)

			/* argv: tools, -g|--release, [--gui|--console], --executable|--library|--shared, --arch, arch, --target, target, --heap, heap, -o, out, [lib]*, project.arctyx, NULL */
			UInt_64 argv = ehs::Libc::Malloc(512)
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			UInt_64 i = 0
			a[i] = ToolsC()
			++i
			If (g_debug != 0)
			{
				a[i] = g_flag_g
				++i
			}
			Else
			{
				a[i] = g_flag_rel
				++i
			}
			If (GuiChoiceVisible() != 0)
			{
				If (g_gui != 0)
				{
					a[i] = g_flag_gui
					++i
				}
				Else
				{
					a[i] = g_flag_con
					++i
				}
			}
			If (g_kind == 1)
			{
				a[i] = g_flag_lib
				++i
			}
			Elif (g_kind == 2)
			{
				a[i] = g_flag_shared
				++i
			}
			Else
			{
				a[i] = g_flag_exe
				++i
			}
			a[i] = g_flag_arch
			++i
			a[i] = ArchC()
			++i
			a[i] = g_flag_tgt
			++i
			a[i] = TargetC()
			++i
			a[i] = g_flag_heap
			++i
			a[i] = HeapC()
			++i
			a[i] = g_flag_o
			++i
			a[i] = OutC()
			++i
			UInt_64 li = 0
			While (li < g_link_n)
			{
				a[i] = LinkSlot(li)
				++i
				++li
			}
			a[i] = path
			++i
			a[i] = 0

			UInt_64 rc = RunCapture(ToolsC(), argv)
			ehs::Libc::Free(argv)
			If (rc == 0)
			{
				chmod(OutC(), 493)
				CopySharedLinks()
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
			If (g_prefer_out.Len() != 0)
			{
				g_out = PreferC()
				g_prefer_out = ""
			}
			If (g_kind == 0)
			{
				Char_8 win[] = "windows"
				If (ehs::Libc::StrCmp(TargetC(), win) == 0)
					AppendOutExt(g_ext_exe)
			}
			Else
				ApplyKindOut()
			If (g_out.Len() == 0)
			{
				ehs::OutLog::AppendZ(g_msg_no_out)
				Return 1
			}
			ehs::OutLog::Init()
			ehs::OutLog::Clear()
			g_has_exit = 0
			ehs::OutLog::AppendZ(g_msg_run)
			ehs::OutLog::AppendZ(OutC())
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
			a[0] = OutC()
			a[1] = 0
			UInt_64 proc = SpawnPiped(OutC(), argv, rfd, wfd)
			If (proc == 0)
			{
				/* Try with .exe when the project output omitted it. */
				Char_8 exe[520]
				CopyZ(exe, OutC(), 512)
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
