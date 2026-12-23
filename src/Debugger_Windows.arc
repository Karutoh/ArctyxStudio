/* Windows debug session. Launch/stop work; source mapping needs DWARF in the PE. */
#include "Libc.arc"
#include "Dwarf.arc"
#include "Breakpoints.arc"
#include "Build.arc"

Extern "kernel32.dll" UInt_32 CreateProcessA(Char_8 *app, Char_8 *cmd, UInt_64 pa, UInt_64 ta, UInt_32 inherit, UInt_32 flags, UInt_64 env, Char_8 *cwd, UInt_64 si, UInt_64 pi)
Extern "kernel32.dll" UInt_32 WaitForDebugEvent(UInt_64 event, UInt_32 ms)
Extern "kernel32.dll" UInt_32 ContinueDebugEvent(UInt_32 pid, UInt_32 tid, UInt_32 status)
Extern "kernel32.dll" UInt_32 TerminateProcess(UInt_64 handle, UInt_32 code)
Extern "kernel32.dll" UInt_32 CloseHandle(UInt_64 handle)
Extern "kernel32.dll" UInt_32 DebugActiveProcessStop(UInt_32 pid)
Extern "kernel32.dll" UInt_32 SetHandleInformation(UInt_64 handle, UInt_32 mask, UInt_32 flags)

Namespace ehs
{
	Namespace Debugger
	{
		UInt_64 ST_IDLE = 0
		UInt_64 ST_RUNNING = 1
		UInt_64 ST_STOPPED = 2

		UInt_64 g_state = 0
		UInt_64 g_pid = 0
		UInt_64 g_proc = 0
		UInt_64 g_tid = 0
		Char_8 g_exe[512]
		Char_8 g_msg[128]
		Char_8 g_empty[] = ""
		Char_8 g_lab_idle[] = "Idle"
		Char_8 g_lab_running[] = "Running"
		Char_8 g_lab_stopped[] = "Stopped"
		UInt_64 g_event[16]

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

		UInt_64 DwarfOk()
		{
			Return ehs::Dwarf::Loaded()
		}

		UInt_64 Bias()
		{
			Return 0
		}

		UInt_64 HaveRegs()
		{
			Return 0
		}

		UInt_64 Reg(UInt_64 idx)
		{
			Return 0
		}

		UInt_64 LocOk()
		{
			Return 0
		}

		UInt_64 LocLine()
		{
			Return 0
		}

		Char_8 *LocFile()
		{
			Return g_empty
		}

		UInt_64 StopOn()
		{
			Return 0
		}

		UInt_64 StopLine()
		{
			Return 0
		}

		UInt_64 TakeLocDirty()
		{
			Return 0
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
			Char_8 m[] = "Pause is not available in this Windows debug session"
			SetMsg(m)
			Return 1
		}

		UInt_64 DrainEvents(UInt_64 waitMs)
		{
			If (g_pid == 0)
				Return 0
			UInt_64 ev = g_event
			UInt_32 ok = WaitForDebugEvent(ev, waitMs)
			If (ok == 0)
				Return 0
			UInt_32 *w = (UInt_32 *)ev
			UInt_64 code = w[0]
			UInt_64 pid = w[1]
			UInt_64 tid = w[2]
			/* EXIT_PROCESS_DEBUG_EVENT = 5 */
			If (code == 5)
			{
				ContinueDebugEvent(pid, tid, 65538)
				If (g_proc != 0)
					CloseHandle(g_proc)
				g_proc = 0
				g_pid = 0
				g_state = ST_IDLE
				ehs::Build::FinishIoCapture(0)
				Char_8 m[] = "Process ended"
				SetMsg(m)
				Return 1
			}
			ContinueDebugEvent(pid, tid, 65538)
			Return 1
		}

		UInt_64 Poll()
		{
			If (g_state != ST_RUNNING)
				Return 0
			Return DrainEvents(0)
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
			If (ehs::Build::BeginIoCapture(g_exe) != 0)
			{
				Char_8 epipe[] = "console pipe failed"
				SetMsg(epipe)
				Return 1
			}
			UInt_64 wfd = ehs::Build::CaptureWriteFd()
			UInt_64 wh = FdHandle(wfd)
			If (wh != 0)
				SetHandleInformation(wh, 1, 1)
			UInt_64 si = ehs::Libc::Malloc(104)
			UInt_64 pi = ehs::Libc::Malloc(24)
			If (si == 0)
				Return 1
			ehs::Libc::Memset(si, 0, 104)
			ehs::Libc::Memset(pi, 0, 24)
			UInt_32 *sb = (UInt_32 *)si
			sb[0] = 104
			If (wh != 0)
			{
				sb[15] = 256
				UInt_64 *sp = (UInt_64 *)si
				sp[11] = wh
				sp[12] = wh
			}
			Char_8 cmd[520]
			cmd[0] = 34
			CopyZ(cmd + 1, g_exe, 512)
			UInt_64 cmdn = ehs::Libc::StrLen(cmd)
			If (cmdn + 1 < 520)
			{
				cmd[cmdn] = 34
				cmd[cmdn + 1] = 0
			}
			/* DEBUG_ONLY_THIS_PROCESS */
			UInt_32 ok = CreateProcessA(g_exe, cmd, 0, 0, 1, 2, 0, 0, si, pi)
			ehs::Libc::Free(si)
			If (ok == 0)
			{
				ehs::Libc::Free(pi)
				ehs::Build::AbortIoCapture()
				Char_8 fail[] = "Could not start debuggee"
				SetMsg(fail)
				Return 1
			}
			UInt_64 *pp = (UInt_64 *)pi
			g_proc = pp[0]
			CloseHandle(pp[1])
			UInt_32 *ids = (UInt_32 *)(pi + 16)
			g_pid = ids[0]
			g_tid = ids[1]
			ehs::Libc::Free(pi)
			ehs::Build::CaptureParentDone()
			g_state = ST_RUNNING
			Char_8 started[] = "Debugging"
			SetMsg(started)
			DrainEvents(200)
			Return 0
		}

		UInt_64 Cont()
		{
			If (g_pid == 0)
				Return 1
			g_state = ST_RUNNING
			Return 0
		}

		UInt_64 Stop()
		{
			If (g_proc != 0)
			{
				TerminateProcess(g_proc, 1)
				DrainEvents(200)
				CloseHandle(g_proc)
				g_proc = 0
			}
			If (g_pid != 0)
				DebugActiveProcessStop(g_pid)
			g_pid = 0
			g_state = ST_IDLE
			ehs::Build::AbortIoCapture()
			Char_8 m[] = "Stopped"
			SetMsg(m)
			Return 0
		}
	}
}
