/* Windows x64 debug session: stop, RIP, DWARF source lines, INT3 breakpoints. */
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
Extern "kernel32.dll" UInt_64 OpenThread(UInt_32 access, UInt_32 inherit, UInt_32 tid)
Extern "kernel32.dll" UInt_32 GetThreadContext(UInt_64 thread, UInt_64 context)
Extern "kernel32.dll" UInt_32 SetThreadContext(UInt_64 thread, UInt_64 context)
Extern "kernel32.dll" UInt_32 ReadProcessMemory(UInt_64 process, UInt_64 address, UInt_64 buffer, UInt_64 size, UInt_64 read)
Extern "kernel32.dll" UInt_32 WriteProcessMemory(UInt_64 process, UInt_64 address, UInt_64 buffer, UInt_64 size, UInt_64 written)
Extern "kernel32.dll" UInt_32 FlushInstructionCache(UInt_64 process, UInt_64 address, UInt_64 size)

Namespace ehs
{
	Namespace Debugger
	{
		UInt_64 ST_IDLE = 0
		UInt_64 ST_RUNNING = 1
		UInt_64 ST_STOPPED = 2
		UInt_64 BP_MAX = 64
		UInt_64 DBG_CONTINUE = 65538
		UInt_64 EX_BREAKPOINT = 2147483651
		UInt_64 EX_SINGLE_STEP = 2147483652

		UInt_64 g_state = 0
		UInt_64 g_pid = 0
		UInt_64 g_proc = 0
		UInt_64 g_tid = 0
		UInt_64 g_stop_tid = 0
		UInt_64 g_pending = 0
		UInt_64 g_base = 0
		UInt_64 g_bias = 0
		UInt_64 g_rip = 0
		UInt_64 g_have_regs = 0
		UInt_64 g_loc_ok = 0
		UInt_64 g_loc_line = 0
		UInt_64 g_loc_dirty = 0
		UInt_64 g_stop_on = 0
		UInt_64 g_stop_line = 0
		UInt_64 g_bp_hit = 64
		UInt_64 g_step_restore = 0
		UInt_64 g_event = 0
		UInt_64 g_image_end = 0
		UInt_64 g_entry = 0
		UInt_64 g_entry_orig = 0
		UInt_64 g_entry_on = 0
		UInt_64 g_sys_bp = 0
		UInt_64 g_bp_addr = 0
		UInt_64 g_bp_orig = 0
		UInt_64 g_bp_on = 0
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
				if (ch == 0)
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
				if (ch == 0)
					Return
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		UInt_64 EnsureMem()
		{
			if (g_event == 0)
				g_event = Libc.Malloc(256)
			if (g_bp_addr == 0)
				g_bp_addr = Libc.Malloc(BP_MAX * 8)
			if (g_bp_orig == 0)
				g_bp_orig = Libc.Malloc(BP_MAX * 8)
			if (g_bp_on == 0)
				g_bp_on = Libc.Malloc(BP_MAX * 8)
			if (g_event == 0)
				Return 0
			if (g_bp_addr == 0)
				Return 0
			Return 1
		}

		UInt_64 BpAddr(UInt_64 i)
		{
			UInt_64 *a = (UInt_64 *)g_bp_addr
			Return a[i]
		}

		Void SetBpAddr(UInt_64 i, UInt_64 v)
		{
			UInt_64 *a = (UInt_64 *)g_bp_addr
			a[i] = v
			Return
		}

		UInt_64 BpOrig(UInt_64 i)
		{
			UInt_64 *a = (UInt_64 *)g_bp_orig
			Return a[i]
		}

		Void SetBpOrig(UInt_64 i, UInt_64 v)
		{
			UInt_64 *a = (UInt_64 *)g_bp_orig
			a[i] = v
			Return
		}

		UInt_64 BpOn(UInt_64 i)
		{
			UInt_64 *a = (UInt_64 *)g_bp_on
			Return a[i]
		}

		Void SetBpOn(UInt_64 i, UInt_64 v)
		{
			UInt_64 *a = (UInt_64 *)g_bp_on
			a[i] = v
			Return
		}

		UInt_64 ReadByte(UInt_64 addr)
		{
			UInt_64 buf = Libc.Malloc(8)
			if (buf == 0)
				Return 0
			UInt_64 got = Libc.Malloc(8)
			UInt_8 *b = (UInt_8 *)buf
			b[0] = 0
			UInt_32 ok = ReadProcessMemory(g_proc, addr, buf, 1, got)
			UInt_64 v = b[0]
			v = v & 255
			Libc.Free(buf)
			if (got != 0)
				Libc.Free(got)
			if (ok == 0)
				Return 0
			Return v
		}

		UInt_64 WriteByte(UInt_64 addr, UInt_64 value)
		{
			UInt_64 buf = Libc.Malloc(8)
			if (buf == 0)
				Return 1
			UInt_8 *b = (UInt_8 *)buf
			UInt_64 v = value & 255
			b[0] = v
			UInt_64 wrote = Libc.Malloc(8)
			UInt_32 ok = WriteProcessMemory(g_proc, addr, buf, 1, wrote)
			FlushInstructionCache(g_proc, addr, 1)
			Libc.Free(buf)
			if (wrote != 0)
				Libc.Free(wrote)
			if (ok == 0)
				Return 1
			Return 0
		}

		UInt_64 CtxBuf()
		{
			UInt_64 raw = Libc.Malloc(1264)
			if (raw == 0)
				Return 0
			Libc.Memset(raw, 0, 1264)
			UInt_64 ctx = raw
			UInt_64 mis = ctx & 15
			if (mis != 0)
				ctx = ctx + (16 - mis)
			Return ctx
		}

		UInt_64 ReadRip(UInt_64 tid)
		{
			UInt_64 th = OpenThread(2097151, 0, tid)
			if (th == 0)
				Return 0
			UInt_64 ctx = CtxBuf()
			if (ctx == 0)
			{
				CloseHandle(th)
				Return 0
			}
			UInt_32 *cf = (UInt_32 *)(ctx + 48)
			cf[0] = 1048607
			UInt_32 ok = GetThreadContext(th, ctx)
			UInt_64 *rp = (UInt_64 *)(ctx + 248)
			UInt_64 rip = rp[0]
			CloseHandle(th)
			if (ok == 0)
				Return 0
			Return rip
		}

		UInt_64 WriteRipFlags(UInt_64 tid, UInt_64 rip, UInt_64 setTrap, UInt_64 clearTrap)
		{
			UInt_64 th = OpenThread(2097151, 0, tid)
			if (th == 0)
				Return 1
			UInt_64 ctx = CtxBuf()
			if (ctx == 0)
			{
				CloseHandle(th)
				Return 1
			}
			UInt_32 *cf = (UInt_32 *)(ctx + 48)
			cf[0] = 1048607
			UInt_32 ok = GetThreadContext(th, ctx)
			if (ok == 0)
			{
				CloseHandle(th)
				Return 1
			}
			UInt_64 *rp = (UInt_64 *)(ctx + 248)
			if (rip != 0)
				rp[0] = rip
			UInt_32 *fl = (UInt_32 *)(ctx + 68)
			UInt_64 flags = fl[0]
			if (setTrap != 0)
				flags = flags | 256
			if (clearTrap != 0)
				flags = flags & 18446744073709551359
			fl[0] = flags
			ok = SetThreadContext(th, ctx)
			CloseHandle(th)
			if (ok == 0)
				Return 1
			Return 0
		}

		UInt_64 InImage(UInt_64 addr)
		{
			if (g_base == 0)
				Return 0
			if (addr < g_base)
				Return 0
			if (g_image_end != 0)
			{
				if (addr >= g_image_end)
					Return 0
			}
			Return 1
		}

		Void ComputeBias()
		{
			g_bias = 0
			g_image_end = 0
			g_entry = 0
			if (g_base == 0)
				Return
			Char_8 mode[] = "rb"
			UInt_64 fp = fopen(g_exe, mode)
			if (fp == 0)
				Return
			UInt_64 hdr = Libc.Malloc(128)
			if (hdr == 0)
			{
				fclose(fp)
				Return
			}
			UInt_64 n = fread(hdr, 1, 128, fp)
			fclose(fp)
			if (n < 64)
			{
				Libc.Free(hdr)
				Return
			}
			UInt_8 *b = (UInt_8 *)hdr
			if (b[0] != 77)
			{
				Libc.Free(hdr)
				Return
			}
			UInt_64 lfanew = b[60]
			lfanew = lfanew | (b[61] * 256)
			lfanew = lfanew | (b[62] * 65536)
			lfanew = lfanew | (b[63] * 16777216)
			Libc.Free(hdr)
			fp = fopen(g_exe, mode)
			if (fp == 0)
				Return
			UInt_64 need = lfanew + 56
			UInt_64 buf = Libc.Malloc(need)
			if (buf == 0)
			{
				fclose(fp)
				Return
			}
			n = fread(buf, 1, need, fp)
			fclose(fp)
			if (n < need)
			{
				Libc.Free(buf)
				Return
			}
			UInt_8 *p = (UInt_8 *)buf
			UInt_64 pref = 0
			UInt_64 i = 0
			UInt_64 at = lfanew + 48
			While (i < 8)
			{
				UInt_64 ch = p[at + i]
				ch = ch & 255
				UInt_64 sh = ch
				UInt_64 k = 0
				While (k < i)
				{
					sh = sh * 256
					++k
				}
				pref = pref | sh
				++i
			}
			Libc.Free(buf)
			if (g_base >= pref)
				g_bias = g_base - pref
			fp = fopen(g_exe, mode)
			if (fp == 0)
				Return
			need = lfanew + 88
			buf = Libc.Malloc(need)
			if (buf == 0)
			{
				fclose(fp)
				Return
			}
			n = fread(buf, 1, need, fp)
			fclose(fp)
			if (n < need)
			{
				Libc.Free(buf)
				Return
			}
			p = (UInt_8 *)buf
			UInt_64 entryRva = 0
			UInt_64 imageSize = 0
			i = 0
			at = lfanew + 40
			While (i < 4)
			{
				UInt_64 ch = p[at + i]
				ch = ch & 255
				UInt_64 sh = ch
				UInt_64 k = 0
				While (k < i)
				{
					sh = sh * 256
					++k
				}
				entryRva = entryRva | sh
				++i
			}
			i = 0
			at = lfanew + 80
			While (i < 4)
			{
				UInt_64 ch = p[at + i]
				ch = ch & 255
				UInt_64 sh = ch
				UInt_64 k = 0
				While (k < i)
				{
					sh = sh * 256
					++k
				}
				imageSize = imageSize | sh
				++i
			}
			Libc.Free(buf)
			g_entry = g_base + entryRva
			if (imageSize != 0)
				g_image_end = g_base + imageSize
			Return
		}

		Void RefreshLocation()
		{
			g_loc_ok = 0
			g_loc_line = 0
			g_loc_file[0] = 0
			if (g_have_regs == 0)
				Return
			UInt_64 ip = g_rip
			if (ip >= g_bias)
				ip = ip - g_bias
			UInt_64 rc, line = Dwarf.Lookup(ip, g_loc_file, 256)
			if (rc == 0)
			{
				g_loc_line = line
				if (g_loc_line == 0)
					g_loc_line = 1
				g_loc_ok = 1
				g_loc_dirty = 1
				g_stop_line = g_loc_line
				g_stop_on = 1
			}
			Return
		}

		UInt_64 FindBp(UInt_64 addr)
		{
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				if (BpOn(i) != 0)
				{
					if (BpAddr(i) == addr)
						Return i
				}
				++i
			}
			Return BP_MAX
		}

		Void DisarmBreakpoints()
		{
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				if (BpOn(i) != 0)
				{
					WriteByte(BpAddr(i), BpOrig(i))
					SetBpOn(i, 0)
				}
				++i
			}
			Return
		}

		Void ArmEntry()
		{
			if (g_entry == 0)
				Return
			if (g_entry_on != 0)
				Return
			UInt_64 orig = ReadByte(g_entry)
			if (orig == 204)
				Return
			if (WriteByte(g_entry, 204) != 0)
				Return
			g_entry_orig = orig
			g_entry_on = 1
			Return
		}

		Void DisarmEntry()
		{
			if (g_entry_on == 0)
				Return
			WriteByte(g_entry, g_entry_orig)
			g_entry_on = 0
			Return
		}

		Void ArmBreakpoints()
		{
			if (g_proc == 0)
				Return
			DisarmBreakpoints()
			UInt_64 n = Breakpoints.Count()
			UInt_64 i = 0
			While (i < n)
			{
				Char_8 *path = Breakpoints.PathAt(i)
				UInt_64 line = Breakpoints.LineAt(i)
				UInt_64 rc = 1
				UInt_64 fileA = 0
				if (path != 0)
					rc, fileA = Dwarf.AddrForLine(path, line)
				if (rc != 0)
				{
					Char_8 miss[] = "bp resolve failed"
					SetMsg(miss)
				}
				elif (fileA == 0)
				{
					Char_8 zero[] = "bp address 0"
					SetMsg(zero)
				}
				else
				{
					UInt_64 addr = fileA + g_bias
					UInt_64 orig = ReadByte(addr)
					if (orig == 204)
					{
						Char_8 already[] = "bp already int3"
						SetMsg(already)
					}
					elif (WriteByte(addr, 204) != 0)
					{
						Char_8 wr[] = "bp write failed"
						SetMsg(wr)
					}
					else
					{
						SetBpAddr(i, addr)
						SetBpOrig(i, orig)
						SetBpOn(i, 1)
					}
				}
				++i
			}
			Return
		}

		Void NoteStop(UInt_64 tid)
		{
			g_tid = tid
			g_stop_tid = tid
			g_pending = 1
			g_rip = ReadRip(tid)
			if (g_rip != 0)
				g_have_regs = 1
			else
				g_have_regs = 0
			UInt_64 hit = BP_MAX
			if (g_rip != 0)
			{
				hit = FindBp(g_rip)
				if (hit >= BP_MAX)
					hit = FindBp(g_rip - 1)
			}
			g_bp_hit = hit
			if (hit < BP_MAX)
			{
				if (g_rip != BpAddr(hit))
					WriteRipFlags(tid, BpAddr(hit), 0, 0)
				g_rip = BpAddr(hit)
				WriteByte(BpAddr(hit), BpOrig(hit))
				SetBpOn(hit, 0)
				g_stop_line = Breakpoints.LineAt(hit)
				g_stop_on = 1
			}
			RefreshLocation()
			if (hit < BP_MAX)
			{
				g_stop_line = Breakpoints.LineAt(hit)
				g_stop_on = 1
			}
			ArmBreakpoints()
			DisarmEntry()
			g_state = ST_STOPPED
			Char_8 m[] = "Stopped"
			SetMsg(m)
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
			if (g_state == ST_RUNNING)
				Return g_lab_running
			if (g_state == ST_STOPPED)
				Return g_lab_stopped
			Return g_lab_idle
		}

		UInt_64 IsRunning()
		{
			if (g_state == ST_RUNNING)
				Return 1
			Return 0
		}

		UInt_64 IsStopped()
		{
			if (g_state == ST_STOPPED)
				Return 1
			Return 0
		}

		UInt_64 DwarfOk()
		{
			Return Dwarf.Loaded()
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
			if (idx == 16)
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
			Return g_bp_hit
		}

		UInt_64 ArmedCount()
		{
			UInt_64 n = 0
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				if (BpOn(i) != 0)
					n = n + 1
				++i
			}
			Return n
		}

		Void ClearAllBreakpoints()
		{
			if (g_state == ST_STOPPED)
				DisarmBreakpoints()
			Breakpoints.ClearAll()
			Return
		}

		Void SyncBreakpoints()
		{
			if (g_state == ST_STOPPED)
				ArmBreakpoints()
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
			if (g_pid == 0)
				Return 0
			if (g_state == ST_STOPPED)
				Return 0
			if (EnsureMem() == 0)
				Return 0
			UInt_32 ok = WaitForDebugEvent(g_event, waitMs)
			if (ok == 0)
				Return 0
			UInt_32 *w = (UInt_32 *)g_event
			UInt_64 code = w[0]
			UInt_64 pid = w[1]
			UInt_64 tid = w[2]
			if (code == 5)
			{
				ContinueDebugEvent(pid, tid, DBG_CONTINUE)
				if (g_proc != 0)
					CloseHandle(g_proc)
				g_proc = 0
				g_pid = 0
				g_pending = 0
				g_state = ST_IDLE
				g_have_regs = 0
				g_loc_ok = 0
				Build.FinishIoCapture(0)
				Char_8 m[] = "Process ended"
				SetMsg(m)
				Return 1
			}
			if (code == 3)
			{
				UInt_64 *bp = (UInt_64 *)(g_event + 40)
				g_base = bp[0]
				ComputeBias()
				g_sys_bp = 0
				ContinueDebugEvent(pid, tid, DBG_CONTINUE)
				Return 1
			}
			if (code == 1)
			{
				UInt_32 *ex = (UInt_32 *)(g_event + 16)
				UInt_64 exc = ex[0]
				if (exc == EX_SINGLE_STEP)
				{
					if (g_step_restore != 0)
					{
						WriteRipFlags(tid, 0, 0, 1)
						g_step_restore = 0
						ArmBreakpoints()
						ContinueDebugEvent(pid, tid, DBG_CONTINUE)
						Return 1
					}
					NoteStop(tid)
					Return 1
				}
				if (exc == EX_BREAKPOINT)
				{
					UInt_64 rip = ReadRip(tid)
					if (g_sys_bp == 0)
					{
						if (InImage(rip) == 0)
						{
							g_sys_bp = 1
							ArmBreakpoints()
							ArmEntry()
							ContinueDebugEvent(pid, tid, DBG_CONTINUE)
							Return 1
						}
					}
					if (g_entry_on != 0)
					{
						if (rip == g_entry)
							DisarmEntry()
						elif (rip == g_entry + 1)
						{
							WriteRipFlags(tid, g_entry, 0, 0)
							DisarmEntry()
						}
					}
					NoteStop(tid)
					Return 1
				}
			}
			ContinueDebugEvent(pid, tid, DBG_CONTINUE)
			Return 1
		}

		UInt_64 Poll()
		{
			if (g_state != ST_RUNNING)
				Return 0
			Return DrainEvents(0)
		}

		UInt_64 Start(Char_8 *exe)
		{
			if (exe == 0)
			{
				Char_8 e0[] = "No executable — Build first"
				SetMsg(e0)
				Return 1
			}
			if (exe[0] == 0)
			{
				Char_8 e1[] = "No executable — Build first"
				SetMsg(e1)
				Return 1
			}
			if (g_pid != 0)
				Stop()
			if (EnsureMem() == 0)
				Return 1
			CopyZ(g_exe, exe, 512)
			Dwarf.Load(g_exe)
			g_base = 0
			g_bias = 0
			g_rip = 0
			g_have_regs = 0
			g_loc_ok = 0
			g_loc_dirty = 0
			g_pending = 0
			g_bp_hit = 64
			g_step_restore = 0
			g_sys_bp = 0
			g_entry_on = 0
			if (Build.BeginIoCapture(g_exe) != 0)
			{
				Char_8 epipe[] = "console pipe failed"
				SetMsg(epipe)
				Return 1
			}
			UInt_64 wfd = Build.CaptureWriteFd()
			UInt_64 wh = FdHandle(wfd)
			if (wh != 0)
				SetHandleInformation(wh, 1, 1)
			UInt_64 si = Libc.Malloc(104)
			UInt_64 pi = Libc.Malloc(24)
			if (si == 0)
				Return 1
			Libc.Memset(si, 0, 104)
			Libc.Memset(pi, 0, 24)
			UInt_32 *sb = (UInt_32 *)si
			sb[0] = 104
			if (wh != 0)
			{
				sb[15] = 256
				UInt_64 *sp = (UInt_64 *)si
				sp[11] = wh
				sp[12] = wh
			}
			Char_8 cmd[512]
			CopyZ(cmd, g_exe, 512)
			UInt_32 ok = CreateProcessA(g_exe, cmd, 0, 0, 1, 2, 0, 0, si, pi)
			Libc.Free(si)
			if (ok == 0)
			{
				Libc.Free(pi)
				Build.AbortIoCapture()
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
			Libc.Free(pi)
			Build.CaptureParentDone()
			g_state = ST_RUNNING
			Char_8 started[] = "Debugging"
			SetMsg(started)
			UInt_64 n = 0
			While (n < 80)
			{
				if (g_state != ST_RUNNING)
					Break
				DrainEvents(50)
				++n
			}
			Return 0
		}

		UInt_64 Cont()
		{
			if (g_pid == 0)
				Return 1
			if (g_pending != 0)
			{
				if (g_bp_hit < BP_MAX)
				{
					WriteRipFlags(g_stop_tid, BpAddr(g_bp_hit), 1, 0)
					g_step_restore = 1
				}
				ContinueDebugEvent(g_pid, g_stop_tid, DBG_CONTINUE)
				g_pending = 0
			}
			g_state = ST_RUNNING
			g_have_regs = 0
			Return 0
		}

		UInt_64 Stop()
		{
			if (g_pending != 0)
			{
				ContinueDebugEvent(g_pid, g_stop_tid, DBG_CONTINUE)
				g_pending = 0
			}
			if (g_proc != 0)
			{
				TerminateProcess(g_proc, 1)
				g_state = ST_RUNNING
				DrainEvents(200)
				CloseHandle(g_proc)
				g_proc = 0
			}
			if (g_pid != 0)
				DebugActiveProcessStop(g_pid)
			g_pid = 0
			g_state = ST_IDLE
			g_have_regs = 0
			Build.AbortIoCapture()
			Char_8 m[] = "Stopped"
			SetMsg(m)
			Return 0
		}
	}
}
