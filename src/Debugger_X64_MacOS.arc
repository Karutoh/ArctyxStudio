/* macOS x64 debug session: DWARF lines, ptrace stop, and RIP mapping. */
#include "Libc.arc"
#include "Dwarf.arc"
#include "Breakpoints.arc"
#include "Build.arc"
#include "Debug.arc"

Extern "/usr/lib/libSystem.B.dylib" UInt_32 mach_task_self()
Extern "/usr/lib/libSystem.B.dylib" UInt_32 task_for_pid(UInt_32 task, UInt_32 pid, UInt_64 *outTask)
Extern "/usr/lib/libSystem.B.dylib" UInt_32 task_threads(UInt_32 task, UInt_64 *list, UInt_64 *count)
Extern "/usr/lib/libSystem.B.dylib" UInt_32 thread_get_state(UInt_32 thread, UInt_32 flavor, UInt_64 state, UInt_64 *count)
Extern "/usr/lib/libSystem.B.dylib" UInt_32 task_info(UInt_32 task, UInt_32 flavor, UInt_64 info, UInt_64 *count)

Namespace ehs
{
	Namespace Debugger
	{
		UInt_64 ST_IDLE = 0
		UInt_64 ST_RUNNING = 1
		UInt_64 ST_STOPPED = 2

		UInt_64 g_state = 0
		UInt_64 g_pid = 0
		UInt_64 g_rip = 0
		UInt_64 g_bias = 0
		UInt_64 g_pref = 0
		UInt_64 g_image_size = 0
		UInt_64 g_load = 0
		UInt_64 g_have_regs = 0
		UInt_64 g_loc_ok = 0
		UInt_64 g_loc_line = 0
		UInt_64 g_loc_dirty = 0
		UInt_64 g_stop_on = 0
		UInt_64 g_stop_line = 0
		Char_8 g_exe[512]
		Char_8 g_msg[128]
		Char_8 g_loc_file[256]
		Char_8 g_empty[] = ""
		Char_8 g_lab_idle[] = "Idle"
		Char_8 g_lab_running[] = "Running"
		Char_8 g_lab_stopped[] = "Stopped"

		Void SetMsg(Char_8 *s)
		{
			UInt_64 i = 0
			While (i + 1 < 128)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				g_msg[i] = ch
				If (ch == 0)
					Return
				++i
			}
			g_msg[127] = 0
			Return
		}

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

		UInt_64 Pid()
		{
			Return g_pid
		}

		Char_8 *Exe()
		{
			Return g_exe
		}

		Char_8 *Msg()
		{
			Return g_msg
		}

		Char_8 *Label()
		{
			If (g_state == ST_RUNNING)
				Return g_lab_running
			If (g_state == ST_STOPPED)
				Return g_lab_stopped
			Return g_lab_idle
		}

		UInt_64 IsRunning()
		{
			If (g_state == ST_RUNNING)
				Return 1
			Return 0
		}

		UInt_64 IsStopped()
		{
			If (g_state == ST_STOPPED)
				Return 1
			Return 0
		}

		UInt_64 Peek64(UInt_64 addr)
		{
			UInt_64 buf = ehs::Libc::Malloc(8)
			If (buf == 0)
				Return 0
			ehs::Debug::ReadMemory(g_pid, buf, addr, 8)
			UInt_64 *p = (UInt_64 *)buf
			UInt_64 v = p[0]
			ehs::Libc::Free(buf)
			Return v
		}

		Void ReadPreferred()
		{
			g_pref = 0
			g_image_size = 0
			Char_8 mode[] = "rb"
			UInt_64 fp = fopen(g_exe, mode)
			If (fp == 0)
				Return
			UInt_64 hdr = ehs::Libc::Malloc(32)
			If (hdr == 0)
			{
				fclose(fp)
				Return
			}
			UInt_64 n = fread(hdr, 1, 32, fp)
			fclose(fp)
			If (n < 32)
			{
				ehs::Libc::Free(hdr)
				Return
			}
			UInt_32 *w = (UInt_32 *)hdr
			UInt_64 magic = w[0]
			UInt_64 ncmds = w[4]
			UInt_64 sizeofcmds = w[5]
			ehs::Libc::Free(hdr)
			If (magic != 4277009103)
				Return
			fp = fopen(g_exe, mode)
			If (fp == 0)
				Return
			UInt_64 need = 32 + sizeofcmds
			UInt_64 buf = ehs::Libc::Malloc(need)
			If (buf == 0)
			{
				fclose(fp)
				Return
			}
			n = fread(buf, 1, need, fp)
			fclose(fp)
			If (n < need)
			{
				ehs::Libc::Free(buf)
				Return
			}
			UInt_8 *b = (UInt_8 *)buf
			UInt_64 off = 32
			UInt_64 c = 0
			While (c < ncmds)
			{
				UInt_64 cmd = b[off]
				cmd = cmd | (b[off + 1] * 256)
				cmd = cmd | (b[off + 2] * 65536)
				cmd = cmd | (b[off + 3] * 16777216)
				UInt_64 cmdsize = b[off + 4]
				cmdsize = cmdsize | (b[off + 5] * 256)
				cmdsize = cmdsize | (b[off + 6] * 65536)
				cmdsize = cmdsize | (b[off + 7] * 16777216)
				If (cmdsize < 8)
					Break
				If (cmd == 25)
				{
					UInt_64 name0 = b[off + 8]
					UInt_64 name1 = b[off + 9]
					UInt_64 name2 = b[off + 10]
					UInt_64 name3 = b[off + 11]
					UInt_64 name4 = b[off + 12]
					UInt_64 name5 = b[off + 13]
					If (name0 == 95)
					{
						If (name1 == 95)
						{
							If (name2 == 84)
							{
								If (name3 == 69)
								{
									If (name4 == 88)
									{
										If (name5 == 84)
										{
											UInt_64 *vm = (UInt_64 *)(buf + off + 24)
											g_pref = vm[0]
											g_image_size = vm[1]
										}
									}
								}
							}
						}
					}
				}
				off = off + cmdsize
				++c
			}
			ehs::Libc::Free(buf)
			Return
		}

		Void ComputeSlide()
		{
			g_bias = 0
			g_load = 0
			If (g_pref == 0)
				Return
			UInt_64 taskOut = ehs::Libc::Malloc(8)
			If (taskOut == 0)
				Return
			UInt_32 *tp = (UInt_32 *)taskOut
			tp[0] = 0
			UInt_32 kr = task_for_pid(mach_task_self(), g_pid, taskOut)
			UInt_32 task = tp[0]
			ehs::Libc::Free(taskOut)
			If (kr != 0)
				Return
			UInt_64 info = ehs::Libc::Malloc(24)
			UInt_64 count = ehs::Libc::Malloc(8)
			If (info == 0)
				Return
			ehs::Libc::Memset(info, 0, 24)
			UInt_32 *cp = (UInt_32 *)count
			cp[0] = 5
			kr = task_info(task, 17, info, count)
			UInt_64 *ip = (UInt_64 *)info
			UInt_64 infos = ip[0]
			ehs::Libc::Free(info)
			ehs::Libc::Free(count)
			If (kr != 0)
				Return
			If (infos == 0)
				Return
			UInt_64 array = Peek64(infos + 8)
			If (array == 0)
				Return
			g_load = Peek64(array)
			If (g_load >= g_pref)
				g_bias = g_load - g_pref
			Return
		}

		UInt_64 InImage(UInt_64 addr)
		{
			If (g_load == 0)
				Return 1
			If (addr < g_load)
				Return 0
			If (g_image_size != 0)
			{
				If (addr >= g_load + g_image_size)
					Return 0
			}
			Return 1
		}

		UInt_64 ReadRip()
		{
			UInt_64 taskOut = ehs::Libc::Malloc(8)
			If (taskOut == 0)
				Return 0
			UInt_32 *tp = (UInt_32 *)taskOut
			tp[0] = 0
			UInt_32 self = mach_task_self()
			UInt_32 kr = task_for_pid(self, g_pid, taskOut)
			UInt_32 task = tp[0]
			If (kr != 0)
			{
				ehs::Libc::Free(taskOut)
				Return 0
			}
			UInt_64 listOut = ehs::Libc::Malloc(8)
			UInt_64 countOut = ehs::Libc::Malloc(8)
			If (listOut == 0)
				Return 0
			UInt_32 *cp = (UInt_32 *)countOut
			cp[0] = 0
			kr = task_threads(task, listOut, countOut)
			UInt_64 *lp = (UInt_64 *)listOut
			UInt_64 list = lp[0]
			UInt_64 nthr = cp[0]
			ehs::Libc::Free(taskOut)
			If (kr != 0)
				Return 0
			If (nthr == 0)
				Return 0
			UInt_32 *threads = (UInt_32 *)list
			UInt_32 thr = threads[0]
			UInt_64 state = ehs::Libc::Malloc(336)
			If (state == 0)
				Return 0
			ehs::Libc::Memset(state, 0, 336)
			cp[0] = 42
			kr = thread_get_state(thr, 4, state, countOut)
			UInt_64 *regs = (UInt_64 *)state
			UInt_64 rip = regs[16]
			ehs::Libc::Free(state)
			ehs::Libc::Free(listOut)
			ehs::Libc::Free(countOut)
			If (kr != 0)
				Return 0
			Return rip
		}

		Void RefreshLocation()
		{
			g_loc_ok = 0
			g_loc_line = 0
			g_loc_file[0] = 0
			g_rip = ReadRip()
			If (g_rip != 0)
				g_have_regs = 1
			Else
				g_have_regs = 0
			If (g_have_regs == 0)
				Return
			UInt_64 ip = g_rip
			If (ip >= g_bias)
				ip = ip - g_bias
			UInt_64 rc, line = ehs::Dwarf::Lookup(ip, g_loc_file, 256)
			If (rc == 0)
			{
				g_loc_line = line
				If (g_loc_line == 0)
					g_loc_line = 1
				g_loc_ok = 1
				g_loc_dirty = 1
				g_stop_line = g_loc_line
				g_stop_on = 1
			}
			Return
		}

		UInt_64 DwarfOk()
		{
			Return ehs::Dwarf::Loaded()
		}

		UInt_64 Bias()
		{
			Return g_bias
		}

		UInt_64 HaveRegs()
		{
			Return g_have_regs
		}

		UInt_64 Reg(UInt_64 idx)
		{
			If (idx == 16)
				Return g_rip
			Return 0
		}

		UInt_64 LocOk()
		{
			Return g_loc_ok
		}

		UInt_64 LocLine()
		{
			Return g_loc_line
		}

		Char_8 *LocFile()
		{
			Return g_loc_file
		}

		UInt_64 StopOn()
		{
			Return g_stop_on
		}

		UInt_64 StopLine()
		{
			Return g_stop_line
		}

		UInt_64 TakeLocDirty()
		{
			UInt_64 d = g_loc_dirty
			g_loc_dirty = 0
			Return d
		}

		UInt_64 FrameCount()
		{
			Return 0
		}

		UInt_64 FrameSel()
		{
			Return 0
		}

		Char_8 *FrameLabel(UInt_64 i)
		{
			Return g_empty
		}

		Void SelectFrame(UInt_64 i)
		{
			Return
		}

		UInt_64 LocalCount()
		{
			Return 0
		}

		Char_8 *LocalType(UInt_64 i)
		{
			Return g_empty
		}

		Char_8 *LocalValue(UInt_64 i)
		{
			Return g_empty
		}

		Char_8 *WatchDisplayName(UInt_64 i)
		{
			Return g_empty
		}

		UInt_64 WatchViewCount()
		{
			Return LocalCount()
		}

		UInt_64 WatchViewLocal(UInt_64 row)
		{
			Return row
		}

		UInt_64 WatchViewDepth(UInt_64 row)
		{
			Return 0
		}

		UInt_64 WatchViewCanExpand(UInt_64 row)
		{
			Return 0
		}

		UInt_64 WatchViewExpanded(UInt_64 row)
		{
			Return 0
		}

		Char_8 *WatchViewName(UInt_64 row)
		{
			Return WatchDisplayName(row)
		}

		Char_8 *WatchViewType(UInt_64 row)
		{
			Return LocalType(row)
		}

		Char_8 *WatchViewValue(UInt_64 row)
		{
			Return LocalValue(row)
		}

		Void WatchViewToggle(UInt_64 row)
		{
			Return
		}

		UInt_64 LocalCanHeapSize(UInt_64 i)
		{
			Return 0
		}

		UInt_64 LocalIsParam(UInt_64 i)
		{
			Return 0
		}

		UInt_64 LocalIsManual(UInt_64 i)
		{
			Return 0
		}

		Char_8 *WatchSizeText(UInt_64 i)
		{
			Return g_empty
		}

		UInt_64 WatchDdCount(UInt_64 watchIndex)
		{
			Return 0
		}

		UInt_64 WatchDdTyAt(UInt_64 watchIndex, UInt_64 row)
		{
			Return 0
		}

		Char_8 *WatchDdLabel(UInt_64 tyId, UInt_64 watchIndex)
		{
			Return g_empty
		}

		UInt_64 WatchSetType(UInt_64 i, UInt_64 ty)
		{
			Return 1
		}

		UInt_64 WatchViewDdCount(UInt_64 viewRow)
		{
			Return WatchDdCount(WatchViewLocal(viewRow))
		}

		UInt_64 WatchViewDdTyAt(UInt_64 viewRow, UInt_64 row)
		{
			Return WatchDdTyAt(WatchViewLocal(viewRow), row)
		}

		Char_8 *WatchViewDdLabel(UInt_64 ty, UInt_64 viewRow)
		{
			Return WatchDdLabel(ty, WatchViewLocal(viewRow))
		}

		UInt_64 WatchViewSetType(UInt_64 viewRow, UInt_64 ty)
		{
			Return WatchSetType(WatchViewLocal(viewRow), ty)
		}

		UInt_64 WatchViewCanHeapSize(UInt_64 viewRow)
		{
			Return LocalCanHeapSize(WatchViewLocal(viewRow))
		}

		Char_8 *WatchViewSizeText(UInt_64 viewRow)
		{
			Return WatchSizeText(WatchViewLocal(viewRow))
		}

		UInt_64 WatchViewApplySize(UInt_64 viewRow, Char_8 *sizeText)
		{
			Return WatchApplySize(WatchViewLocal(viewRow), sizeText)
		}

		UInt_64 WatchAddByName(Char_8 *name)
		{
			Return 1
		}

		UInt_64 WatchApplySize(UInt_64 i, Char_8 *sizeText)
		{
			Return 1
		}

		UInt_64 WatchRemove(UInt_64 di)
		{
			Return 1
		}

		UInt_64 HitBp()
		{
			Return 0
		}

		UInt_64 ArmedCount()
		{
			Return 0
		}

		Void ClearAllBreakpoints()
		{
			ehs::Breakpoints::ClearAll()
			Return
		}

		Void SyncBreakpoints()
		{
			Return
		}

		UInt_64 StepPending()
		{
			Return 0
		}

		UInt_64 StepTick()
		{
			Return 0
		}

		UInt_64 StepInto()
		{
			Return Cont()
		}

		UInt_64 StepOver()
		{
			Return Cont()
		}

		UInt_64 Pause()
		{
			Char_8 m[] = "Pause is not available in this macOS debug session"
			SetMsg(m)
			Return 1
		}

		UInt_64 Poll()
		{
			If (g_state != ST_RUNNING)
				Return 0
			If (g_pid == 0)
				Return 0
			UInt_64 stbuf = ehs::Libc::Malloc(8)
			If (stbuf == 0)
				Return 0
			UInt_64 *st = (UInt_64 *)stbuf
			st[0] = 0
			/* WNOHANG | WUNTRACED */
			UInt_64 r = waitpid(g_pid, stbuf, 3)
			UInt_32 *sw = (UInt_32 *)stbuf
			UInt_64 status = sw[0]
			ehs::Libc::Free(stbuf)
			If (r == 0)
				Return 0
			If (r > 9223372036854775807)
				Return 0
			UInt_64 low = status & 255
			If (low == 127)
			{
				ComputeSlide()
				UInt_64 rip = ReadRip()
				If (InImage(rip) == 0)
				{
					ehs::Debug::Cont(g_pid, 0)
					Return 0
				}
				g_state = ST_STOPPED
				RefreshLocation()
				Char_8 stopped[] = "Stopped"
				SetMsg(stopped)
				Return 1
			}
			g_pid = 0
			g_state = ST_IDLE
			g_have_regs = 0
			g_loc_ok = 0
			ehs::Build::FinishIoCapture(0)
			Char_8 m[] = "Process ended"
			SetMsg(m)
			Return 1
		}

		UInt_64 Start(Char_8 *exe)
		{
			If (exe == 0)
			{
				Char_8 e0[] = "No executable — Build first"
				SetMsg(e0)
				Return 1
			}
			If (exe[0] == 0)
			{
				Char_8 e1[] = "No executable — Build first"
				SetMsg(e1)
				Return 1
			}
			If (g_pid != 0)
				Stop()
			CopyZ(g_exe, exe, 512)
			ehs::Dwarf::Load(g_exe)
			ReadPreferred()
			g_bias = 0
			g_load = 0
			g_rip = 0
			g_have_regs = 0
			g_loc_ok = 0
			g_loc_dirty = 0
			If (ehs::Build::BeginIoCapture(g_exe) != 0)
			{
				Char_8 epipe[] = "console pipe failed"
				SetMsg(epipe)
				Return 1
			}
			UInt_64 wfd = ehs::Build::CaptureWriteFd()
			UInt_64 argv = ehs::Libc::Malloc(16)
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			a[0] = g_exe
			a[1] = 0
			UInt_64 pid = fork()
			If (pid == 0)
			{
				If (wfd != 0)
				{
					dup2(wfd, 1)
					dup2(wfd, 2)
				}
				ehs::Debug::Ptrace(0, 0, 0, 0)
				execv(g_exe, argv)
				exit(127)
			}
			ehs::Libc::Free(argv)
			ehs::Build::CaptureParentDone()
			If (pid > 9223372036854775807)
			{
				ehs::Build::AbortIoCapture()
				Char_8 fail[] = "Could not start debuggee"
				SetMsg(fail)
				Return 1
			}
			g_pid = pid
			g_state = ST_RUNNING
			Char_8 started[] = "Debugging"
			SetMsg(started)
			UInt_64 stbuf = ehs::Libc::Malloc(8)
			If (stbuf != 0)
			{
				UInt_64 *st = (UInt_64 *)stbuf
				st[0] = 0
				waitpid(g_pid, stbuf, 2)
				UInt_32 *sw = (UInt_32 *)stbuf
				UInt_64 status = sw[0]
				ehs::Libc::Free(stbuf)
				If ((status & 255) == 127)
				{
					g_state = ST_STOPPED
					ComputeSlide()
					UInt_64 rip = ReadRip()
					UInt_64 hops = 0
					While (hops < 8)
					{
						If (InImage(rip) != 0)
							Break
						ehs::Debug::Cont(g_pid, 0)
						UInt_64 again = ehs::Libc::Malloc(8)
						If (again == 0)
							Break
						UInt_64 *ap = (UInt_64 *)again
						ap[0] = 0
						waitpid(g_pid, again, 2)
						ehs::Libc::Free(again)
						rip = ReadRip()
						++hops
					}
					RefreshLocation()
					Char_8 stopped[] = "Stopped"
					SetMsg(stopped)
				}
			}
			Return 0
		}

		UInt_64 Cont()
		{
			If (g_pid == 0)
				Return 1
			ehs::Debug::Cont(g_pid, 0)
			g_state = ST_RUNNING
			g_have_regs = 0
			Return 0
		}

		UInt_64 Stop()
		{
			If (g_pid != 0)
			{
				kill(g_pid, 9)
				UInt_64 stbuf = ehs::Libc::Malloc(8)
				If (stbuf != 0)
				{
					waitpid(g_pid, stbuf, 0)
					ehs::Libc::Free(stbuf)
				}
			}
			g_pid = 0
			g_state = ST_IDLE
			ehs::Build::AbortIoCapture()
			Char_8 m[] = "Stopped"
			SetMsg(m)
			Return 0
		}
	}
}
