/* ptrace debug session — launch, continue, step, pause, stop + DWARF location. */
#include "Libc.arc"
#include "Dwarf.arc"
#include "Breakpoints.arc"
#include "../../../Arctyx/std/linux/Debug.arc"

Namespace ehs
{
	Namespace Debugger
	{
		Const UInt_64 ST_IDLE = 0
		Const UInt_64 ST_STOPPED = 1
		Const UInt_64 ST_RUNNING = 2
		Const UInt_64 WNOHANG = 1
		Const UInt_64 SIGSTOP = 19
		Const UInt_64 SIGKILL = 9
		Const UInt_64 SIGTRAP = 5
		Const UInt_64 REGS_BYTES = 216
		/* user_regs_struct qword count we keep (through gs). */
		Const UInt_64 REG_WORDS = 27
		Const UInt_64 REG_R15 = 0
		Const UInt_64 REG_R14 = 1
		Const UInt_64 REG_R13 = 2
		Const UInt_64 REG_R12 = 3
		Const UInt_64 REG_RBP = 4
		Const UInt_64 REG_RBX = 5
		Const UInt_64 REG_R11 = 6
		Const UInt_64 REG_R10 = 7
		Const UInt_64 REG_R9 = 8
		Const UInt_64 REG_R8 = 9
		Const UInt_64 REG_RAX = 10
		Const UInt_64 REG_RCX = 11
		Const UInt_64 REG_RDX = 12
		Const UInt_64 REG_RSI = 13
		Const UInt_64 REG_RDI = 14
		Const UInt_64 REG_ORIG_RAX = 15
		Const UInt_64 REG_RIP = 16
		Const UInt_64 REG_CS = 17
		Const UInt_64 REG_EFLAGS = 18
		Const UInt_64 REG_RSP = 19
		Const UInt_64 REG_SS = 20
		Const UInt_64 BP_MAX = 64
		Const UInt_64 BP_NONE = 64
		Const UInt_64 FRAME_MAX = 32
		Const UInt_64 LOCAL_MAX = 64
		Const UInt_64 LOCAL_NAME_CAP = 64
		Const UInt_64 FRAME_LAB_CAP = 96
		Const UInt_64 WATCH_MAX = 64
		Const UInt_64 WATCH_AUTO = 0
		Const UInt_64 WATCH_MANUAL = 1
		/* Async source-step (driven from Ui.Tick — never block the Wayland loop). */
		Const UInt_64 STEP_NONE = 0
		Const UInt_64 STEP_INTO = 1
		Const UInt_64 STEP_OVER = 2

		UInt_64 g_state = 0
		UInt_64 g_pid = 0
		UInt_64 g_rip = 0
		UInt_64 g_bias = 0
		UInt_64 g_have_regs = 0
		UInt_64 g_regs[27]
		/* Call stack (RBP chain) + selected frame for locals watchlist.
		   Frame RIP/RBP live on the heap — global UInt_64[] loads are unreliable
		   (same class of bug as BP addr arrays; stack showed 0x21 garbage). */
		UInt_64 g_frame_rip_heap = 0
		UInt_64 g_frame_rbp_heap = 0
		UInt_64 g_frame_n = 0
		UInt_64 g_frame_sel = 0
		UInt_64 g_frames_dirty = 0
		Char_8 g_frame_lab[3072]
		/* Display watchlist (autos for selected frame + pinned manuals). */
		UInt_64 g_local_n = 0
		Char_8 g_local_name[4096]
		Char_8 g_local_val[1536]
		UInt_64 g_local_param[64]
		UInt_64 g_local_kind[64]
		/* Pinned watches survive frame switches (heap for UInt_64 slots). */
		UInt_64 g_man_n = 0
		Char_8 g_man_name[4096]
		UInt_64 g_man_frame_heap = 0
		UInt_64 g_man_off_heap = 0
		UInt_64 g_man_size_heap = 0
		UInt_64 g_man_param[64]
		/* Scratch for Extern DWARF calls — stack buffers are unreliable. */
		Char_8 g_fn_scratch[128]
		Char_8 g_file_scratch[256]
		/* Heap mirror of user_regs_struct — filled by GETREGS; Reg()/WriteRegs use this. */
		UInt_64 g_regs_heap = 0
		/* Last wait4 status from WaitChild (heap slot — stack out-params are unreliable). */
		UInt_64 g_wait_status = 0
		UInt_64 g_loc_ok = 0
		UInt_64 g_loc_line = 0
		UInt_64 g_loc_dirty = 0
		/* Sticky editor stop line — survives path-match failures. */
		UInt_64 g_stop_on = 0
		UInt_64 g_stop_line = 0
		Char_8 g_loc_file[256]
		Char_8 g_msg[96]
		Char_8 g_exe[512]
		/* Armed software breakpoints (parallel to Breakpoints list indices).
		   File/runtime addrs live on the heap — global UInt_64[] loads have
		   been observed to feed garbage into Syscall/Ptrace. */
		UInt_64 g_bp_file_addr_heap = 0
		UInt_64 g_bp_addr_heap = 0
		UInt_64 g_bp_orig_heap = 0
		UInt_64 g_bp_has[64]
		UInt_64 g_bp_ins[64]
		UInt_64 g_bp_hit = 64
		UInt_64 g_step_kind = 0
		UInt_64 g_step_start_ok = 0
		UInt_64 g_step_start_line = 0
		UInt_64 g_step_start_rip = 0
		UInt_64 g_step_guard = 0
		Char_8 g_step_start_file[256]
		/* One-shot RunTo while async stepping. */
		UInt_64 g_runto_active = 0
		UInt_64 g_runto_addr = 0
		UInt_64 g_runto_temp = 0
		UInt_64 g_runto_orig = 0

		UInt_64 EnsureBpHeaps()
		{
			if (g_bp_file_addr_heap == 0)
			{
				g_bp_file_addr_heap = Libc.Malloc(512)
				if (g_bp_file_addr_heap == 0)
					Return 1
				Libc.Memset(g_bp_file_addr_heap, 0, 512)
			}
			if (g_bp_addr_heap == 0)
			{
				g_bp_addr_heap = Libc.Malloc(512)
				if (g_bp_addr_heap == 0)
					Return 1
				Libc.Memset(g_bp_addr_heap, 0, 512)
			}
			if (g_bp_orig_heap == 0)
			{
				g_bp_orig_heap = Libc.Malloc(512)
				if (g_bp_orig_heap == 0)
					Return 1
				Libc.Memset(g_bp_orig_heap, 0, 512)
			}
			Return 0
		}

		UInt_64 BpFileAddr(UInt_64 i)
		{
			if (EnsureBpHeaps() != 0)
				Return 0
			UInt_64 *p = (UInt_64 *)g_bp_file_addr_heap
			Return p[i]
		}

		Void SetBpFileAddr(UInt_64 i, UInt_64 v)
		{
			if (EnsureBpHeaps() != 0)
				Return
			UInt_64 *p = (UInt_64 *)g_bp_file_addr_heap
			p[i] = v
			Return
		}

		UInt_64 BpAddr(UInt_64 i)
		{
			if (EnsureBpHeaps() != 0)
				Return 0
			UInt_64 *p = (UInt_64 *)g_bp_addr_heap
			Return p[i]
		}

		Void SetBpAddr(UInt_64 i, UInt_64 v)
		{
			if (EnsureBpHeaps() != 0)
				Return
			UInt_64 *p = (UInt_64 *)g_bp_addr_heap
			p[i] = v
			Return
		}

		UInt_64 BpOrig(UInt_64 i)
		{
			if (EnsureBpHeaps() != 0)
				Return 0
			UInt_64 *p = (UInt_64 *)g_bp_orig_heap
			Return p[i]
		}

		Void SetBpOrig(UInt_64 i, UInt_64 v)
		{
			if (EnsureBpHeaps() != 0)
				Return
			UInt_64 *p = (UInt_64 *)g_bp_orig_heap
			p[i] = v
			Return
		}

		Char_8 g_lab_idle[] = "idle"
		Char_8 g_lab_stopped[] = "paused"
		Char_8 g_lab_running[] = "running"
		Char_8 g_mode_r[] = "r"
		Char_8 g_mode_rb[] = "rb"

		/* wait4 into a heap word; returns waitpid result. Status in g_wait_status. */
		UInt_64 WaitChild(UInt_64 pid, UInt_64 options)
		{
			g_wait_status = 0
			UInt_64 buf = Libc.Malloc(8)
			if (buf == 0)
				Return 0
			UInt_64 *st = (UInt_64 *)buf
			st[0] = 0
			UInt_64 r = Debug.WaitPid(pid, buf, options)
			g_wait_status = st[0]
			Libc.Free(buf)
			Return r
		}

		/* Single-step / step-off complete in microseconds — blocking waitpid is
		   safe here. A WNOHANG busy-spin can starve the tracee on the same core
		   so the step never appears to finish and we stay stuck on the BP. */
		UInt_64 WaitChildQuick(UInt_64 pid)
		{
			UInt_64 r = WaitChild(pid, 0)
			if (r == pid)
				Return r
			Return 0
		}

		/* Long wait while Cont/RunTo — only safe from WaitDebuggerStop (main
		   loop owns Wayland). Returns pid on stop; 0 on timeout. */
		UInt_64 WaitChildAlive(UInt_64 pid)
		{
			UInt_64 guard = 0
			While (1)
			{
				UInt_64 r = WaitChild(pid, WNOHANG)
				if (r == pid)
					Return r
				if (r != 0)
					Return 0
				UInt_64 alive = Window.PumpWait(16)
				if (alive == 0)
				{
					r = WaitChild(pid, WNOHANG)
					if (r == pid)
						Return r
					Return 0
				}
				++guard
				if (guard > 6250)
					Return 0
			}
			Return 0
		}

		Void SetMsg(Char_8 *s)
		{
			UInt_64 i = 0
			While (i + 1 < 96)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				g_msg[i] = ch
				if (ch == 0)
					Return
				++i
			}
			g_msg[95] = 0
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

		UInt_64 StrLen(Char_8 *s)
		{
			UInt_64 n = 0
			While (n < 2048)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				if (ch == 0)
					Return n
				++n
			}
			Return n
		}

		UInt_64 PathMatch(Char_8 *a, Char_8 *b)
		{
			if (a == 0)
				Return 0
			if (b == 0)
				Return 0
			if (Libc.StrCmp(a, b) == 0)
				Return 1
			/* Basename equality. */
			UInt_64 al = StrLen(a)
			UInt_64 bl = StrLen(b)
			UInt_64 ab = 0
			UInt_64 bb = 0
			UInt_64 i = 0
			While (i < al)
			{
				UInt_64 ch = a[i]
				ch = ch & 255
				if (ch == 47)
					ab = i + 1
				++i
			}
			i = 0
			While (i < bl)
			{
				UInt_64 ch2 = b[i]
				ch2 = ch2 & 255
				if (ch2 == 47)
					bb = i + 1
				++i
			}
			Char_8 *an = a + ab
			Char_8 *bn = b + bb
			if (Libc.StrCmp(an, bn) == 0)
				Return 1
			Return 0
		}

		/* PIE load bias from /proc/<pid>/maps (offset-0 mapping of g_exe). */
		Void ComputeBias()
		{
			g_bias = 0
			if (g_pid == 0)
				Return
			/* Only ET_DYN (PIE) needs a bias. */
			UInt_64 fp = fopen(g_exe, g_mode_rb)
			if (fp == 0)
				Return
			UInt_8 hdr[18]
			UInt_64 n = fread(hdr, 1, 18, fp)
			fclose(fp)
			if (n < 18)
				Return
			if (hdr[0] != 127)
				Return
			if (hdr[1] != 69)
				Return
			if (hdr[2] != 76)
				Return
			if (hdr[3] != 70)
				Return
			UInt_64 etype = hdr[16]
			etype = etype | (hdr[17] * 256)
			if (etype != 3)
				Return

			Char_8 mp[64]
			mp[0] = 47
			mp[1] = 112
			mp[2] = 114
			mp[3] = 111
			mp[4] = 99
			mp[5] = 47
			UInt_64 p = 6
			UInt_64 pid = g_pid
			UInt_64 place = 1000000000
			UInt_64 started = 0
			While (place != 0)
			{
				UInt_64 d = pid / place
				d = d % 10
				if (d != 0)
					started = 1
				if (started != 0)
				{
					mp[p] = 48 + d
					++p
				}
				place = place / 10
			}
			if (started == 0)
			{
				mp[p] = 48
				++p
			}
			Char_8 suf[] = "/maps"
			UInt_64 s = 0
			While (s < 8)
			{
				UInt_64 ch = suf[s]
				ch = ch & 255
				if (ch == 0)
					Break
				mp[p] = ch
				++p
				++s
			}
			mp[p] = 0

			UInt_64 mf = fopen(mp, g_mode_r)
			if (mf == 0)
				Return
			Char_8 line[1024]
			While (fgets(line, 1024, mf) != 0)
			{
				/* hex start before '-' */
				UInt_64 lo = 0
				UInt_64 i = 0
				While (i < 16)
				{
					UInt_64 ch = line[i]
					ch = ch & 255
					if (ch == 45)
						Break
					UInt_64 v = 0
					if (ch >= 48)
					{
						if (ch <= 57)
							v = ch - 48
						elif (ch >= 97)
						{
							if (ch <= 102)
								v = ch - 87
						}
						elif (ch >= 65)
						{
							if (ch <= 70)
								v = ch - 55
						}
					}
					lo = lo * 16 + v
					++i
				}
				/* Skip to file path: after third whitespace-separated field's spaces.
				   Format: start-end perms offset dev inode path */
				UInt_64 field = 0
				UInt_64 inSp = 0
				UInt_64 pathOff = 0
				UInt_64 j = 0
				While (j < 1024)
				{
					UInt_64 c = line[j]
					c = c & 255
					if (c == 0)
						Break
					if (c == 10)
						Break
					if (c == 32)
					{
						if (inSp == 0)
						{
							++field
							inSp = 1
						}
					}
					else
					{
						if (inSp != 0)
						{
							inSp = 0
							if (field == 5)
							{
								pathOff = j
								Break
							}
						}
					}
					++j
				}
				if (pathOff == 0)
					Continue
				/* offset field is field index 2 (0=range, 1=perms, 2=offset). */
				UInt_64 offStart = 0
				field = 0
				inSp = 0
				j = 0
				While (j < 1024)
				{
					UInt_64 c2 = line[j]
					c2 = c2 & 255
					if (c2 == 0)
						Break
					if (c2 == 32)
					{
						if (inSp == 0)
						{
							++field
							inSp = 1
						}
					}
					else
					{
						if (inSp != 0)
						{
							inSp = 0
							if (field == 2)
							{
								offStart = j
								Break
							}
						}
					}
					++j
				}
				UInt_64 offset = 0
				if (offStart != 0)
				{
					UInt_64 k = offStart
					While (k < offStart + 16)
					{
						UInt_64 oc = line[k]
						oc = oc & 255
						if (oc == 32)
							Break
						UInt_64 ov = 0
						if (oc >= 48)
						{
							if (oc <= 57)
								ov = oc - 48
							elif (oc >= 97)
							{
								if (oc <= 102)
									ov = oc - 87
							}
							elif (oc >= 65)
							{
								if (oc <= 70)
									ov = oc - 55
							}
						}
						offset = offset * 16 + ov
						++k
					}
				}
				if (offset != 0)
					Continue
				Char_8 *mapped = line + pathOff
				/* Trim trailing newline already handled by loop; NUL at end of fgets. */
				UInt_64 t = 0
				While (t < 768)
				{
					UInt_64 tc = mapped[t]
					tc = tc & 255
					if (tc == 0)
						Break
					if (tc == 10)
					{
						mapped[t] = 0
						Break
					}
					++t
				}
				if (PathMatch(mapped, g_exe) != 0)
				{
					g_bias = lo
					fclose(mf)
					Return
				}
			}
			fclose(mf)
			Return
		}

		Void ClearLoc()
		{
			g_loc_ok = 0
			g_loc_line = 0
			g_loc_file[0] = 0
			g_bp_hit = BP_NONE
			g_stop_on = 0
			g_stop_line = 0
			g_loc_dirty = 0
			g_frame_n = 0
			g_frame_sel = 0
			g_local_n = 0
			g_man_n = 0
			g_frames_dirty = 0
			Return
		}

		UInt_64 FileIp(UInt_64 rip)
		{
			if (rip >= g_bias)
				Return rip - g_bias
			Return rip
		}

		UInt_64 EnsureFrameHeaps()
		{
			UInt_64 bytes = FRAME_MAX * 8
			if (g_frame_rip_heap == 0)
			{
				g_frame_rip_heap = Libc.Malloc(bytes)
				if (g_frame_rip_heap == 0)
					Return 1
				Libc.Memset(g_frame_rip_heap, 0, bytes)
			}
			if (g_frame_rbp_heap == 0)
			{
				g_frame_rbp_heap = Libc.Malloc(bytes)
				if (g_frame_rbp_heap == 0)
					Return 1
				Libc.Memset(g_frame_rbp_heap, 0, bytes)
			}
			Return 0
		}

		UInt_64 FrameRipAt(UInt_64 i)
		{
			if (EnsureFrameHeaps() != 0)
				Return 0
			if (i >= FRAME_MAX)
				Return 0
			UInt_64 *p = (UInt_64 *)g_frame_rip_heap
			Return p[i]
		}

		Void SetFrameRipAt(UInt_64 i, UInt_64 v)
		{
			if (EnsureFrameHeaps() != 0)
				Return
			if (i >= FRAME_MAX)
				Return
			UInt_64 *p = (UInt_64 *)g_frame_rip_heap
			p[i] = v
			Return
		}

		UInt_64 FrameRbpAt(UInt_64 i)
		{
			if (EnsureFrameHeaps() != 0)
				Return 0
			if (i >= FRAME_MAX)
				Return 0
			UInt_64 *p = (UInt_64 *)g_frame_rbp_heap
			Return p[i]
		}

		Void SetFrameRbpAt(UInt_64 i, UInt_64 v)
		{
			if (EnsureFrameHeaps() != 0)
				Return
			if (i >= FRAME_MAX)
				Return
			UInt_64 *p = (UInt_64 *)g_frame_rbp_heap
			p[i] = v
			Return
		}

		Char_8 *FrameLabSlot(UInt_64 i)
		{
			Char_8 *base = g_frame_lab
			Return base + i * FRAME_LAB_CAP
		}

		Char_8 *LocalNameSlot(UInt_64 i)
		{
			Char_8 *base = g_local_name
			Return base + i * LOCAL_NAME_CAP
		}

		Char_8 *LocalValSlot(UInt_64 i)
		{
			Char_8 *base = g_local_val
			Return base + i * 24
		}

		Char_8 *ManNameSlot(UInt_64 i)
		{
			Char_8 *base = g_man_name
			Return base + i * LOCAL_NAME_CAP
		}

		UInt_64 EnsureWatchHeaps()
		{
			UInt_64 bytes = WATCH_MAX * 8
			if (g_man_frame_heap == 0)
			{
				g_man_frame_heap = Libc.Malloc(bytes)
				if (g_man_frame_heap == 0)
					Return 1
				Libc.Memset(g_man_frame_heap, 0, bytes)
			}
			if (g_man_off_heap == 0)
			{
				g_man_off_heap = Libc.Malloc(bytes)
				if (g_man_off_heap == 0)
					Return 1
				Libc.Memset(g_man_off_heap, 0, bytes)
			}
			if (g_man_size_heap == 0)
			{
				g_man_size_heap = Libc.Malloc(bytes)
				if (g_man_size_heap == 0)
					Return 1
				Libc.Memset(g_man_size_heap, 0, bytes)
			}
			Return 0
		}

		Void CopyNameCap(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			if (dst == 0)
				Return
			if (cap == 0)
				Return
			UInt_64 i = 0
			if (src != 0)
			{
				While (i + 1 < cap)
				{
					UInt_64 ch = src[i]
					ch = ch & 255
					dst[i] = ch
					if (ch == 0)
						Return
					++i
				}
			}
			dst[cap - 1] = 0
			Return
		}

		UInt_64 NameEqCap(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (i < LOCAL_NAME_CAP)
			{
				UInt_64 ca = 0
				UInt_64 cb = 0
				if (a != 0)
					ca = a[i] & 255
				if (b != 0)
					cb = b[i] & 255
				if (ca != cb)
					Return 0
				if (ca == 0)
					Return 1
				++i
			}
			Return 1
		}

		Void FmtHexLocal(Char_8 *dst, UInt_64 v, UInt_64 bytes)
		{
			UInt_64 mask = 255
			UInt_64 nib = 2
			if (bytes >= 8)
			{
				mask = 18446744073709551615
				nib = 16
			}
			elif (bytes >= 4)
			{
				mask = 4294967295
				nib = 8
			}
			elif (bytes >= 2)
			{
				mask = 65535
				nib = 4
			}
			v = v & mask
			dst[0] = 48
			dst[1] = 120
			UInt_64 p = 2
			UInt_64 n = nib
			While (n != 0)
			{
				--n
				UInt_64 digit = v
				UInt_64 k = 0
				While (k < n)
				{
					digit = digit / 16
					++k
				}
				digit = digit & 15
				if (digit < 10)
					dst[p] = 48 + digit
				else
					dst[p] = 87 + digit
				++p
			}
			dst[p] = 0
			Return
		}

		/* PEEKDATA needs an aligned address; extract `sz` bytes at `addr`. */
		UInt_64 PeekBytes(UInt_64 addr, UInt_64 sz)
		{
			if (sz == 0)
				sz = 8
			if (sz > 8)
				sz = 8
			UInt_64 aligned = addr / 8
			aligned = aligned * 8
			UInt_64 word = Debug.PeekData(g_pid, aligned)
			UInt_64 shift = (addr - aligned) * 8
			UInt_64 out = word
			UInt_64 s = 0
			While (s < shift)
			{
				out = out / 2
				++s
			}
			UInt_64 mask = 255
			if (sz >= 8)
				mask = 18446744073709551615
			elif (sz >= 4)
				mask = 4294967295
			elif (sz >= 2)
				mask = 65535
			Return out & mask
		}

		UInt_64 DisplayHasName(Char_8 *name)
		{
			UInt_64 i = 0
			While (i < g_local_n)
			{
				if (NameEqCap(LocalNameSlot(i), name) != 0)
					Return 1
				++i
			}
			Return 0
		}

		Void AppendWatch(Char_8 *name, UInt_64 offBits, UInt_64 sz, UInt_64 param, UInt_64 kind, UInt_64 rbp)
		{
			if (g_local_n >= LOCAL_MAX)
				Return
			if (name == 0)
				Return
			if (name[0] == 0)
				Return
			UInt_64 i = g_local_n
			CopyNameCap(LocalNameSlot(i), name, LOCAL_NAME_CAP)
			if (sz == 0)
				sz = 8
			if (sz > 8)
				sz = 8
			if (rbp != 0)
			{
				UInt_64 addr = rbp + offBits
				UInt_64 word = PeekBytes(addr, sz)
				FmtHexLocal(LocalValSlot(i), word, sz)
			}
			else
			{
				Char_8 *v = LocalValSlot(i)
				v[0] = 45
				v[1] = 0
			}
			g_local_param[i] = param
			g_local_kind[i] = kind
			g_local_n = g_local_n + 1
			Return
		}

		Void RefreshLocals()
		{
			g_local_n = 0
			if (EnsureWatchHeaps() != 0)
				Return
			if (g_state != ST_STOPPED)
				Return
			if (g_pid == 0)
				Return
			if (g_frame_n == 0)
				Return
			/* 1) Pinned manuals (any frame) — keep watching up the stack. */
			UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
			UInt_64 *moff = (UInt_64 *)g_man_off_heap
			UInt_64 *msz = (UInt_64 *)g_man_size_heap
			UInt_64 mi = 0
			While (mi < g_man_n)
			{
				UInt_64 fr = mfr[mi]
				UInt_64 rbp = 0
				if (fr < g_frame_n)
					rbp = FrameRbpAt(fr)
				if (fr == 0)
				{
					if (g_have_regs != 0)
					{
						if (g_regs_heap != 0)
						{
							UInt_64 *r = (UInt_64 *)g_regs_heap
							if (r[REG_RBP] != 0)
								rbp = r[REG_RBP]
						}
						elif (g_regs[REG_RBP] != 0)
							rbp = g_regs[REG_RBP]
					}
				}
				AppendWatch(ManNameSlot(mi), moff[mi], msz[mi], g_man_param[mi], WATCH_MANUAL, rbp)
				++mi
			}
			/* 2) Auto locals for the selected frame. */
			if (g_frame_sel >= g_frame_n)
				Return
			UInt_64 rip = FrameRipAt(g_frame_sel)
			UInt_64 rbp = FrameRbpAt(g_frame_sel)
			if (g_frame_sel == 0)
			{
				if (g_have_regs != 0)
				{
					if (g_rip != 0)
						rip = g_rip
					if (g_regs_heap != 0)
					{
						UInt_64 *r = (UInt_64 *)g_regs_heap
						if (r[REG_RBP] != 0)
							rbp = r[REG_RBP]
					}
					elif (g_regs[REG_RBP] != 0)
						rbp = g_regs[REG_RBP]
				}
			}
			if (rip == 0)
				Return
			if (rbp == 0)
				Return
			UInt_64 ip = FileIp(rip)
			UInt_64 n = Dwarf.LocalCount(ip)
			if (n > LOCAL_MAX)
				n = LOCAL_MAX
			UInt_64 metaBuf = Libc.Malloc(24)
			if (metaBuf == 0)
				Return
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 *meta = (UInt_64 *)metaBuf
				meta[0] = 0
				meta[1] = 8
				meta[2] = 0
				g_fn_scratch[0] = 0
				if (Dwarf.LocalAt(ip, i, g_fn_scratch, 128, metaBuf) != 0)
				{
					++i
					Continue
				}
				if (DisplayHasName(g_fn_scratch) == 0)
				{
					UInt_64 offBits = meta[0]
					UInt_64 sz = meta[1]
					AppendWatch(g_fn_scratch, offBits, sz, meta[2], WATCH_AUTO, rbp)
				}
				++i
			}
			Libc.Free(metaBuf)
			Return
		}

		/* Pin an auto watch so it stays when switching stack frames. */
		UInt_64 WatchPin(UInt_64 di)
		{
			if (di >= g_local_n)
				Return 1
			if (g_local_kind[di] != WATCH_AUTO)
				Return 0
			if (EnsureWatchHeaps() != 0)
				Return 1
			if (g_man_n >= WATCH_MAX)
				Return 1
			Char_8 *nm = LocalNameSlot(di)
			UInt_64 mi = 0
			While (mi < g_man_n)
			{
				if (NameEqCap(ManNameSlot(mi), nm) != 0)
					Return 0
				++mi
			}
			/* Resolve off/size from DWARF at selected frame. */
			UInt_64 rip = FrameRipAt(g_frame_sel)
			if (g_frame_sel == 0)
			{
				if (g_rip != 0)
					rip = g_rip
			}
			UInt_64 ip = FileIp(rip)
			UInt_64 n = Dwarf.LocalCount(ip)
			UInt_64 metaBuf = Libc.Malloc(24)
			if (metaBuf == 0)
				Return 1
			UInt_64 found = 0
			UInt_64 offBits = 0
			UInt_64 sz = 8
			UInt_64 param = 0
			UInt_64 j = 0
			While (j < n)
			{
				UInt_64 *meta = (UInt_64 *)metaBuf
				meta[0] = 0
				meta[1] = 8
				meta[2] = 0
				g_file_scratch[0] = 0
				if (Dwarf.LocalAt(ip, j, g_file_scratch, 256, metaBuf) == 0)
				{
					if (NameEqCap(g_file_scratch, nm) != 0)
					{
						offBits = meta[0]
						sz = meta[1]
						param = meta[2]
						found = 1
						Break
					}
				}
				++j
			}
			Libc.Free(metaBuf)
			if (found == 0)
				Return 1
			UInt_64 slot = g_man_n
			CopyNameCap(ManNameSlot(slot), nm, LOCAL_NAME_CAP)
			UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
			UInt_64 *moff = (UInt_64 *)g_man_off_heap
			UInt_64 *msz = (UInt_64 *)g_man_size_heap
			mfr[slot] = g_frame_sel
			moff[slot] = offBits
			msz[slot] = sz
			g_man_param[slot] = param
			g_man_n = g_man_n + 1
			RefreshLocals()
			Return 0
		}

		UInt_64 WatchRemove(UInt_64 di)
		{
			if (di >= g_local_n)
				Return 1
			if (g_local_kind[di] != WATCH_MANUAL)
				Return 1
			if (EnsureWatchHeaps() != 0)
				Return 1
			Char_8 *nm = LocalNameSlot(di)
			UInt_64 mi = 0
			UInt_64 hit = WATCH_MAX
			While (mi < g_man_n)
			{
				if (NameEqCap(ManNameSlot(mi), nm) != 0)
				{
					hit = mi
					Break
				}
				++mi
			}
			if (hit >= g_man_n)
				Return 1
			UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
			UInt_64 *moff = (UInt_64 *)g_man_off_heap
			UInt_64 *msz = (UInt_64 *)g_man_size_heap
			UInt_64 k = hit
			While (k + 1 < g_man_n)
			{
				CopyNameCap(ManNameSlot(k), ManNameSlot(k + 1), LOCAL_NAME_CAP)
				mfr[k] = mfr[k + 1]
				moff[k] = moff[k + 1]
				msz[k] = msz[k + 1]
				g_man_param[k] = g_man_param[k + 1]
				++k
			}
			g_man_n = g_man_n - 1
			RefreshLocals()
			Return 0
		}

		UInt_64 LocalIsManual(UInt_64 i)
		{
			if (i >= g_local_n)
				Return 0
			if (g_local_kind[i] == WATCH_MANUAL)
				Return 1
			Return 0
		}

		/* Resolve identifier in selected frame, then any frame; pin as manual. */
		UInt_64 WatchAddByName(Char_8 *name)
		{
			if (name == 0)
				Return 1
			if (name[0] == 0)
				Return 1
			EnsureFrames()
			if (g_state != ST_STOPPED)
			{
				Char_8 e[] = "not stopped"
				SetMsg(e)
				Return 1
			}
			if (EnsureWatchHeaps() != 0)
				Return 1
			if (g_man_n >= WATCH_MAX)
			{
				Char_8 e2[] = "watch list full"
				SetMsg(e2)
				Return 1
			}
			UInt_64 mi = 0
			While (mi < g_man_n)
			{
				if (NameEqCap(ManNameSlot(mi), name) != 0)
				{
					Char_8 e3[] = "already watching"
					SetMsg(e3)
					Return 0
				}
				++mi
			}
			UInt_64 metaBuf = Libc.Malloc(24)
			if (metaBuf == 0)
				Return 1
			UInt_64 found = 0
			UInt_64 foundFr = 0
			UInt_64 offBits = 0
			UInt_64 sz = 8
			UInt_64 param = 0
			/* Prefer selected frame, then walk the rest of the stack. */
			UInt_64 pass = 0
			While (pass < 2)
			{
				UInt_64 fr = 0
				While (fr < g_frame_n)
				{
					UInt_64 use = 0
					if (pass == 0)
					{
						if (fr == g_frame_sel)
							use = 1
					}
					else
					{
						if (fr != g_frame_sel)
							use = 1
					}
					if (use != 0)
					{
						UInt_64 rip = FrameRipAt(fr)
						if (fr == 0)
						{
							if (g_rip != 0)
								rip = g_rip
						}
						UInt_64 ip = FileIp(rip)
						UInt_64 n = Dwarf.LocalCount(ip)
						UInt_64 j = 0
						While (j < n)
						{
							UInt_64 *meta = (UInt_64 *)metaBuf
							meta[0] = 0
							meta[1] = 8
							meta[2] = 0
							g_file_scratch[0] = 0
							if (Dwarf.LocalAt(ip, j, g_file_scratch, 256, metaBuf) == 0)
							{
								if (NameEqCap(g_file_scratch, name) != 0)
								{
									offBits = meta[0]
									sz = meta[1]
									param = meta[2]
									foundFr = fr
									found = 1
									Break
								}
							}
							++j
						}
					}
					if (found != 0)
						Break
					++fr
				}
				if (found != 0)
					Break
				++pass
			}
			Libc.Free(metaBuf)
			if (found == 0)
			{
				Char_8 e4[] = "unknown identifier"
				SetMsg(e4)
				Return 1
			}
			UInt_64 slot = g_man_n
			CopyNameCap(ManNameSlot(slot), name, LOCAL_NAME_CAP)
			UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
			UInt_64 *moff = (UInt_64 *)g_man_off_heap
			UInt_64 *msz = (UInt_64 *)g_man_size_heap
			mfr[slot] = foundFr
			moff[slot] = offBits
			msz[slot] = sz
			g_man_param[slot] = param
			g_man_n = g_man_n + 1
			RefreshLocals()
			Char_8 ok[] = "watch added"
			SetMsg(ok)
			Return 0
		}

		/* Label: "N FuncName" — function id first; hex only as fallback. */
		Void BuildFrameLabel(UInt_64 i)
		{
			Char_8 *lab = FrameLabSlot(i)
			lab[0] = 0
			if (i >= g_frame_n)
				Return
			UInt_64 rip = FrameRipAt(i)
			UInt_64 p = 0
			if (i >= 10)
			{
				lab[p] = 48 + ((i / 10) % 10)
				++p
			}
			lab[p] = 48 + (i % 10)
			++p
			lab[p] = 32
			++p
			UInt_64 ip = FileIp(rip)
			g_fn_scratch[0] = 0
			UInt_64 got = 1
			if (Dwarf.FuncAt(ip, g_fn_scratch, 128) == 0)
			{
				if (g_fn_scratch[0] != 0)
					got = 0
			}
			if (got == 0)
			{
				UInt_64 j = 0
				While (j < 80)
				{
					UInt_64 ch = g_fn_scratch[j]
					ch = ch & 255
					if (ch == 0)
						Break
					if (p + 1 >= FRAME_LAB_CAP)
						Break
					lab[p] = ch
					++p
					++j
				}
			}
			else
			{
				/* No DIE name — short hex so the row still identifies the site. */
				lab[p] = 48
				++p
				lab[p] = 120
				++p
				UInt_64 n = 8
				While (n != 0)
				{
					--n
					UInt_64 digit = rip
					UInt_64 k = 0
					While (k < n)
					{
						digit = digit / 16
						++k
					}
					digit = digit & 15
					if (p + 1 >= FRAME_LAB_CAP)
						Break
					if (digit < 10)
						lab[p] = 48 + digit
					else
						lab[p] = 87 + digit
					++p
				}
			}
			if (p < FRAME_LAB_CAP)
				lab[p] = 0
			else
				lab[FRAME_LAB_CAP - 1] = 0
			Return
		}

		Void UnwindFrames()
		{
			g_frame_n = 0
			g_local_n = 0
			g_frames_dirty = 0
			if (EnsureFrameHeaps() != 0)
				Return
			if (g_have_regs == 0)
				Return
			if (g_state != ST_STOPPED)
				Return
			if (g_pid == 0)
				Return
			UInt_64 rip = g_rip
			UInt_64 rbp = 0
			if (g_regs_heap != 0)
			{
				UInt_64 *r = (UInt_64 *)g_regs_heap
				/* Prefer GETREGS RIP when the scalar mirror looks bogus. */
				if (rip < 4096)
				{
					if (r[REG_RIP] >= 4096)
					{
						rip = r[REG_RIP]
						g_rip = rip
					}
				}
				rbp = r[REG_RBP]
			}
			else
				rbp = g_regs[REG_RBP]
			/* Refuse nonsense IPs (seen as 0x21 after a bad step/regs read). */
			if (rip < 4096)
				Return
			UInt_64 guard = 0
			While (g_frame_n < FRAME_MAX)
			{
				UInt_64 i = g_frame_n
				SetFrameRipAt(i, rip)
				SetFrameRbpAt(i, rbp)
				g_frame_n = g_frame_n + 1
				BuildFrameLabel(i)
				if (rbp == 0)
					Break
				if ((rbp & 7) != 0)
					Break
				UInt_64 nextRbp = Debug.PeekData(g_pid, rbp)
				UInt_64 nextRip = Debug.PeekData(g_pid, rbp + 8)
				/* Peek failure returns all-bits-one from glibc -1. */
				if (nextRbp == 18446744073709551615)
					Break
				if (nextRip == 18446744073709551615)
					Break
				if (nextRbp == 0)
					Break
				if (nextRbp <= rbp)
					Break
				if (nextRip < 4096)
					Break
				rip = nextRip
				rbp = nextRbp
				++guard
				if (guard > FRAME_MAX)
					Break
			}
			if (g_frame_sel >= g_frame_n)
				g_frame_sel = 0
			RefreshLocals()
			Return
		}

		/* Build stack/locals on demand (never inside blocking wait). */
		Void EnsureFrames()
		{
			if (g_state != ST_STOPPED)
				Return
			if (g_frames_dirty == 0)
			{
				if (g_frame_n != 0)
				{
					/* Rebuild when RIP moved but dirty was cleared early. */
					if (FrameRipAt(0) == g_rip)
						Return
				}
			}
			UnwindFrames()
			Return
		}

		Void SelectFrame(UInt_64 i)
		{
			EnsureFrames()
			if (i >= g_frame_n)
				Return
			g_frame_sel = i
			RefreshLocals()
			Return
		}

		UInt_64 FrameCount()
		{
			EnsureFrames()
			Return g_frame_n
		}

		UInt_64 FrameSel()
		{
			Return g_frame_sel
		}

		Char_8 *FrameLabel(UInt_64 i)
		{
			if (i >= g_frame_n)
			{
				FrameLabSlot(0)[0] = 0
				Return FrameLabSlot(0)
			}
			Return FrameLabSlot(i)
		}

		UInt_64 LocalCount()
		{
			EnsureFrames()
			Return g_local_n
		}

		Char_8 *LocalName(UInt_64 i)
		{
			if (i >= g_local_n)
			{
				LocalNameSlot(0)[0] = 0
				Return LocalNameSlot(0)
			}
			Return LocalNameSlot(i)
		}

		Char_8 *LocalValue(UInt_64 i)
		{
			if (i >= g_local_n)
			{
				LocalValSlot(0)[0] = 0
				Return LocalValSlot(0)
			}
			Return LocalValSlot(i)
		}

		UInt_64 LocalIsParam(UInt_64 i)
		{
			if (i >= g_local_n)
				Return 0
			Return g_local_param[i]
		}

		Void SetStopLine(UInt_64 line)
		{
			if (line == 0)
				line = 1
			g_stop_line = line
			g_stop_on = 1
			Return
		}

		Void ClearArmedMeta()
		{
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				SetBpFileAddr(i, 0)
				SetBpAddr(i, 0)
				SetBpOrig(i, 0)
				g_bp_has[i] = 0
				g_bp_ins[i] = 0
				++i
			}
			g_bp_hit = BP_NONE
			Return
		}

		UInt_64 EnsureRegsHeap()
		{
			if (g_regs_heap != 0)
				Return 0
			g_regs_heap = Libc.Malloc(REGS_BYTES)
			if (g_regs_heap == 0)
				Return 1
			Libc.Memset(g_regs_heap, 0, REGS_BYTES)
			Return 0
		}

		UInt_64 WriteRegs()
		{
			if (g_pid == 0)
				Return 1
			if (g_have_regs == 0)
				Return 1
			if (EnsureRegsHeap() != 0)
				Return 1
			/* Keep heap buffer authoritative for RIP before SETREGS. */
			UInt_64 *r = (UInt_64 *)g_regs_heap
			r[REG_RIP] = g_rip
			Return Debug.SetRegisters(g_pid, g_regs_heap)
		}

		/* Force editor location from a gutter breakpoint slot. */
		Void ApplyBpLocation(UInt_64 bi)
		{
			UInt_64 line = Breakpoints.LineAt(bi)
			if (line == 0)
				line = 1
			Char_8 *path = Breakpoints.PathAt(bi)
			if (path != 0)
				CopyZ(g_loc_file, path, 256)
			g_loc_line = line
			g_loc_ok = 1
			g_loc_dirty = 1
			g_bp_hit = bi
			SetStopLine(line)
			Return
		}

		Void RefreshLocation()
		{
			/* Do not clear a breakpoint hit — DWARF can disagree with the gutter line. */
			UInt_64 keepHit = g_bp_hit
			UInt_64 keepStop = g_stop_on
			UInt_64 keepLine = g_stop_line
			g_loc_ok = 0
			g_loc_line = 0
			g_loc_file[0] = 0
			if (g_have_regs == 0)
				Return
			UInt_64 ip = g_rip
			if (ip >= g_bias)
				ip = ip - g_bias
			/* Heap out-param — stack arrays are unreliable across Extern calls. */
			UInt_64 lineBuf = Libc.Malloc(8)
			if (lineBuf == 0)
				Return
			UInt_64 *lp = (UInt_64 *)lineBuf
			lp[0] = 0
			UInt_64 rc = Dwarf.Lookup(ip, g_loc_file, 256, lineBuf)
			if (rc == 0)
			{
				g_loc_line = lp[0]
				if (g_loc_line == 0)
					g_loc_line = 1
				g_loc_ok = 1
				g_loc_dirty = 1
				if (keepHit >= BP_MAX)
					SetStopLine(g_loc_line)
			}
			Libc.Free(lineBuf)
			if (keepHit < BP_MAX)
			{
				g_bp_hit = keepHit
				if (keepStop != 0)
					SetStopLine(keepLine)
			}
			Return
		}

		UInt_64 FindBpAt(UInt_64 addr)
		{
			UInt_64 i = 0
			UInt_64 n = Breakpoints.Count()
			/* Only inserted INT3s — matching resolved-but-removed addrs made
			   StepInsn re-plant mid-step and poke-corrupt the next insn. */
			While (i < n)
			{
				if (g_bp_ins[i] != 0)
				{
					if (BpAddr(i) == addr)
						Return i
				}
				++i
			}
			Return BP_NONE
		}

		UInt_64 BpRemoveOne(UInt_64 i)
		{
			if (i >= BP_MAX)
				Return 1
			if (g_bp_ins[i] == 0)
				Return 0
			if (g_state == ST_STOPPED)
			{
				UInt_64 ba = BpAddr(i)
				UInt_64 orig = BpOrig(i)
				/* Restore the full saved word — never RMW a truncated peek. */
				if (Debug.PokeData(g_pid, ba, orig) != 0)
					Return 1
				/* Verify INT3 is gone — otherwise SingleStep re-hits the same BP. */
				UInt_64 cur = Debug.PeekData(g_pid, ba)
				if ((cur & 255) == 204)
					Return 1
			}
			g_bp_ins[i] = 0
			Return 0
		}

		Void BpRemoveAll()
		{
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				BpRemoveOne(i)
				++i
			}
			Return
		}

		UInt_64 BpInsertOne(UInt_64 i)
		{
			if (i >= BP_MAX)
				Return 1
			if (g_state != ST_STOPPED)
				Return 1
			if (g_bp_has[i] == 0)
				Return 1
			if (g_bp_ins[i] != 0)
				Return 0
			UInt_64 fileAddr = BpFileAddr(i)
			UInt_64 a = fileAddr + g_bias
			SetBpAddr(i, a)
			if (a == 0)
				Return 1
			UInt_64 okBuf = Libc.Malloc(8)
			if (okBuf == 0)
				Return 1
			UInt_64 *ok = (UInt_64 *)okBuf
			ok[0] = 0
			UInt_64 w = Debug.PeekDataOk(g_pid, a, okBuf)
			UInt_64 fine = ok[0]
			Libc.Free(okBuf)
			if (fine == 0)
				Return 1
			/* Clear low byte with subtract — (w/256)*256 is 32-bit imul in
			   Arctyx and zeros the rest of the poke word (kills next insn). */
			UInt_64 nw = w - (w & 255)
			nw = nw + 204
			if (Debug.PokeData(g_pid, a, nw) != 0)
				Return 1
			SetBpOrig(i, w)
			g_bp_ins[i] = 1
			Return 0
		}

		Void BpResolveAll()
		{
			UInt_64 n = Breakpoints.Count()
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				g_bp_has[i] = 0
				SetBpFileAddr(i, 0)
				SetBpAddr(i, 0)
				if (i < n)
				{
					Char_8 *path = Breakpoints.PathAt(i)
					UInt_64 line = Breakpoints.LineAt(i)
					UInt_64 addrBuf = Libc.Malloc(8)
					if (addrBuf != 0)
					{
						UInt_64 *ap = (UInt_64 *)addrBuf
						ap[0] = 0
						UInt_64 rc = 1
						if (path != 0)
							rc = Dwarf.AddrForLine(path, line, addrBuf)
						if (rc == 0)
						{
							SetBpFileAddr(i, ap[0])
							SetBpAddr(i, ap[0] + g_bias)
							if (ap[0] != 0)
								g_bp_has[i] = 1
						}
						Libc.Free(addrBuf)
					}
				}
				++i
			}
			Return
		}

		/* Resolve + plant INT3 for every gutter breakpoint. */
		Void ArmBreakpoints()
		{
			if (g_state != ST_STOPPED)
				Return
			/* Drop any prior INT3s first — Resolve alone left g_bp_ins sticky so
			   Insert short-circuited and skipped re-plant after Cont/StepOff. */
			BpRemoveAll()
			BpResolveAll()
			UInt_64 n = Breakpoints.Count()
			UInt_64 i = 0
			UInt_64 armed = 0
			UInt_64 resolved = 0
			While (i < n)
			{
				if (g_bp_has[i] != 0)
					resolved = resolved + 1
				if (BpInsertOne(i) == 0)
					armed = armed + 1
				++i
			}
			/* Surface plant result — silent 0-armed was the Cont/highlight stall. */
			Char_8 m[48]
			m[0] = 66
			m[1] = 80
			m[2] = 32
			m[3] = 97
			m[4] = 114
			m[5] = 109
			m[6] = 32
			m[7] = 48 + (armed % 10)
			m[8] = 47
			m[9] = 48 + (resolved % 10)
			m[10] = 47
			m[11] = 48 + (n % 10)
			m[12] = 0
			if (n != 0)
			{
				if (armed == 0)
				{
					m[12] = 32
					m[13] = 70
					m[14] = 65
					m[15] = 73
					m[16] = 76
					m[17] = 0
				}
				SetMsg(m)
			}
			Return
		}

		Void ClearStep()
		{
			g_step_kind = STEP_NONE
			g_step_guard = 0
			g_runto_active = 0
			g_runto_temp = 0
			g_runto_addr = 0
			g_runto_orig = 0
			Return
		}

		/* If stopped on an inserted BP, restore byte, step one, re-plant. */
		UInt_64 StepOffBreakpoint()
		{
			if (g_have_regs == 0)
				Return 0
			UInt_64 bi = FindBpAt(g_rip)
			if (bi == BP_NONE)
				Return 0
			BpRemoveOne(bi)
			UInt_64 rc = Debug.SingleStep(g_pid)
			if (rc != 0)
			{
				BpInsertOne(bi)
				Return 1
			}
			UInt_64 wr = WaitChildQuick(g_pid)
			if (wr != g_pid)
			{
				BpInsertOne(bi)
				Char_8 e[] = "step-off wait failed"
				SetMsg(e)
				Return 1
			}
			UInt_64 low = g_wait_status & 127
			if (low == 0)
			{
				g_state = ST_IDLE
				g_pid = 0
				ClearArmedMeta()
				ClearLoc()
				ClearStep()
				Return 1
			}
			UInt_64 stopped = g_wait_status & 255
			if (stopped == 127)
				BpInsertOne(bi)
			/* Refresh regs after the step-off without treating as BP hit. */
			g_state = ST_STOPPED
			RefreshRegs()
			Return 0
		}

		/* After SIGTRAP: if INT3 hit, rewind RIP and publish BP location. */
		UInt_64 HandleTrap()
		{
			if (g_have_regs == 0)
				Return 0
			if (g_rip == 0)
				Return 0
			UInt_64 bi = FindBpAt(g_rip - 1)
			if (bi == BP_NONE)
				bi = FindBpAt(g_rip)
			if (bi == BP_NONE)
			{
				RefreshLocation()
				Return 0
			}
			g_rip = BpAddr(bi)
			g_regs[REG_RIP] = g_rip
			WriteRegs()
			ApplyBpLocation(bi)
			/* Include the gutter line in the status so mismatches are obvious. */
			Char_8 m[40]
			m[0] = 66
			m[1] = 80
			m[2] = 32
			m[3] = 104
			m[4] = 105
			m[5] = 116
			m[6] = 32
			m[7] = 108
			m[8] = 105
			m[9] = 110
			m[10] = 101
			m[11] = 32
			m[12] = 0
			UInt_64 ln = Breakpoints.LineAt(bi)
			if (ln == 0)
				ln = 1
			UInt_64 p = 12
			if (ln >= 100)
			{
				m[p] = 48 + ((ln / 100) % 10)
				++p
			}
			if (ln >= 10)
			{
				m[p] = 48 + ((ln / 10) % 10)
				++p
			}
			m[p] = 48 + (ln % 10)
			++p
			m[p] = 0
			SetMsg(m)
			Return 1
		}

		UInt_64 RefreshRegs()
		{
			g_have_regs = 0
			g_rip = 0
			UInt_64 zi = 0
			While (zi < REG_WORDS)
			{
				g_regs[zi] = 0
				++zi
			}
			if (g_pid == 0)
				Return 1
			if (g_state != ST_STOPPED)
				Return 1
			if (EnsureRegsHeap() != 0)
				Return 1
			Libc.Memset(g_regs_heap, 0, REGS_BYTES)
			UInt_64 rc = Debug.GetRegisters(g_pid, g_regs_heap)
			if (rc != 0)
				Return 1
			UInt_64 *r = (UInt_64 *)g_regs_heap
			g_rip = r[REG_RIP]
			UInt_64 i = 0
			While (i < REG_WORDS)
			{
				g_regs[i] = r[i]
				++i
			}
			if (g_rip == 0)
				Return 1
			g_have_regs = 1
			Return 0
		}

		UInt_64 State()
		{
			Return g_state
		}

		UInt_64 Pid()
		{
			Return g_pid
		}

		UInt_64 Rip()
		{
			Return g_rip
		}

		UInt_64 Bias()
		{
			Return g_bias
		}

		Char_8 *Exe()
		{
			Return g_exe
		}

		UInt_64 DwarfOk()
		{
			Return Dwarf.Loaded()
		}

		UInt_64 HaveRegs()
		{
			Return g_have_regs
		}

		UInt_64 Reg(UInt_64 idx)
		{
			if (idx >= REG_WORDS)
				Return 0
			if (idx == REG_RIP)
				Return g_rip
			if (g_regs_heap == 0)
				Return g_regs[idx]
			UInt_64 *r = (UInt_64 *)g_regs_heap
			Return r[idx]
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

		UInt_64 IsStopped()
		{
			if (g_state == ST_STOPPED)
				Return 1
			Return 0
		}

		UInt_64 IsRunning()
		{
			if (g_state == ST_RUNNING)
				Return 1
			Return 0
		}

		/* 1 if editor should highlight StopLine(). */
		UInt_64 StopOn()
		{
			if (g_state != ST_STOPPED)
				Return 0
			Return g_stop_on
		}

		UInt_64 StopLine()
		{
			Return g_stop_line
		}

		/* 1 if UI should jump editor to LocFile/LocLine (clears flag). */
		UInt_64 TakeLocDirty()
		{
			UInt_64 d = g_loc_dirty
			g_loc_dirty = 0
			Return d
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

		UInt_64 OnStop(UInt_64 status)
		{
			UInt_64 low = status & 127
			if (low == 0)
			{
				UInt_64 code = status >> 8
				code = code & 255
				g_state = ST_IDLE
				g_pid = 0
				g_have_regs = 0
				ClearArmedMeta()
				ClearLoc()
				ClearStep()
				Build.FinishIoCapture(code)
				Char_8 m[] = "Process exited"
				SetMsg(m)
				Return 0
			}
			UInt_64 stopped = status & 255
			if (stopped == 127)
			{
				g_state = ST_STOPPED
				UInt_64 sig = status >> 8
				sig = sig & 255
				RefreshRegs()
				/* Drop prior BP hit before classifying this stop — otherwise
				   RefreshLocation / ArmDebugView keep the old gutter line after
				   Step Over lands on a temp INT3 / next source line. */
				g_bp_hit = BP_NONE
				UInt_64 trapped = 0
				if (sig == SIGTRAP)
					trapped = HandleTrap()
				if (trapped == 0)
				{
					if (g_loc_ok == 0)
						RefreshLocation()
					/* Non-BP stop (step/pause): sticky highlight from DWARF. */
					if (g_loc_ok != 0)
						SetStopLine(g_loc_line)
				}
				/* Always republish location for the editor after any stop. */
				if (g_loc_ok != 0)
					g_loc_dirty = 1
				/* Defer stack walk — keep OnStop fast for Wayland. */
				g_frames_dirty = 1
				g_frame_n = 0
				g_local_n = 0
				if (trapped == 0)
				{
					if (g_loc_ok != 0)
					{
						Char_8 m2[] = "Stopped at source line"
						SetMsg(m2)
					}
					else
					{
						Char_8 m3[] = "Stopped"
						SetMsg(m3)
					}
				}
				Return 0
			}
			g_state = ST_IDLE
			g_pid = 0
			g_have_regs = 0
			ClearArmedMeta()
			ClearLoc()
			ClearStep()
			Build.AbortIoCapture()
			Char_8 m4[] = "Process ended"
			SetMsg(m4)
			Return 0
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
			if (g_state != ST_IDLE)
				Stop()
			ClearArmedMeta()
			ClearStep()
			CopyZ(g_exe, exe, 512)
			Dwarf.Load(g_exe)
			/* Capture debuggee stdout/stderr into the IDE console (same as Run). */
			if (Build.BeginIoCapture(g_exe) != 0)
			{
				Char_8 epipe[] = "console pipe failed"
				SetMsg(epipe)
				Return 1
			}
			UInt_64 rfd = Build.CaptureReadFd()
			UInt_64 wfd = Build.CaptureWriteFd()
			UInt_64 pid = Debug.Fork()
			if (pid == 0)
			{
				if (rfd != 0)
					close(rfd)
				if (wfd != 0)
				{
					dup2(wfd, 1)
					dup2(wfd, 2)
					close(wfd)
				}
				Debug.Ptrace(0, 0, 0, 0)
				UInt_64 argv = Libc.Malloc(16)
				UInt_64 *a = (UInt_64 *)argv
				a[0] = g_exe
				a[1] = 0
				Debug.Execve(g_exe, argv, 0)
				exit(127)
			}
			Build.CaptureParentDone()
			if (pid > 9223372036854775807)
			{
				Build.AbortIoCapture()
				Char_8 e2[] = "fork failed"
				SetMsg(e2)
				Return 1
			}
			g_pid = pid
			/* Attach stop is immediate — blocking wait, no Wayland pump needed. */
			UInt_64 wr = WaitChildQuick(pid)
			if (wr != pid)
			{
				Char_8 ewait[] = "attach wait failed"
				SetMsg(ewait)
				Debug.Kill(pid, SIGKILL)
				WaitChild(pid, WNOHANG)
				g_pid = 0
				g_state = ST_IDLE
				Build.AbortIoCapture()
				Return 1
			}
			g_state = ST_STOPPED
			ComputeBias()
			RefreshRegs()
			ArmBreakpoints()
			/* Attach is usually the prologue — wipe Loc* so the editor stays blank until Cont/BP/Step. */
			ClearLoc()
			UInt_64 nbp = Breakpoints.Count()
			UInt_64 narm = ArmedCount()
			if (nbp != 0)
			{
				if (narm == 0)
				{
					Char_8 earm[] = "Attached — BP plant failed"
					SetMsg(earm)
					Return 0
				}
			}
			if (g_have_regs == 0)
			{
				Char_8 e3[] = "Attached — Cont (no regs)"
				SetMsg(e3)
			}
			else
			{
				Char_8 ok[] = "Attached — Cont to run"
				SetMsg(ok)
			}
			Return 0
		}

		UInt_64 Cont()
		{
			if (g_state != ST_STOPPED)
			{
				Char_8 e[] = "Not stopped"
				SetMsg(e)
				Return 1
			}
			ClearStep()
			/* Step off if sitting on a planted INT3, then ensure all BPs armed. */
			if (StepOffBreakpoint() != 0)
			{
				Char_8 e0[] = "step-off failed"
				SetMsg(e0)
				Return 1
			}
			ArmBreakpoints()
			if (Breakpoints.Count() != 0)
			{
				if (ArmedCount() == 0)
				{
					Char_8 earm[] = "BP plant failed — not Cont"
					SetMsg(earm)
					Return 1
				}
			}
			UInt_64 rc = Debug.Cont(g_pid, 0)
			if (rc != 0)
			{
				Char_8 e2[] = "continue failed"
				SetMsg(e2)
				Return 1
			}
			g_state = ST_RUNNING
			g_have_regs = 0
			ClearLoc()
			Char_8 m[] = "Running"
			SetMsg(m)
			Return 0
		}

		UInt_64 LocPathEq(Char_8 *a, Char_8 *b)
		{
			/* Basename-aware — DWARF often returns absolute paths while the
			   step start snapshot may be project-relative (or the reverse). */
			Return PathMatch(a, b)
		}

		UInt_64 PeekByte(UInt_64 addr)
		{
			UInt_64 w = Debug.PeekData(g_pid, addr)
			Return w & 255
		}

		/* Opcode byte as executed — if an INT3 is planted, use the saved original. */
		UInt_64 PeekCodeByte(UInt_64 addr)
		{
			UInt_64 bi = FindBpAt(addr)
			if (bi != BP_NONE)
			{
				if (g_bp_ins[bi] != 0)
					Return BpOrig(bi) & 255
			}
			if (g_runto_temp != 0)
			{
				if (addr == g_runto_addr)
					Return g_runto_orig & 255
			}
			Return PeekByte(addr)
		}

		/* Length of CALL at addr, or 0 if not a call (x86-64 E8 / FF/2). */
		UInt_64 CallLenAt(UInt_64 addr)
		{
			if (addr == 0)
				Return 0
			UInt_64 b0 = PeekCodeByte(addr)
			if (b0 == 232)
				Return 5
			UInt_64 rex = 0
			UInt_64 off = 0
			if (b0 >= 64)
			{
				if (b0 <= 79)
				{
					rex = 1
					off = 1
					b0 = PeekCodeByte(addr + 1)
				}
			}
			if (b0 != 255)
				Return 0
			UInt_64 modrm = PeekCodeByte(addr + off + 1)
			UInt_64 reg = (modrm / 8) & 7
			if (reg != 2)
				Return 0
			UInt_64 mod = modrm / 64
			UInt_64 rm = modrm & 7
			UInt_64 len = 2 + off
			if (mod == 3)
				Return len
			if (rm == 4)
			{
				len = len + 1
				UInt_64 sib = PeekCodeByte(addr + off + 2)
				UInt_64 base = sib & 7
				if (mod == 0)
				{
					if (base == 5)
						len = len + 4
					Return len
				}
				if (mod == 1)
					Return len + 1
				if (mod == 2)
					Return len + 4
				Return len
			}
			if (mod == 0)
			{
				if (rm == 5)
					Return len + 4
				Return len
			}
			if (mod == 1)
				Return len + 1
			if (mod == 2)
				Return len + 4
			Return len
		}

		/* One instruction; restores planted BP after the trap. */
		UInt_64 StepInsn()
		{
			if (g_state != ST_STOPPED)
				Return 1
			UInt_64 bi = BP_NONE
			if (g_have_regs != 0)
				bi = FindBpAt(g_rip)
			if (bi != BP_NONE)
			{
				if (BpRemoveOne(bi) != 0)
				{
					Char_8 er[] = "BP restore failed"
					SetMsg(er)
					Return 1
				}
			}
			UInt_64 rc = Debug.SingleStep(g_pid)
			if (rc != 0)
			{
				if (bi != BP_NONE)
					BpInsertOne(bi)
				Return 1
			}
			UInt_64 wr = WaitChildQuick(g_pid)
			if (wr != g_pid)
			{
				if (bi != BP_NONE)
					BpInsertOne(bi)
				Char_8 ew[] = "step wait failed"
				SetMsg(ew)
				Return 1
			}
			UInt_64 low = g_wait_status & 127
			if (low == 0)
			{
				g_state = ST_IDLE
				g_pid = 0
				g_have_regs = 0
				ClearArmedMeta()
				ClearLoc()
				ClearStep()
				Return 0
			}
			UInt_64 stopped = g_wait_status & 255
			if (bi != BP_NONE)
			{
				if (stopped == 127)
					BpInsertOne(bi)
			}
			g_state = ST_STOPPED
			RefreshRegs()
			/* Prefer user-BP rewind when the step landed on INT3. */
			g_bp_hit = BP_NONE
			HandleTrap()
			if (g_bp_hit >= BP_MAX)
			{
				RefreshLocation()
				if (g_loc_ok != 0)
				{
					SetStopLine(g_loc_line)
					g_loc_dirty = 1
				}
			}
			g_frames_dirty = 1
			g_frame_n = 0
			g_local_n = 0
			Return 0
		}

		/* Finish a one-shot RunTo after Poll/OnStop (temp INT3 cleanup). */
		Void FinishRunTo()
		{
			if (g_runto_active == 0)
				Return
			UInt_64 addr = g_runto_addr
			UInt_64 temp = g_runto_temp
			UInt_64 orig = g_runto_orig
			g_runto_active = 0
			g_runto_temp = 0
			if (temp != 0)
			{
				if (g_pid != 0)
					Debug.PokeData(g_pid, addr, orig)
			}
			if (g_state != ST_STOPPED)
				Return
			if (g_have_regs == 0)
				Return
			if (temp != 0)
			{
				if (g_rip == addr + 1)
				{
					g_rip = addr
					g_regs[REG_RIP] = addr
					WriteRegs()
				}
			}
			RefreshLocation()
			if (g_loc_ok != 0)
			{
				SetStopLine(g_loc_line)
				g_loc_dirty = 1
			}
			Return
		}

		/* Synchronous run-to (short waits only — OK inside a click handler). */
		UInt_64 RunToSync(UInt_64 addr)
		{
			if (g_state != ST_STOPPED)
				Return 1
			if (addr == 0)
				Return 1
			if (g_have_regs != 0)
			{
				if (g_rip == addr)
					Return 0
			}
			/* Step off current BP first. ArmBreakpoints does BpRemoveAll — so
			   plant the temporary run-to INT3 AFTER arming, or it is wiped. */
			if (StepOffBreakpoint() != 0)
				Return 1
			ArmBreakpoints()
			UInt_64 userBi = FindBpAt(addr)
			UInt_64 temp = 0
			UInt_64 orig = 0
			if (userBi == BP_NONE)
			{
				orig = Debug.PeekData(g_pid, addr)
				UInt_64 patched = orig - (orig & 255)
				patched = patched + 204
				if (Debug.PokeData(g_pid, addr, patched) != 0)
					Return 1
				temp = 1
			}
			UInt_64 rc = Debug.Cont(g_pid, 0)
			if (rc != 0)
			{
				if (temp != 0)
					Debug.PokeData(g_pid, addr, orig)
				Return 1
			}
			g_state = ST_RUNNING
			g_have_regs = 0
			UInt_64 wr = WaitChildQuick(g_pid)
			if (temp != 0)
				Debug.PokeData(g_pid, addr, orig)
			if (wr != g_pid)
				Return 1
			OnStop(g_wait_status)
			if (temp != 0)
			{
				if (g_state == ST_STOPPED)
				{
					if (g_have_regs != 0)
					{
						if (g_rip == addr + 1)
						{
							g_rip = addr
							g_regs[REG_RIP] = addr
							WriteRegs()
							RefreshLocation()
							if (g_loc_ok != 0)
							{
								SetStopLine(g_loc_line)
								g_loc_dirty = 1
							}
						}
					}
				}
			}
			Return 0
		}

		UInt_64 SourceStepDone(UInt_64 startOk, UInt_64 startLine, Char_8 *startFile, UInt_64 startRip)
		{
			if (g_state != ST_STOPPED)
				Return 1
			/* New BP elsewhere finishes the step; same-site hit does not. */
			if (g_bp_hit < BP_MAX)
			{
				if (g_rip == startRip)
				{
					g_bp_hit = BP_NONE
					Return 0
				}
				if (startOk != 0)
				{
					if (g_loc_ok != 0)
					{
						if (g_loc_line == startLine)
						{
							if (LocPathEq(g_loc_file, startFile) != 0)
							{
								g_bp_hit = BP_NONE
								Return 0
							}
						}
					}
				}
				Return 1
			}
			if (startOk == 0)
			{
				if (g_rip != startRip)
					Return 1
				Return 0
			}
			if (g_loc_ok == 0)
				Return 0
			if (g_loc_line != startLine)
				Return 1
			if (LocPathEq(g_loc_file, startFile) == 0)
				Return 1
			Return 0
		}

		/* Tick hook kept for compatibility — stepping is synchronous now. */
		UInt_64 StepTick()
		{
			Return 0
		}

		UInt_64 StepPending()
		{
			Return 0
		}

		UInt_64 SourceStepLoop(UInt_64 kind)
		{
			if (g_state != ST_STOPPED)
			{
				Char_8 e[] = "Not stopped"
				SetMsg(e)
				Return 1
			}
			ClearStep()
			g_bp_hit = BP_NONE
			if (g_have_regs == 0)
				RefreshRegs()
			if (g_loc_ok == 0)
				RefreshLocation()
			UInt_64 startOk = g_loc_ok
			UInt_64 startLine = g_loc_line
			UInt_64 startRip = g_rip
			Char_8 startFile[256]
			startFile[0] = 0
			if (startOk != 0)
				CopyZ(startFile, g_loc_file, 256)
			Char_8 m0[] = "Stepping"
			SetMsg(m0)
			/* Step Over: strip software BPs, then single-step to the next
			   DWARF line. Re-planting INT3 after step-off shares an 8-byte
			   poke word with the next insn and left SingleStep stuck. */
			if (kind == STEP_OVER)
			{
				UInt_64 addrBuf = Libc.Malloc(8)
				if (addrBuf == 0)
				{
					Char_8 e0[] = "step alloc failed"
					SetMsg(e0)
					Return 1
				}
				UInt_64 *ap = (UInt_64 *)addrBuf
				ap[0] = 0
				UInt_64 ip0 = FileIp(g_rip)
				UInt_64 nrc = Dwarf.NextLineAddr(ip0, addrBuf)
				UInt_64 next = ap[0]
				Libc.Free(addrBuf)
				if (nrc != 0)
				{
					Char_8 e1[] = "no next source line"
					SetMsg(e1)
					Return 1
				}
				UInt_64 target = next + g_bias
				g_bp_hit = BP_NONE
				/* Restore all original bytes — do not replant until the step
				   finishes (replant poke can clobber neighboring insns). */
				BpRemoveAll()
				UInt_64 guard = 0
				While (guard < 256)
				{
					++guard
					if (g_state != ST_STOPPED)
					{
						ArmBreakpoints()
						Char_8 m1[] = "Process ended"
						SetMsg(m1)
						Return 0
					}
					if (g_have_regs != 0)
					{
						if (g_rip >= target)
							Break
					}
					UInt_64 before = g_rip
					UInt_64 rc = StepInsn()
					if (rc != 0)
					{
						ArmBreakpoints()
						Char_8 e2[] = "step over failed"
						SetMsg(e2)
						Return 1
					}
					if (g_state == ST_STOPPED)
					{
						if (g_rip == before)
						{
							ArmBreakpoints()
							Char_8 e3[] = "step stuck"
							SetMsg(e3)
							Return 1
						}
					}
					if (SourceStepDone(startOk, startLine, startFile, startRip) != 0)
						Break
				}
				ArmBreakpoints()
				RefreshLocation()
				if (g_loc_ok != 0)
				{
					SetStopLine(g_loc_line)
					g_loc_dirty = 1
				}
				Char_8 m2[] = "Stepped over"
				SetMsg(m2)
				Return 0
			}
			BpRemoveAll()
			UInt_64 guard = 0
			While (guard < 4096)
			{
				++guard
				if (g_state != ST_STOPPED)
				{
					ArmBreakpoints()
					Char_8 m1[] = "Process ended"
					SetMsg(m1)
					Return 0
				}
				UInt_64 callRip = g_rip
				UInt_64 clen = CallLenAt(callRip)
				UInt_64 before = g_rip
				UInt_64 rc = StepInsn()
				if (rc == 0)
				{
					if (g_state == ST_STOPPED)
					{
						if (clen != 0)
						{
							if (g_loc_ok == 0)
								rc = RunToSync(callRip + clen)
						}
					}
				}
				if (rc != 0)
				{
					ArmBreakpoints()
					Char_8 e2[] = "step failed"
					SetMsg(e2)
					Return 1
				}
				if (g_state == ST_STOPPED)
				{
					if (g_rip == before)
					{
						ArmBreakpoints()
						Char_8 e3[] = "step stuck"
						SetMsg(e3)
						Return 1
					}
				}
				if (SourceStepDone(startOk, startLine, startFile, startRip) != 0)
				{
					ArmBreakpoints()
					if (g_bp_hit < BP_MAX)
						Return 0
					Char_8 m3[] = "Stepped into"
					SetMsg(m3)
					Return 0
				}
			}
			ArmBreakpoints()
			Char_8 et[] = "step timeout"
			SetMsg(et)
			Return 1
		}

		/* Source-level step into (F11). */
		UInt_64 StepInto()
		{
			Return SourceStepLoop(STEP_INTO)
		}

		/* Source-level step over (F10). */
		UInt_64 StepOver()
		{
			Return SourceStepLoop(STEP_OVER)
		}

		/* Compat: instruction step used to be the only Step. */
		UInt_64 Step()
		{
			Return StepInto()
		}

		UInt_64 Pause()
		{
			if (g_state != ST_RUNNING)
			{
				Char_8 e[] = "Not running"
				SetMsg(e)
				Return 1
			}
			Debug.Kill(g_pid, SIGSTOP)
			WaitChildAlive(g_pid)
			OnStop(g_wait_status)
			Return 0
		}

		UInt_64 Stop()
		{
			if (g_pid == 0)
			{
				g_state = ST_IDLE
				ClearArmedMeta()
				ClearLoc()
				Char_8 e[] = "Not attached"
				SetMsg(e)
				Return 1
			}
			if (g_state == ST_RUNNING)
			{
				Debug.Kill(g_pid, SIGSTOP)
				WaitChildAlive(g_pid)
				g_state = ST_STOPPED
			}
			BpRemoveAll()
			Debug.Detach(g_pid)
			Debug.Kill(g_pid, SIGKILL)
			WaitChildAlive(g_pid)
			g_pid = 0
			g_state = ST_IDLE
			g_have_regs = 0
			g_rip = 0
			ClearArmedMeta()
			ClearLoc()
			ClearStep()
			Build.AbortIoCapture()
			Char_8 m[] = "Stopped"
			SetMsg(m)
			Return 0
		}

		UInt_64 HitBp()
		{
			Return g_bp_hit
		}

		UInt_64 ArmedCount()
		{
			UInt_64 n = 0
			UInt_64 i = 0
			UInt_64 c = Breakpoints.Count()
			While (i < c)
			{
				if (g_bp_ins[i] != 0)
					n = n + 1
				++i
			}
			Return n
		}

		/* Drop planted INT3s and clear the gutter list. */
		Void ClearAllBreakpoints()
		{
			if (g_state == ST_STOPPED)
				BpRemoveAll()
			ClearArmedMeta()
			Breakpoints.ClearAll()
			Char_8 m[] = "Breakpoints cleared"
			SetMsg(m)
			Return
		}

		/* Re-plant after gutter toggles while stopped. */
		Void SyncBreakpoints()
		{
			if (g_state != ST_STOPPED)
				Return
			BpRemoveAll()
			ArmBreakpoints()
			Return
		}

		UInt_64 Poll()
		{
			if (g_state != ST_RUNNING)
				Return 0
			if (g_pid == 0)
				Return 0
			UInt_64 r = WaitChild(g_pid, WNOHANG)
			if (r == 0)
				Return 0
			if (r != g_pid)
				Return 0
			OnStop(g_wait_status)
			if (g_runto_active != 0)
				FinishRunTo()
			Return 1
		}

		/* Wait until stop while pumping Wayland (never raw blocking waitpid). */
		UInt_64 WaitForStop()
		{
			if (g_state != ST_RUNNING)
				Return 1
			if (g_pid == 0)
				Return 1
			UInt_64 r = WaitChildAlive(g_pid)
			if (r != g_pid)
				Return 1
			OnStop(g_wait_status)
			if (g_runto_active != 0)
				FinishRunTo()
			Return 0
		}
	}
}
