/* Windows x64 debug session: breakpoints, continue, source step, pause, stack, watches. */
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
Extern "kernel32.dll" UInt_32 DebugBreakProcess(UInt_64 handle)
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
		Const UInt_64 LOCAL_TYPE_CAP = 32
		Const UInt_64 LOCAL_VAL_CAP = 128
		Const UInt_64 FRAME_LAB_CAP = 96
		Const UInt_64 WATCH_MAX = 64
		Const UInt_64 WATCH_AUTO = 0
		Const UInt_64 WATCH_MANUAL = 1
		/* Display type ids: 0 = default (DWARF), then primitives / formats. */
		Const UInt_64 WATCH_TY_DEFAULT = 0
		Const UInt_64 WATCH_TY_BOOL = 1
		Const UInt_64 WATCH_TY_CHAR = 2
		Const UInt_64 WATCH_TY_U8 = 3
		Const UInt_64 WATCH_TY_U16 = 4
		Const UInt_64 WATCH_TY_U32 = 5
		Const UInt_64 WATCH_TY_U64 = 6
		Const UInt_64 WATCH_TY_S8 = 7
		Const UInt_64 WATCH_TY_S16 = 8
		Const UInt_64 WATCH_TY_S32 = 9
		Const UInt_64 WATCH_TY_S64 = 10
		Const UInt_64 WATCH_TY_F32 = 11
		Const UInt_64 WATCH_TY_F64 = 12
		Const UInt_64 WATCH_TY_PTR = 13
		Const UInt_64 WATCH_TY_HEX = 14
		Const UInt_64 WATCH_TY_N = 15
		/* Async source-step (driven from ehs::Ui::Tick — never block the Wayland loop). */
		Const UInt_64 STEP_NONE = 0
		Const UInt_64 STEP_INTO = 1
		Const UInt_64 STEP_OVER = 2
		Const UInt_64 HEAP_ARR_CAP = 256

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
		Char_8 g_local_val[8192]
		Char_8 g_local_type[2048]
		Char_8 g_local_def[2048]
		UInt_64 g_local_param[64]
		UInt_64 g_local_kind[64]
		UInt_64 g_local_sz[64]
		UInt_64 g_local_addr[64]
		/* Flattened watch rows: locals plus expanded class members. */
		Const UInt_64 WATCH_VIEW_MAX = 256
		Const UInt_64 WATCH_KEY_CAP = 64
		UInt_64 g_view_n = 0
		UInt_64 g_view_loc[256]
		UInt_64 g_view_depth[256]
		UInt_64 g_view_expn[256]
		UInt_64 g_view_open[256]
		Char_8 g_view_name[16384]
		Char_8 g_view_type[8192]
		Char_8 g_view_val[32768]
		Char_8 g_view_key[16384]
		UInt_64 g_exp_n = 0
		Char_8 g_exp_key[4096]
		/* Per-name display override (0 = default type). Survives RefreshLocals. */
		UInt_64 g_ov_n = 0
		Char_8 g_ov_name[4096]
		UInt_64 g_ov_ty[64]
		/* Pinned watches survive frame switches (heap for UInt_64 slots). */
		UInt_64 g_man_n = 0
		Char_8 g_man_name[4096]
		Char_8 g_man_type[2048]
		UInt_64 g_man_frame_heap = 0
		UInt_64 g_man_off_heap = 0
		UInt_64 g_man_size_heap = 0
		UInt_64 g_man_param[64]
		/* Size typed on a pointer row: base name → "16" or "n". */
		UInt_64 g_hsz_n = 0
		Char_8 g_hsz_base[4096]
		Char_8 g_hsz_spec[2048]
		/* Heap-array watch parse: buf[16] or buf[n]. Deref: *t. */
		Char_8 g_watch_expr[64]
		Char_8 g_sz_text[32]
		Char_8 g_parse_num[32]
		Char_8 g_disp_name[64]
		Char_8 g_heap_base[64]
		Char_8 g_heap_svar[64]
		Char_8 g_find_type[32]
		UInt_64 g_heap_count = 0
		UInt_64 g_heap_use_var = 0
		UInt_64 g_heap_deref = 0
		UInt_64 g_find_fr = 0
		UInt_64 g_find_off = 0
		UInt_64 g_find_sz = 0
		UInt_64 g_find_param = 0
		UInt_64 g_heap_count_ok = 0
		Char_8 g_type_scratch[32]
		Char_8 g_ty_default[] = "Default"
		Char_8 g_ty_bool[] = "Bool"
		Char_8 g_ty_char[] = "Char_8"
		Char_8 g_ty_u8[] = "UInt_8"
		Char_8 g_ty_u16[] = "UInt_16"
		Char_8 g_ty_u32[] = "UInt_32"
		Char_8 g_ty_u64[] = "UInt_64"
		Char_8 g_ty_s8[] = "SInt_8"
		Char_8 g_ty_s16[] = "SInt_16"
		Char_8 g_ty_s32[] = "SInt_32"
		Char_8 g_ty_s64[] = "SInt_64"
		Char_8 g_ty_ptr[] = "Ptr"
		Char_8 g_ty_hex[] = "Hex"
		Char_8 g_ty_f32[] = "Float_32"
		Char_8 g_ty_f64[] = "Float_64"
		Char_8 g_ty_bool_arr[] = "Bool[]"
		Char_8 g_ty_char_arr[] = "Char_8[]"
		Char_8 g_ty_u8_arr[] = "UInt_8[]"
		Char_8 g_ty_u16_arr[] = "UInt_16[]"
		Char_8 g_ty_u32_arr[] = "UInt_32[]"
		Char_8 g_ty_u64_arr[] = "UInt_64[]"
		Char_8 g_ty_s8_arr[] = "SInt_8[]"
		Char_8 g_ty_s16_arr[] = "SInt_16[]"
		Char_8 g_ty_s32_arr[] = "SInt_32[]"
		Char_8 g_ty_s64_arr[] = "SInt_64[]"
		Char_8 g_ty_ptr_arr[] = "Ptr[]"
		Char_8 g_ty_f32_arr[] = "Float_32[]"
		Char_8 g_ty_f64_arr[] = "Float_64[]"
		Char_8 g_ty_true[] = "True"
		Char_8 g_ty_false[] = "False"
		Char_8 g_ty_uint64[] = "UInt_64"
		Char_8 g_watch_ellipsis[] = ", ..."
		Char_8 g_heap_null[] = "null"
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
		UInt_64 g_proc = 0
		UInt_64 g_tid = 0
		UInt_64 g_stop_tid = 0
		UInt_64 g_pending = 0
		UInt_64 g_base = 0
		UInt_64 g_event = 0
		UInt_64 g_image_end = 0
		UInt_64 g_entry = 0
		UInt_64 g_entry_orig = 0
		UInt_64 g_entry_on = 0
		UInt_64 g_sys_bp = 0
		UInt_64 g_pause_req = 0
		UInt_64 g_pref = 0
		UInt_64 g_main_tid = 0
		UInt_64 g_inspect_tid = 0

		UInt_64 EnsureEventBuf()
		{
			if (g_event == 0)
				g_event = ehs::Libc::Malloc(256)
			if (g_event == 0)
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

		UInt_64 CtxBuf()
		{
			UInt_64 raw = ehs::Libc::Malloc(1264)
			if (raw == 0)
				Return 0
			ehs::Libc::Memset(raw, 0, 1264)
			UInt_64 ctx = raw
			UInt_64 mis = ctx & 15
			if (mis != 0)
				ctx = ctx + (16 - mis)
			Return ctx
		}

		UInt_64 CtxQword(UInt_64 ctx, UInt_64 off)
		{
			UInt_64 *p = (UInt_64 *)(ctx + off)
			Return p[0]
		}

		Void SetCtxQword(UInt_64 ctx, UInt_64 off, UInt_64 v)
		{
			UInt_64 *p = (UInt_64 *)(ctx + off)
			p[0] = v
			Return
		}

		UInt_64 OpenDbgThread()
		{
			UInt_64 tid = g_inspect_tid
			if (tid == 0)
				tid = g_stop_tid
			if (tid == 0)
				tid = g_tid
			if (tid == 0)
				Return 0
			Return OpenThread(2097151, 0, tid)
		}

		UInt_64 GetRegisters(UInt_64 regs)
		{
			if (regs == 0)
				Return 1
			UInt_64 th = OpenDbgThread()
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
			CloseHandle(th)
			if (ok == 0)
				Return 1
			UInt_64 *r = (UInt_64 *)regs
			r[0] = CtxQword(ctx, 240)
			r[1] = CtxQword(ctx, 232)
			r[2] = CtxQword(ctx, 224)
			r[3] = CtxQword(ctx, 216)
			r[4] = CtxQword(ctx, 160)
			r[5] = CtxQword(ctx, 144)
			r[6] = CtxQword(ctx, 208)
			r[7] = CtxQword(ctx, 200)
			r[8] = CtxQword(ctx, 192)
			r[9] = CtxQword(ctx, 184)
			r[10] = CtxQword(ctx, 120)
			r[11] = CtxQword(ctx, 128)
			r[12] = CtxQword(ctx, 136)
			r[13] = CtxQword(ctx, 168)
			r[14] = CtxQword(ctx, 176)
			r[15] = 0
			r[16] = CtxQword(ctx, 248)
			UInt_16 *cs = (UInt_16 *)(ctx + 56)
			r[17] = cs[0]
			UInt_32 *fl = (UInt_32 *)(ctx + 68)
			r[18] = fl[0]
			r[19] = CtxQword(ctx, 152)
			UInt_16 *ss = (UInt_16 *)(ctx + 66)
			r[20] = ss[0]
			Return 0
		}

		UInt_64 SetRegisters(UInt_64 regs)
		{
			if (regs == 0)
				Return 1
			UInt_64 th = OpenDbgThread()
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
			UInt_64 *r = (UInt_64 *)regs
			SetCtxQword(ctx, 248, r[16])
			SetCtxQword(ctx, 160, r[4])
			SetCtxQword(ctx, 152, r[19])
			UInt_32 *fl = (UInt_32 *)(ctx + 68)
			UInt_64 flags = r[18]
			flags = flags & 18446744073709551359
			fl[0] = flags
			ok = SetThreadContext(th, ctx)
			CloseHandle(th)
			if (ok == 0)
				Return 1
			Return 0
		}

		UInt_64 SetTrapFlag(UInt_64 on)
		{
			UInt_64 th = OpenDbgThread()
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
			UInt_32 *fl = (UInt_32 *)(ctx + 68)
			UInt_64 flags = fl[0]
			if (on != 0)
				flags = flags | 256
			else
				flags = flags & 18446744073709551359
			fl[0] = flags
			ok = SetThreadContext(th, ctx)
			CloseHandle(th)
			if (ok == 0)
				Return 1
			Return 0
		}

		UInt_64, Bool PeekDataOk(UInt_64 addr)
		{
			if (g_proc == 0)
				Return 0, False
			UInt_64 buf = ehs::Libc::Malloc(8)
			if (buf == 0)
				Return 0, False
			ehs::Libc::Memset(buf, 0, 8)
			UInt_64 got = ehs::Libc::Malloc(8)
			UInt_32 ok = ReadProcessMemory(g_proc, addr, buf, 8, got)
			UInt_64 *wp = (UInt_64 *)buf
			UInt_64 word = wp[0]
			ehs::Libc::Free(buf)
			if (got != 0)
				ehs::Libc::Free(got)
			if (ok == 0)
				Return 0, False
			Return word, True
		}

		UInt_64 PeekData(UInt_64 addr)
		{
			UInt_64 word, Bool fine = PeekDataOk(addr)
			if (fine == False)
				Return 0
			Return word
		}

		UInt_64 PokeData(UInt_64 addr, UInt_64 value)
		{
			if (g_proc == 0)
				Return 1
			UInt_64 buf = ehs::Libc::Malloc(8)
			if (buf == 0)
				Return 1
			UInt_64 *wp = (UInt_64 *)buf
			wp[0] = value
			UInt_64 wrote = ehs::Libc::Malloc(8)
			UInt_32 ok = WriteProcessMemory(g_proc, addr, buf, 8, wrote)
			FlushInstructionCache(g_proc, addr, 8)
			ehs::Libc::Free(buf)
			if (wrote != 0)
				ehs::Libc::Free(wrote)
			if (ok == 0)
				Return 1
			Return 0
		}

		UInt_64 ReadByte(UInt_64 addr)
		{
			UInt_64 w, Bool fine = PeekDataOk(addr)
			if (fine == False)
				Return 0
			Return w & 255
		}

		UInt_64 WriteByte(UInt_64 addr, UInt_64 value)
		{
			UInt_64 w, Bool fine = PeekDataOk(addr)
			if (fine == False)
				Return 1
			UInt_64 nw = w - (w & 255)
			nw = nw + (value & 255)
			Return PokeData(addr, nw)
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

		UInt_64 ContinuePending()
		{
			if (g_pending == 0)
				Return 0
			UInt_32 pid = g_pid
			UInt_32 tid = g_stop_tid
			ContinueDebugEvent(pid, tid, 65538)
			g_pending = 0
			Return 0
		}

		UInt_64 SingleStep()
		{
			if (g_pending == 0)
				Return 1
			if (SetTrapFlag(1) != 0)
				Return 1
			ContinuePending()
			Return 0
		}

		UInt_64 DoCont()
		{
			if (g_pending == 0)
				Return 1
			SetTrapFlag(0)
			ContinuePending()
			Return 0
		}

		UInt_64 HandleDebugEvent(UInt_64 waitMs)
		{
			if (EnsureEventBuf() != 0)
				Return 0
			UInt_32 ok = WaitForDebugEvent(g_event, waitMs)
			if (ok == 0)
				Return 0
			UInt_32 *w = (UInt_32 *)g_event
			UInt_64 code = w[0]
			UInt_64 pid = w[1]
			UInt_64 tid = w[2]
			g_tid = tid
			if (code == 3)
			{
				/* CREATE_PROCESS_DEBUG_EVENT: the kernel hands the debugger an
				   image-file handle that must be closed or the exe stays locked. */
				UInt_64 *hf = (UInt_64 *)(g_event + 16)
				if (hf[0] != 0)
					CloseHandle(hf[0])
				UInt_64 *bp = (UInt_64 *)(g_event + 40)
				g_base = bp[0]
				ComputeBias()
				g_sys_bp = 0
				ContinueDebugEvent(pid, tid, 65538)
				Return 1
			}
			if (code == 6)
			{
				/* LOAD_DLL_DEBUG_EVENT: close the DLL image-file handle. */
				UInt_64 *dh = (UInt_64 *)(g_event + 16)
				if (dh[0] != 0)
					CloseHandle(dh[0])
				ContinueDebugEvent(pid, tid, 65538)
				Return 1
			}
			if (code == 5)
			{
				UInt_32 *ec = (UInt_32 *)(g_event + 16)
				UInt_64 exitCode = ec[0]
				ContinueDebugEvent(pid, tid, 65538)
				g_wait_status = (exitCode & 255) * 256
				g_pending = 0
				Return 2
			}
			if (code == 1)
			{
				UInt_32 *ex = (UInt_32 *)(g_event + 16)
				UInt_64 exc = ex[0]
				g_stop_tid = tid
				g_inspect_tid = tid
				g_pending = 1
				if (exc == 2147483652)
				{
					SetTrapFlag(0)
					g_wait_status = 1407
					Return 3
				}
				if (exc == 2147483651)
				{
					if (g_pause_req != 0)
					{
						g_pause_req = 0
						if (g_main_tid != 0)
							g_inspect_tid = g_main_tid
						g_wait_status = 1407
						Return 3
					}
					UInt_64 rip = 0
					if (EnsureRegsHeap() == 0)
					{
						if (GetRegisters(g_regs_heap) == 0)
						{
							UInt_64 *r = (UInt_64 *)g_regs_heap
							rip = r[16]
						}
					}
					if (g_sys_bp == 0)
					{
						if (InImage(rip) == 0)
						{
							g_sys_bp = 1
							ArmEntry()
							ContinuePending()
							Return 1
						}
					}
					if (g_entry_on != 0)
					{
						if (rip == g_entry)
							DisarmEntry()
						elif (rip == g_entry + 1)
						{
							UInt_64 regsTmp = g_regs_heap
							if (regsTmp != 0)
							{
								UInt_64 *rr = (UInt_64 *)regsTmp
								rr[16] = g_entry
								SetRegisters(regsTmp)
							}
							DisarmEntry()
						}
					}
					g_wait_status = 1407
					Return 3
				}
				g_wait_status = 1407
				Return 3
			}
			ContinueDebugEvent(pid, tid, 65538)
			Return 1
		}

		UInt_64 EnsureBpHeaps()
		{
			if (g_bp_file_addr_heap == 0)
			{
				g_bp_file_addr_heap = ehs::Libc::Malloc(512)
				if (g_bp_file_addr_heap == 0)
					Return 1
				ehs::Libc::Memset(g_bp_file_addr_heap, 0, 512)
			}
			if (g_bp_addr_heap == 0)
			{
				g_bp_addr_heap = ehs::Libc::Malloc(512)
				if (g_bp_addr_heap == 0)
					Return 1
				ehs::Libc::Memset(g_bp_addr_heap, 0, 512)
			}
			if (g_bp_orig_heap == 0)
			{
				g_bp_orig_heap = ehs::Libc::Malloc(512)
				if (g_bp_orig_heap == 0)
					Return 1
				ehs::Libc::Memset(g_bp_orig_heap, 0, 512)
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

		/* Wait for a debuggee stop. options WNOHANG returns 0 when still running. */
		UInt_64 WaitChild(UInt_64 pid, UInt_64 options)
		{
			g_wait_status = 0
			if (g_pid == 0)
				Return 0
			UInt_64 waitMs = 0
			if (options == 0)
				waitMs = 50
			UInt_64 guard = 0
			While (1)
			{
				UInt_64 kind = HandleDebugEvent(waitMs)
				if (kind == 3)
					Return g_pid
				if (kind == 2)
					Return g_pid
				if (kind == 0)
				{
					if (options != 0)
						Return 0
				}
				++guard
				if (options != 0)
				{
					if (kind == 1)
						Return 0
					Return 0
				}
				if (guard > 200000)
					Return 0
			}
			Return 0
		}

		UInt_64 WaitChildQuick(UInt_64 pid)
		{
			UInt_64 r = WaitChild(pid, 0)
			if (r == pid)
				Return r
			Return 0
		}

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
				UInt_64 alive = ehs::Window::PumpWait(16)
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
			if (ehs::Libc::StrCmp(a, b) == 0)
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
				if (ch == 92)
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
				if (ch2 == 92)
					bb = i + 1
				++i
			}
			Char_8 *an = a + ab
			Char_8 *bn = b + bb
			if (ehs::Libc::StrCmp(an, bn) == 0)
				Return 1
			Return 0
		}

		Void ComputeBias()
		{
			g_bias = 0
			g_image_end = 0
			g_entry = 0
			g_pref = 0
			if (g_base == 0)
				Return
			Char_8 mode[] = "rb"
			UInt_64 fp = fopen(g_exe, mode)
			if (fp == 0)
				Return
			UInt_64 hdr = ehs::Libc::Malloc(128)
			if (hdr == 0)
			{
				fclose(fp)
				Return
			}
			UInt_64 n = fread(hdr, 1, 128, fp)
			fclose(fp)
			if (n < 64)
			{
				ehs::Libc::Free(hdr)
				Return
			}
			UInt_8 *b = (UInt_8 *)hdr
			if (b[0] != 77)
			{
				ehs::Libc::Free(hdr)
				Return
			}
			UInt_64 lfanew = b[60]
			lfanew = lfanew | (b[61] * 256)
			lfanew = lfanew | (b[62] * 65536)
			lfanew = lfanew | (b[63] * 16777216)
			ehs::Libc::Free(hdr)
			fp = fopen(g_exe, mode)
			if (fp == 0)
				Return
			UInt_64 need = lfanew + 88
			UInt_64 buf = ehs::Libc::Malloc(need)
			if (buf == 0)
			{
				fclose(fp)
				Return
			}
			n = fread(buf, 1, need, fp)
			fclose(fp)
			if (n < need)
			{
				ehs::Libc::Free(buf)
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
			UInt_64 entryRva = 0
			i = 0
			at = lfanew + 40
			While (i < 4)
			{
				UInt_64 ch2 = p[at + i]
				ch2 = ch2 & 255
				UInt_64 sh2 = ch2
				UInt_64 k2 = 0
				While (k2 < i)
				{
					sh2 = sh2 * 256
					++k2
				}
				entryRva = entryRva | sh2
				++i
			}
			UInt_64 imageSize = 0
			i = 0
			at = lfanew + 80
			While (i < 4)
			{
				UInt_64 ch3 = p[at + i]
				ch3 = ch3 & 255
				UInt_64 sh3 = ch3
				UInt_64 k3 = 0
				While (k3 < i)
				{
					sh3 = sh3 * 256
					++k3
				}
				imageSize = imageSize | sh3
				++i
			}
			ehs::Libc::Free(buf)
			g_pref = pref
			if (g_base >= pref)
				g_bias = g_base - pref
			g_entry = g_base + entryRva
			if (imageSize != 0)
				g_image_end = g_base + imageSize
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
			g_hsz_n = 0
			g_ov_n = 0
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
				g_frame_rip_heap = ehs::Libc::Malloc(bytes)
				if (g_frame_rip_heap == 0)
					Return 1
				ehs::Libc::Memset(g_frame_rip_heap, 0, bytes)
			}
			if (g_frame_rbp_heap == 0)
			{
				g_frame_rbp_heap = ehs::Libc::Malloc(bytes)
				if (g_frame_rbp_heap == 0)
					Return 1
				ehs::Libc::Memset(g_frame_rbp_heap, 0, bytes)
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
			Return base + i * LOCAL_VAL_CAP
		}

		Char_8 *LocalTypeSlot(UInt_64 i)
		{
			Char_8 *base = g_local_type
			Return base + i * LOCAL_TYPE_CAP
		}

		Char_8 *LocalDefSlot(UInt_64 i)
		{
			Char_8 *base = g_local_def
			Return base + i * LOCAL_TYPE_CAP
		}

		Char_8 *ManNameSlot(UInt_64 i)
		{
			Char_8 *base = g_man_name
			Return base + i * LOCAL_NAME_CAP
		}

		Char_8 *ManTypeSlot(UInt_64 i)
		{
			Char_8 *base = g_man_type
			Return base + i * LOCAL_TYPE_CAP
		}

		Char_8 *OvNameSlot(UInt_64 i)
		{
			Char_8 *base = g_ov_name
			Return base + i * LOCAL_NAME_CAP
		}

		Char_8 *HszBaseSlot(UInt_64 i)
		{
			Char_8 *base = g_hsz_base
			Return base + i * LOCAL_NAME_CAP
		}

		Char_8 *HszSpecSlot(UInt_64 i)
		{
			Char_8 *base = g_hsz_spec
			Return base + i * 32
		}

		Char_8 *HeapSizeSpec(Char_8 *base)
		{
			g_sz_text[0] = 0
			if (base == 0)
				Return g_sz_text
			UInt_64 i = 0
			While (i < g_hsz_n)
			{
				if (NameEqCap(HszBaseSlot(i), base) != 0)
				{
					CopyNameCap(g_sz_text, HszSpecSlot(i), 32)
					Return g_sz_text
				}
				++i
			}
			Return g_sz_text
		}

		Void SetHeapSizeSpec(Char_8 *base, Char_8 *spec)
		{
			if (base == 0)
				Return
			if (base[0] == 0)
				Return
			UInt_64 i = 0
			UInt_64 hit = WATCH_MAX
			While (i < g_hsz_n)
			{
				if (NameEqCap(HszBaseSlot(i), base) != 0)
				{
					hit = i
					Break
				}
				++i
			}
			UInt_64 empty = 1
			if (spec != 0)
			{
				if (spec[0] != 0)
					empty = 0
			}
			if (empty != 0)
			{
				if (hit >= g_hsz_n)
					Return
				UInt_64 k = hit
				While (k + 1 < g_hsz_n)
				{
					CopyNameCap(HszBaseSlot(k), HszBaseSlot(k + 1), LOCAL_NAME_CAP)
					CopyNameCap(HszSpecSlot(k), HszSpecSlot(k + 1), 32)
					++k
				}
				g_hsz_n = g_hsz_n - 1
				Return
			}
			if (hit < g_hsz_n)
			{
				CopyNameCap(HszSpecSlot(hit), spec, 32)
				Return
			}
			if (g_hsz_n >= WATCH_MAX)
				Return
			CopyNameCap(HszBaseSlot(g_hsz_n), base, LOCAL_NAME_CAP)
			CopyNameCap(HszSpecSlot(g_hsz_n), spec, 32)
			g_hsz_n = g_hsz_n + 1
			Return
		}

		Void AppendWatchOrHeap(Char_8 *name, UInt_64 offBits, UInt_64 sz, UInt_64 param, UInt_64 kind, UInt_64 rbp)
		{
			if (name == 0)
				Return
			Char_8 spec[32]
			CopyNameCap(spec, HeapSizeSpec(name), 32)
			if (spec[0] != 0)
			{
				if (TypeNameHasStar(g_type_scratch) != 0)
				{
					Char_8 expr[64]
					UInt_64 p = 0
					While (name[p] != 0)
					{
						if (p + 2 >= LOCAL_NAME_CAP)
							Break
						expr[p] = name[p]
						++p
					}
					expr[p] = 91
					++p
					UInt_64 q = 0
					While (spec[q] != 0)
					{
						if (p + 2 >= LOCAL_NAME_CAP)
							Break
						expr[p] = spec[q]
						++p
						++q
					}
					expr[p] = 93
					expr[p + 1] = 0
					if (ParseWatchExpr(expr) == 1)
					{
						Char_8 ptrTy[32]
						CopyZType(ptrTy, g_type_scratch)
						CopyHeapArrType(g_type_scratch, ptrTy)
						AppendHeapArrayWatch(name, offBits, param, kind, rbp)
						Return
					}
				}
			}
			AppendWatch(name, offBits, sz, param, kind, rbp)
			Return
		}

		UInt_64 EnsureWatchHeaps()
		{
			UInt_64 bytes = WATCH_MAX * 8
			if (g_man_frame_heap == 0)
			{
				g_man_frame_heap = ehs::Libc::Malloc(bytes)
				if (g_man_frame_heap == 0)
					Return 1
				ehs::Libc::Memset(g_man_frame_heap, 0, bytes)
			}
			if (g_man_off_heap == 0)
			{
				g_man_off_heap = ehs::Libc::Malloc(bytes)
				if (g_man_off_heap == 0)
					Return 1
				ehs::Libc::Memset(g_man_off_heap, 0, bytes)
			}
			if (g_man_size_heap == 0)
			{
				g_man_size_heap = ehs::Libc::Malloc(bytes)
				if (g_man_size_heap == 0)
					Return 1
				ehs::Libc::Memset(g_man_size_heap, 0, bytes)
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

		Void CopyZType(Char_8 *dst, Char_8 *src)
		{
			CopyNameCap(dst, src, LOCAL_TYPE_CAP)
			Return
		}

		UInt_64 TypeEq(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (i < LOCAL_TYPE_CAP)
			{
				UInt_64 ca = 0
				UInt_64 cb = 0
				if (a != 0)
					ca = a[i] & 255
				if (b != 0)
					cb = b[i] & 255
				/* ASCII case-insensitive for type names. */
				if (ca >= 65)
				{
					if (ca <= 90)
						ca = ca + 32
				}
				if (cb >= 65)
				{
					if (cb <= 90)
						cb = cb + 32
				}
				if (ca != cb)
					Return 0
				if (ca == 0)
					Return 1
				++i
			}
			Return 1
		}

		UInt_64 MaskForBytes(UInt_64 bytes)
		{
			if (bytes >= 8)
				Return 18446744073709551615
			if (bytes >= 4)
				Return 4294967295
			if (bytes >= 2)
				Return 65535
			Return 255
		}

		UInt_64 BytesForTypeId(UInt_64 ty, UInt_64 nativeSz)
		{
			if (ty == WATCH_TY_BOOL)
				Return 1
			if (ty == WATCH_TY_CHAR)
				Return 1
			if (ty == WATCH_TY_U8)
				Return 1
			if (ty == WATCH_TY_S8)
				Return 1
			if (ty == WATCH_TY_U16)
				Return 2
			if (ty == WATCH_TY_S16)
				Return 2
			if (ty == WATCH_TY_U32)
				Return 4
			if (ty == WATCH_TY_S32)
				Return 4
			if (ty == WATCH_TY_U64)
				Return 8
			if (ty == WATCH_TY_S64)
				Return 8
			if (ty == WATCH_TY_PTR)
				Return 8
			if (ty == WATCH_TY_F32)
				Return 4
			if (ty == WATCH_TY_F64)
				Return 8
			if (nativeSz == 0)
				Return 8
			if (nativeSz > 8)
				Return 8
			Return nativeSz
		}

		UInt_64 TypeNameIsArray(Char_8 *name)
		{
			if (name == 0)
				Return 0
			UInt_64 i = 0
			While (i < LOCAL_TYPE_CAP)
			{
				UInt_64 ch = name[i] & 255
				if (ch == 0)
					Return 0
				if (ch == 91)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 TypeNameHasStar(Char_8 *name)
		{
			if (name == 0)
				Return 0
			UInt_64 i = 0
			While (i < LOCAL_TYPE_CAP)
			{
				UInt_64 ch = name[i] & 255
				if (ch == 0)
					Return 0
				if (ch == 42)
					Return 1
				++i
			}
			Return 0
		}

		/* UInt_16* → UInt_16. Bare * becomes UInt_8. */
		Void CopyPointeeType(Char_8 *dst, Char_8 *ptrTy)
		{
			if (dst == 0)
				Return
			UInt_64 i = 0
			if (ptrTy != 0)
			{
				While (i + 1 < LOCAL_TYPE_CAP)
				{
					UInt_64 ch = ptrTy[i] & 255
					if (ch == 0)
						Break
					if (ch == 42)
						Break
					if (ch == 91)
						Break
					dst[i] = ch
					++i
				}
			}
			if (i == 0)
			{
				dst[0] = 85
				dst[1] = 73
				dst[2] = 110
				dst[3] = 116
				dst[4] = 95
				dst[5] = 56
				i = 6
			}
			dst[i] = 0
			Return
		}

		UInt_64 PointeeBytesFromType(Char_8 *tyName)
		{
			UInt_64 ty = TypeIdFromName(tyName)
			UInt_64 sz = BytesForTypeId(ty, 1)
			if (sz == 0)
				sz = 1
			if (sz > 8)
				sz = 8
			Return sz
		}

		/* UInt_16* → UInt_16[]. Bare * becomes UInt_8[]. */
		Void CopyHeapArrType(Char_8 *dst, Char_8 *ptrTy)
		{
			if (dst == 0)
				Return
			UInt_64 i = 0
			if (ptrTy != 0)
			{
				While (i + 3 < LOCAL_TYPE_CAP)
				{
					UInt_64 ch = ptrTy[i] & 255
					if (ch == 0)
						Break
					if (ch == 42)
						Break
					if (ch == 91)
						Break
					dst[i] = ch
					++i
				}
			}
			if (i == 0)
			{
				dst[0] = 85
				dst[1] = 73
				dst[2] = 110
				dst[3] = 116
				dst[4] = 95
				dst[5] = 56
				i = 6
			}
			dst[i] = 91
			dst[i + 1] = 93
			dst[i + 2] = 0
			Return
		}

		UInt_64 TypeIdFromName(Char_8 *name)
		{
			if (name == 0)
				Return WATCH_TY_U64
			if (name[0] == 0)
				Return WATCH_TY_U64
			if (TypeEq(name, g_ty_bool) != 0)
				Return WATCH_TY_BOOL
			if (TypeEq(name, g_ty_char) != 0)
				Return WATCH_TY_CHAR
			if (TypeEq(name, g_ty_u8) != 0)
				Return WATCH_TY_U8
			if (TypeEq(name, g_ty_u16) != 0)
				Return WATCH_TY_U16
			if (TypeEq(name, g_ty_u32) != 0)
				Return WATCH_TY_U32
			if (TypeEq(name, g_ty_u64) != 0)
				Return WATCH_TY_U64
			if (TypeEq(name, g_ty_s8) != 0)
				Return WATCH_TY_S8
			if (TypeEq(name, g_ty_s16) != 0)
				Return WATCH_TY_S16
			if (TypeEq(name, g_ty_s32) != 0)
				Return WATCH_TY_S32
			if (TypeEq(name, g_ty_s64) != 0)
				Return WATCH_TY_S64
			if (TypeEq(name, g_ty_f32) != 0)
				Return WATCH_TY_F32
			if (TypeEq(name, g_ty_f64) != 0)
				Return WATCH_TY_F64
			if (TypeEq(name, g_ty_ptr) != 0)
				Return WATCH_TY_PTR
			/* Pointer-ish type names. */
			UInt_64 i = 0
			While (i < LOCAL_TYPE_CAP)
			{
				UInt_64 ch = name[i] & 255
				if (ch == 0)
					Break
				if (ch == 42)
					Return WATCH_TY_PTR
				++i
			}
			if (TypeEq(name, g_ty_hex) != 0)
				Return WATCH_TY_HEX
			Return WATCH_TY_DEFAULT
		}

		Char_8 *WatchTypeAt(UInt_64 i)
		{
			if (i == WATCH_TY_DEFAULT)
				Return g_ty_default
			if (i == WATCH_TY_BOOL)
				Return g_ty_bool
			if (i == WATCH_TY_CHAR)
				Return g_ty_char
			if (i == WATCH_TY_U8)
				Return g_ty_u8
			if (i == WATCH_TY_U16)
				Return g_ty_u16
			if (i == WATCH_TY_U32)
				Return g_ty_u32
			if (i == WATCH_TY_U64)
				Return g_ty_u64
			if (i == WATCH_TY_S8)
				Return g_ty_s8
			if (i == WATCH_TY_S16)
				Return g_ty_s16
			if (i == WATCH_TY_S32)
				Return g_ty_s32
			if (i == WATCH_TY_S64)
				Return g_ty_s64
			if (i == WATCH_TY_F32)
				Return g_ty_f32
			if (i == WATCH_TY_F64)
				Return g_ty_f64
			if (i == WATCH_TY_PTR)
				Return g_ty_ptr
			if (i == WATCH_TY_HEX)
				Return g_ty_hex
			Return g_ty_u64
		}

		Char_8 *WatchArrayTypeAt(UInt_64 i)
		{
			if (i == WATCH_TY_DEFAULT)
				Return g_ty_default
			if (i == WATCH_TY_BOOL)
				Return g_ty_bool_arr
			if (i == WATCH_TY_CHAR)
				Return g_ty_char_arr
			if (i == WATCH_TY_U8)
				Return g_ty_u8_arr
			if (i == WATCH_TY_U16)
				Return g_ty_u16_arr
			if (i == WATCH_TY_U32)
				Return g_ty_u32_arr
			if (i == WATCH_TY_U64)
				Return g_ty_u64_arr
			if (i == WATCH_TY_S8)
				Return g_ty_s8_arr
			if (i == WATCH_TY_S16)
				Return g_ty_s16_arr
			if (i == WATCH_TY_S32)
				Return g_ty_s32_arr
			if (i == WATCH_TY_S64)
				Return g_ty_s64_arr
			if (i == WATCH_TY_F32)
				Return g_ty_f32_arr
			if (i == WATCH_TY_F64)
				Return g_ty_f64_arr
			if (i == WATCH_TY_PTR)
				Return g_ty_ptr_arr
			if (i == WATCH_TY_HEX)
				Return g_ty_hex
			Return g_ty_u64_arr
		}

		/* Prefix of "UInt_16[4]" → UInt_16. Bare "[]" is treated as UInt_8. */
		UInt_64 ArrayElemTyFromName(Char_8 *name)
		{
			if (name == 0)
				Return WATCH_TY_U8
			Char_8 prefix[32]
			UInt_64 i = 0
			While (i + 1 < 32)
			{
				UInt_64 ch = name[i] & 255
				if (ch == 0)
					Break
				if (ch == 91)
					Break
				prefix[i] = ch
				++i
			}
			prefix[i] = 0
			if (prefix[0] == 0)
				Return WATCH_TY_U8
			UInt_64 ty = TypeIdFromName(prefix)
			if (ty == WATCH_TY_DEFAULT)
				Return WATCH_TY_U8
			if (ty == WATCH_TY_HEX)
				Return WATCH_TY_U8
			Return ty
		}

		UInt_64 ArrayViewTy(UInt_64 ov, Char_8 *defName)
		{
			if (ov != WATCH_TY_DEFAULT)
				Return ov
			Return ArrayElemTyFromName(defName)
		}

		UInt_64 ArrayElemBytes(UInt_64 ty)
		{
			if (ty == WATCH_TY_HEX)
				Return 1
			if (ty == WATCH_TY_DEFAULT)
				Return 1
			Return BytesForTypeId(ty, 1)
		}

		Char_8 *WatchDdLabel(UInt_64 ty, UInt_64 watchIndex)
		{
			if (watchIndex < g_local_n)
			{
				if (TypeNameIsArray(LocalDefSlot(watchIndex)) != 0)
					Return WatchArrayTypeAt(ty)
			}
			Return WatchTypeAt(ty)
		}

		UInt_64 WatchTypeCount()
		{
			Return WATCH_TY_N
		}

		/* Arrays may only switch element type when byte size is a multiple of that type. */
		UInt_64 WatchTypeFits(UInt_64 watchIndex, UInt_64 ty)
		{
			if (ty >= WATCH_TY_N)
				Return 0
			if (watchIndex >= g_local_n)
				Return 1
			if (TypeNameIsArray(LocalDefSlot(watchIndex)) == 0)
				Return 1
			if (ty == WATCH_TY_DEFAULT)
				Return 1
			UInt_64 sz = g_local_sz[watchIndex]
			if (sz == 0)
				Return 0
			UInt_64 elem = ArrayElemBytes(ty)
			if (elem == 0)
				Return 0
			if (sz % elem != 0)
				Return 0
			Return 1
		}

		UInt_64 WatchDdCount(UInt_64 watchIndex)
		{
			UInt_64 n = 0
			UInt_64 ty = 0
			While (ty < WATCH_TY_N)
			{
				if (WatchTypeFits(watchIndex, ty) != 0)
					n = n + 1
				++ty
			}
			Return n
		}

		UInt_64 WatchDdTyAt(UInt_64 watchIndex, UInt_64 row)
		{
			UInt_64 seen = 0
			UInt_64 ty = 0
			While (ty < WATCH_TY_N)
			{
				if (WatchTypeFits(watchIndex, ty) != 0)
				{
					if (seen == row)
						Return ty
					seen = seen + 1
				}
				++ty
			}
			Return WATCH_TY_DEFAULT
		}

		UInt_64 OverrideTypeFor(Char_8 *name)
		{
			UInt_64 i = 0
			While (i < g_ov_n)
			{
				if (NameEqCap(OvNameSlot(i), name) != 0)
					Return g_ov_ty[i]
				++i
			}
			Return WATCH_TY_DEFAULT
		}

		Void FmtUDec(Char_8 *dst, UInt_64 v)
		{
			if (v == 0)
			{
				dst[0] = 48
				dst[1] = 0
				Return
			}
			Char_8 rev[24]
			UInt_64 r = 0
			While (v != 0)
			{
				rev[r] = 48 + (v % 10)
				++r
				v = v / 10
			}
			UInt_64 p = 0
			While (r != 0)
			{
				--r
				dst[p] = rev[r]
				++p
			}
			dst[p] = 0
			Return
		}

		Void FmtSDec(Char_8 *dst, UInt_64 v, UInt_64 bytes)
		{
			UInt_64 mask = MaskForBytes(bytes)
			v = v & mask
			UInt_64 sign = 0
			if (bytes >= 8)
			{
				if (v >= 9223372036854775808)
					sign = 1
			}
			elif (bytes >= 4)
			{
				if (v >= 2147483648)
					sign = 1
			}
			elif (bytes >= 2)
			{
				if (v >= 32768)
					sign = 1
			}
			else
			{
				if (v >= 128)
					sign = 1
			}
			if (sign != 0)
			{
				v = mask - v
				v = v + 1
				v = v & mask
				Char_8 tmp[24]
				FmtUDec(tmp, v)
				dst[0] = 45
				UInt_64 p = 0
				While (p + 1 < LOCAL_VAL_CAP)
				{
					UInt_64 ch = tmp[p] & 255
					dst[p + 1] = ch
					if (ch == 0)
						Return
					++p
				}
				dst[LOCAL_VAL_CAP - 1] = 0
				Return
			}
			FmtUDec(dst, v)
			Return
		}

		Void FmtCharVal(Char_8 *dst, UInt_64 v)
		{
			UInt_64 ch = v & 255
			if (ch >= 32)
			{
				if (ch <= 126)
				{
					dst[0] = 39
					dst[1] = ch
					dst[2] = 39
					dst[3] = 0
					Return
				}
			}
			FmtHexLocal(dst, ch, 1)
			Return
		}

		Void FmtWatchValue(Char_8 *dst, UInt_64 word, UInt_64 ty, UInt_64 nativeSz)
		{
			UInt_64 bytes = BytesForTypeId(ty, nativeSz)
			UInt_64 mask = MaskForBytes(bytes)
			UInt_64 v = word & mask
			if (ty == WATCH_TY_DEFAULT)
			{
				ty = TypeIdFromName(g_type_scratch)
				bytes = BytesForTypeId(ty, nativeSz)
				mask = MaskForBytes(bytes)
				v = word & mask
			}
			if (ty == WATCH_TY_BOOL)
			{
				if (v == 0)
					CopyNameCap(dst, g_ty_false, LOCAL_VAL_CAP)
				else
					CopyNameCap(dst, g_ty_true, LOCAL_VAL_CAP)
				Return
			}
			if (ty == WATCH_TY_CHAR)
			{
				FmtCharVal(dst, v)
				Return
			}
			if (ty == WATCH_TY_PTR)
			{
				FmtHexLocal(dst, word, 8)
				Return
			}
			if (ty == WATCH_TY_HEX)
			{
				FmtHexLocal(dst, v, bytes)
				Return
			}
			if (ty == WATCH_TY_F32)
			{
				if (ehs::Dwarf::FmtF32(v, dst, LOCAL_VAL_CAP) == 0)
				{
					dst[0] = 63
					dst[1] = 0
				}
				Return
			}
			if (ty == WATCH_TY_F64)
			{
				if (ehs::Dwarf::FmtF64(v, dst, LOCAL_VAL_CAP) == 0)
				{
					dst[0] = 63
					dst[1] = 0
				}
				Return
			}
			if (ty == WATCH_TY_S8)
			{
				FmtSDec(dst, v, 1)
				Return
			}
			if (ty == WATCH_TY_S16)
			{
				FmtSDec(dst, v, 2)
				Return
			}
			if (ty == WATCH_TY_S32)
			{
				FmtSDec(dst, v, 4)
				Return
			}
			if (ty == WATCH_TY_S64)
			{
				FmtSDec(dst, v, 8)
				Return
			}
			FmtUDec(dst, v)
			Return
		}

		UInt_64 AppendWatchCh(Char_8 *dst, UInt_64 p, UInt_64 ch)
		{
			if (p + 1 >= LOCAL_VAL_CAP)
				Return p
			dst[p] = ch
			Return p + 1
		}

		UInt_64 AppendWatchStr(Char_8 *dst, UInt_64 p, Char_8 *src)
		{
			UInt_64 i = 0
			While (src[i] != 0)
			{
				p = AppendWatchCh(dst, p, src[i] & 255)
				++i
			}
			Return p
		}

		/* Stack arrays: {e0, e1, ...}. Element width comes from the view type. */
		Void FmtWatchArray(Char_8 *dst, UInt_64 addr, UInt_64 sz, UInt_64 ty)
		{
			UInt_64 elem = ArrayElemBytes(ty)
			if (elem == 0)
				elem = 1
			UInt_64 n = sz / elem
			UInt_64 p = 0
			p = AppendWatchCh(dst, p, 123)
			UInt_64 i = 0
			While (i < n)
			{
				if (p + 12 >= LOCAL_VAL_CAP)
				{
					p = AppendWatchStr(dst, p, g_watch_ellipsis)
					Break
				}
				if (i != 0)
				{
					p = AppendWatchCh(dst, p, 44)
					p = AppendWatchCh(dst, p, 32)
				}
				UInt_64 v = PeekBytes(addr + i * elem, elem)
				FmtWatchValue(g_fn_scratch, v, ty, elem)
				p = AppendWatchStr(dst, p, g_fn_scratch)
				++i
			}
			p = AppendWatchCh(dst, p, 125)
			dst[p] = 0
			Return
		}

		/* PEEKDATA needs an aligned address; assemble `sz` little-endian bytes. */
		UInt_64 PeekBytes(UInt_64 addr, UInt_64 sz)
		{
			if (sz == 0)
				sz = 8
			if (sz > 8)
				sz = 8
			UInt_64 out = 0
			UInt_64 mul = 1
			UInt_64 i = 0
			While (i < sz)
			{
				UInt_64 byteAddr = addr + i
				UInt_64 aligned = byteAddr / 8
				aligned = aligned * 8
				UInt_64 word = PeekData(aligned)
				UInt_64 shift = (byteAddr - aligned) * 8
				UInt_64 s = 0
				While (s < shift)
				{
					word = word / 2
					++s
				}
				out = out + (word & 255) * mul
				mul = mul * 256
				++i
			}
			Return out
		}

		/* Read the native scalar, then cast it to the display type. */
		UInt_64 CastScalarWord(UInt_64 word, UInt_64 ov, UInt_64 nativeSz)
		{
			UInt_64 srcTy = TypeIdFromName(g_type_scratch)
			if (ov == WATCH_TY_DEFAULT)
				Return word
			Return ehs::Dwarf::CastWatch(word, srcTy, ov, nativeSz)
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

		/* Auto pointer `buf` stays hidden while `buf[n]` is on the list. */
		UInt_64 DisplayHasHeapView(Char_8 *base)
		{
			if (base == 0)
				Return 0
			if (base[0] == 0)
				Return 0
			UInt_64 i = 0
			While (i < g_local_n)
			{
				Char_8 saved[64]
				CopyNameCap(saved, g_heap_base, LOCAL_NAME_CAP)
				UInt_64 kind = ParseWatchExpr(LocalNameSlot(i))
				UInt_64 hit = 0
				if (kind == 1)
				{
					if (NameEqCap(g_heap_base, base) != 0)
						hit = 1
				}
				CopyNameCap(g_heap_base, saved, LOCAL_NAME_CAP)
				if (hit != 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 WatchNameHasSize(Char_8 *name)
		{
			if (name == 0)
				Return 0
			UInt_64 i = 0
			While (i < LOCAL_NAME_CAP)
			{
				UInt_64 ch = name[i] & 255
				if (ch == 0)
					Return 0
				if (ch == 91)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 LocalCanHeapSize(UInt_64 i)
		{
			if (i >= g_local_n)
				Return 0
			if (WatchNameHasSize(LocalNameSlot(i)) != 0)
				Return 1
			if (TypeNameHasStar(LocalDefSlot(i)) != 0)
				Return 1
			/* After a size is applied the row type becomes UInt_16[] — keep the field. */
			Char_8 *spec = HeapSizeSpec(WatchDisplayName(i))
			if (spec[0] != 0)
				Return 1
			Return 0
		}

		Char_8 *WatchDisplayName(UInt_64 i)
		{
			g_disp_name[0] = 0
			if (i >= g_local_n)
				Return g_disp_name
			Char_8 *nm = LocalNameSlot(i)
			if (ParseWatchExpr(nm) == 1)
			{
				CopyNameCap(g_disp_name, g_heap_base, LOCAL_NAME_CAP)
				Return g_disp_name
			}
			CopyNameCap(g_disp_name, nm, LOCAL_NAME_CAP)
			Return g_disp_name
		}

		Char_8 *WatchSizeText(UInt_64 i)
		{
			g_sz_text[0] = 0
			if (i >= g_local_n)
				Return g_sz_text
			if (ParseWatchExpr(LocalNameSlot(i)) == 1)
			{
				if (g_heap_use_var != 0)
					CopyNameCap(g_sz_text, g_heap_svar, 32)
				else
					FmtUDec(g_sz_text, g_heap_count)
				Return g_sz_text
			}
			CopyNameCap(g_sz_text, HeapSizeSpec(WatchDisplayName(i)), 32)
			Return g_sz_text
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
			if (g_type_scratch[0] == 0)
				CopyZType(g_type_scratch, g_ty_uint64)
			UInt_64 isArr = TypeNameIsArray(g_type_scratch)
			UInt_64 isObj = 0
			if (isArr == 0)
			{
				if (ehs::Dwarf::TypeIsStruct(g_type_scratch) != 0)
					isObj = 1
			}
			if (isArr == 0)
			{
				if (isObj == 0)
				{
					if (sz > 8)
						sz = 8
				}
			}
			CopyZType(LocalDefSlot(i), g_type_scratch)
			g_local_sz[i] = sz
			g_local_addr[i] = 0
			if (rbp != 0)
				g_local_addr[i] = rbp + offBits
			UInt_64 ov = OverrideTypeFor(name)
			if (isArr != 0)
			{
				if (ov != WATCH_TY_DEFAULT)
				{
					UInt_64 elem = ArrayElemBytes(ov)
					if (sz == 0)
						ov = WATCH_TY_DEFAULT
					elif (elem == 0)
						ov = WATCH_TY_DEFAULT
					elif (sz % elem != 0)
						ov = WATCH_TY_DEFAULT
				}
			}
			if (ov == WATCH_TY_DEFAULT)
				CopyZType(LocalTypeSlot(i), g_type_scratch)
			elif (isArr != 0)
				CopyZType(LocalTypeSlot(i), WatchArrayTypeAt(ov))
			else
				CopyZType(LocalTypeSlot(i), WatchTypeAt(ov))
			if (rbp != 0)
			{
				UInt_64 addr = rbp + offBits
				if (isArr != 0)
				{
					UInt_64 viewTy = ArrayViewTy(ov, g_type_scratch)
					FmtWatchArray(LocalValSlot(i), addr, sz, viewTy)
				}
				elif (isObj != 0)
				{
					if (TypeNameHasStar(g_type_scratch) != 0)
					{
						UInt_64 ptr = PeekBytes(addr, 8)
						FmtHexLocal(LocalValSlot(i), ptr, 8)
					}
					else
					{
						Char_8 objv[] = "{...}"
						CopyNameCap(LocalValSlot(i), objv, LOCAL_VAL_CAP)
					}
				}
				else
				{
					UInt_64 word = PeekBytes(addr, sz)
					UInt_64 useTy = ov
					word = CastScalarWord(word, ov, sz)
					FmtWatchValue(LocalValSlot(i), word, useTy, sz)
				}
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

		Char_8 *ViewNameSlot(UInt_64 i)
		{
			Char_8 *base = g_view_name
			Return base + i * LOCAL_NAME_CAP
		}

		Char_8 *ViewTypeSlot(UInt_64 i)
		{
			Char_8 *base = g_view_type
			Return base + i * LOCAL_TYPE_CAP
		}

		Char_8 *ViewValSlot(UInt_64 i)
		{
			Char_8 *base = g_view_val
			Return base + i * LOCAL_VAL_CAP
		}

		Char_8 *ViewKeySlot(UInt_64 i)
		{
			Char_8 *base = g_view_key
			Return base + i * WATCH_KEY_CAP
		}

		Char_8 *ExpKeySlot(UInt_64 i)
		{
			Char_8 *base = g_exp_key
			Return base + i * WATCH_KEY_CAP
		}

		UInt_64 KeyExpanded(Char_8 *key)
		{
			if (key == 0)
				Return 0
			UInt_64 i = 0
			While (i < g_exp_n)
			{
				if (NameEqCap(ExpKeySlot(i), key) != 0)
					Return 1
				++i
			}
			Return 0
		}

		Void KeySetExpanded(Char_8 *key, UInt_64 on)
		{
			if (key == 0)
				Return
			if (key[0] == 0)
				Return
			UInt_64 hit = WATCH_VIEW_MAX
			UInt_64 i = 0
			While (i < g_exp_n)
			{
				if (NameEqCap(ExpKeySlot(i), key) != 0)
				{
					hit = i
					Break
				}
				++i
			}
			if (on == 0)
			{
				if (hit < g_exp_n)
				{
					UInt_64 k = hit
					While (k + 1 < g_exp_n)
					{
						CopyNameCap(ExpKeySlot(k), ExpKeySlot(k + 1), WATCH_KEY_CAP)
						++k
					}
					g_exp_n = g_exp_n - 1
				}
				Return
			}
			if (hit < g_exp_n)
				Return
			if (g_exp_n >= WATCH_VIEW_MAX)
				Return
			CopyNameCap(ExpKeySlot(g_exp_n), key, WATCH_KEY_CAP)
			g_exp_n = g_exp_n + 1
			Return
		}

		Void JoinKey(Char_8 *dst, Char_8 *parent, Char_8 *name)
		{
			UInt_64 p = 0
			if (parent != 0)
			{
				While (parent[p] != 0)
				{
					if (p + 1 >= WATCH_KEY_CAP)
						Break
					dst[p] = parent[p]
					++p
				}
			}
			if (p + 1 < WATCH_KEY_CAP)
			{
				if (p != 0)
				{
					dst[p] = 46
					++p
				}
			}
			UInt_64 n = 0
			if (name != 0)
			{
				While (name[n] != 0)
				{
					if (p + 1 >= WATCH_KEY_CAP)
						Break
					dst[p] = name[n]
					++p
					++n
				}
			}
			dst[p] = 0
			Return
		}

		UInt_64 ObjectAddrFor(UInt_64 localIdx, Char_8 *typeName)
		{
			if (localIdx >= g_local_n)
				Return 0
			UInt_64 addr = g_local_addr[localIdx]
			if (addr == 0)
				Return 0
			if (TypeNameHasStar(typeName) != 0)
				Return PeekBytes(addr, 8)
			Return addr
		}

		Void AppendViewRow(UInt_64 localIdx, UInt_64 depth, Char_8 *name, Char_8 *typeName, Char_8 *val, Char_8 *key, UInt_64 canExp)
		{
			if (g_view_n >= WATCH_VIEW_MAX)
				Return
			UInt_64 i = g_view_n
			CopyNameCap(ViewNameSlot(i), name, LOCAL_NAME_CAP)
			CopyZType(ViewTypeSlot(i), typeName)
			CopyNameCap(ViewValSlot(i), val, LOCAL_VAL_CAP)
			CopyNameCap(ViewKeySlot(i), key, WATCH_KEY_CAP)
			g_view_loc[i] = localIdx
			g_view_depth[i] = depth
			g_view_expn[i] = canExp
			g_view_open[i] = 0
			if (canExp != 0)
				g_view_open[i] = KeyExpanded(key)
			g_view_n = g_view_n + 1
			Return
		}

		Void AppendMemberRows(UInt_64 localIdx, UInt_64 objAddr, Char_8 *typeName, UInt_64 depth, Char_8 *parentKey)
		{
			if (depth >= 6)
				Return
			if (objAddr == 0)
				Return
			UInt_64 n = ehs::Dwarf::TypeMemberCount(typeName)
			UInt_64 mi = 0
			While (mi < n)
			{
				Char_8 mname[64]
				Char_8 mtype[32]
				mname[0] = 0
				mtype[0] = 0
				if (ehs::Dwarf::TypeMemberAt(typeName, mi, mname, 64, mtype, 32) == 0)
				{
					UInt_64 off = ehs::Dwarf::TypeMemberOff(typeName, mi)
					UInt_64 msz = ehs::Dwarf::TypeMemberSize(typeName, mi)
					Char_8 key[64]
					JoinKey(key, parentKey, mname)
					Char_8 val[128]
					val[0] = 45
					val[1] = 0
					Char_8 showTy[32]
					CopyZType(showTy, mtype)
					UInt_64 canExp = 0
					UInt_64 childAddr = 0
					UInt_64 ov = OverrideTypeFor(key)
					if (ov != WATCH_TY_DEFAULT)
					{
						if (TypeNameIsArray(mtype) != 0)
							CopyZType(showTy, WatchArrayTypeAt(ov))
						else
							CopyZType(showTy, WatchTypeAt(ov))
						if (TypeNameIsArray(mtype) != 0)
						{
							UInt_64 viewTy = ArrayViewTy(ov, mtype)
							FmtWatchArray(val, objAddr + off, msz, viewTy)
						}
						else
						{
							UInt_64 rsz = msz
							if (rsz == 0)
								rsz = 8
							if (rsz > 8)
								rsz = 8
							UInt_64 psz = BytesForTypeId(ov, rsz)
							if (psz > rsz)
								psz = rsz
							if (psz == 0)
								psz = rsz
							CopyZType(g_type_scratch, mtype)
							UInt_64 word = PeekBytes(objAddr + off, psz)
							word = CastScalarWord(word, ov, rsz)
							FmtWatchValue(val, word, ov, rsz)
						}
					}
					elif (ehs::Dwarf::TypeIsStruct(mtype) != 0)
					{
						if (ehs::Dwarf::TypeMemberCount(mtype) != 0)
							canExp = 1
						if (TypeNameHasStar(mtype) != 0)
							childAddr = PeekBytes(objAddr + off, 8)
						else
							childAddr = objAddr + off
						if (TypeNameHasStar(mtype) != 0)
							FmtHexLocal(val, childAddr, 8)
						else
						{
							Char_8 objv[] = "{...}"
							CopyNameCap(val, objv, 128)
						}
					}
					else
					{
						UInt_64 rsz = msz
						if (rsz > 8)
							rsz = 8
						CopyZType(g_type_scratch, mtype)
						UInt_64 word = PeekBytes(objAddr + off, rsz)
						FmtWatchValue(val, word, WATCH_TY_DEFAULT, rsz)
					}
					AppendViewRow(localIdx, depth, mname, showTy, val, key, canExp)
					if (canExp != 0)
					{
						if (KeyExpanded(key) != 0)
							AppendMemberRows(localIdx, childAddr, mtype, depth + 1, key)
					}
				}
				++mi
			}
			Return
		}

		Void RebuildWatchTree()
		{
			g_view_n = 0
			UInt_64 i = 0
			While (i < g_local_n)
			{
				Char_8 *nm = WatchDisplayName(i)
				Char_8 *ty = LocalDefSlot(i)
				Char_8 *val = LocalValSlot(i)
				Char_8 key[64]
				CopyNameCap(key, LocalNameSlot(i), WATCH_KEY_CAP)
				UInt_64 canExp = 0
				if (ehs::Dwarf::TypeIsStruct(ty) != 0)
				{
					if (ehs::Dwarf::TypeMemberCount(ty) != 0)
						canExp = 1
				}
				AppendViewRow(i, 0, nm, LocalTypeSlot(i), val, key, canExp)
				if (canExp != 0)
				{
					if (KeyExpanded(key) != 0)
					{
						UInt_64 obj = ObjectAddrFor(i, ty)
						AppendMemberRows(i, obj, ty, 1, key)
					}
				}
				++i
			}
			Return
		}

		Void RefreshLocals()
		{
			g_local_n = 0
			g_view_n = 0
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
				CopyZType(g_type_scratch, ManTypeSlot(mi))
				UInt_64 pkMan = ParseWatchExpr(ManNameSlot(mi))
				if (pkMan == 1)
					AppendHeapArrayWatch(ManNameSlot(mi), moff[mi], g_man_param[mi], WATCH_MANUAL, rbp)
				elif (pkMan == 3)
					AppendDerefWatch(ManNameSlot(mi), moff[mi], msz[mi], g_man_param[mi], WATCH_MANUAL, rbp)
				else
					AppendWatchOrHeap(ManNameSlot(mi), moff[mi], msz[mi], g_man_param[mi], WATCH_MANUAL, rbp)
				++mi
			}
			/* 2) Auto locals for the selected frame. */
			if (g_frame_sel >= g_frame_n)
			{
				RebuildWatchTree()
				Return
			}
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
			{
				RebuildWatchTree()
				Return
			}
			if (rbp == 0)
			{
				RebuildWatchTree()
				Return
			}
			UInt_64 ip = FileIp(rip)
			UInt_64 n = ehs::Dwarf::LocalCount(ip)
			if (n > LOCAL_MAX)
				n = LOCAL_MAX
			UInt_64 i = 0
			While (i < n)
			{
				g_fn_scratch[0] = 0
				UInt_64 locOk, offBits, sz, param = ehs::Dwarf::LocalAt(ip, i, g_fn_scratch, 128)
				if (locOk != 0)
				{
					++i
					Continue
				}
				if (DisplayHasName(g_fn_scratch) == 0)
				{
					Char_8 keepName[128]
					CopyNameCap(keepName, g_fn_scratch, 128)
					UInt_64 hideHeap = DisplayHasHeapView(keepName)
					CopyNameCap(g_fn_scratch, keepName, 128)
					if (hideHeap == 0)
					{
						g_type_scratch[0] = 0
						if (ehs::Dwarf::LocalType(ip, i, g_type_scratch, LOCAL_TYPE_CAP) != 0)
							CopyZType(g_type_scratch, g_ty_uint64)
						AppendWatchOrHeap(g_fn_scratch, offBits, sz, param, WATCH_AUTO, rbp)
					}
				}
				++i
			}
			RebuildWatchTree()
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
			UInt_64 n = ehs::Dwarf::LocalCount(ip)
			UInt_64 found = 0
			UInt_64 offBits = 0
			UInt_64 sz = 8
			UInt_64 param = 0
			g_type_scratch[0] = 0
			UInt_64 j = 0
			While (j < n)
			{
				g_file_scratch[0] = 0
				UInt_64 locOk, locOff, locSz, locParam = ehs::Dwarf::LocalAt(ip, j, g_file_scratch, 256)
				if (locOk == 0)
				{
					if (NameEqCap(g_file_scratch, nm) != 0)
					{
						offBits = locOff
						sz = locSz
						param = locParam
						if (ehs::Dwarf::LocalType(ip, j, g_type_scratch, LOCAL_TYPE_CAP) != 0)
							CopyZType(g_type_scratch, g_ty_uint64)
						found = 1
						Break
					}
				}
				++j
			}
			if (found == 0)
				Return 1
			UInt_64 slot = g_man_n
			CopyNameCap(ManNameSlot(slot), nm, LOCAL_NAME_CAP)
			CopyZType(ManTypeSlot(slot), g_type_scratch)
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
				CopyZType(ManTypeSlot(k), ManTypeSlot(k + 1))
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

		UInt_64 WatchIsSpace(UInt_64 ch)
		{
			ch = ch & 255
			if (ch == 32)
				Return 1
			if (ch == 9)
				Return 1
			Return 0
		}

		UInt_64 WatchIsIdentStart(UInt_64 ch)
		{
			ch = ch & 255
			if (ch == 95)
				Return 1
			if (ch >= 65)
			{
				if (ch <= 90)
					Return 1
			}
			if (ch >= 97)
			{
				if (ch <= 122)
					Return 1
			}
			Return 0
		}

		UInt_64 WatchIsIdentChar(UInt_64 ch)
		{
			if (WatchIsIdentStart(ch) != 0)
				Return 1
			ch = ch & 255
			if (ch >= 48)
			{
				if (ch <= 57)
					Return 1
			}
			Return 0
		}

		UInt_64 WatchIsDigit(UInt_64 ch)
		{
			ch = ch & 255
			if (ch >= 48)
			{
				if (ch <= 57)
					Return 1
			}
			Return 0
		}

		UInt_64 LiveFrameRbp(UInt_64 fr)
		{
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
			Return rbp
		}

		/* 0 = identifier, 1 = heap array expr, 2 = syntax error, 3 = *pointer. Canonical text in g_watch_expr. */
		UInt_64 ParseWatchExpr(Char_8 *src)
		{
			g_heap_base[0] = 0
			g_heap_svar[0] = 0
			g_watch_expr[0] = 0
			g_heap_count = 0
			g_heap_use_var = 0
			g_heap_deref = 0
			if (src == 0)
				Return 2
			UInt_64 i = 0
			While (i < LOCAL_NAME_CAP)
			{
				if (WatchIsSpace(src[i]) == 0)
					Break
				++i
			}
			UInt_64 leadDeref = 0
			if (i < LOCAL_NAME_CAP)
			{
				if ((src[i] & 255) == 42)
				{
					leadDeref = 1
					++i
					While (i < LOCAL_NAME_CAP)
					{
						if (WatchIsSpace(src[i]) == 0)
							Break
						++i
					}
				}
			}
			UInt_64 b = 0
			if (WatchIsIdentStart(src[i]) == 0)
				Return 2
			While (i < LOCAL_NAME_CAP)
			{
				if (WatchIsIdentChar(src[i]) == 0)
					Break
				if (b + 1 >= LOCAL_NAME_CAP)
					Return 2
				g_heap_base[b] = src[i]
				++b
				++i
			}
			g_heap_base[b] = 0
			While (i < LOCAL_NAME_CAP)
			{
				if (WatchIsSpace(src[i]) == 0)
					Break
				++i
			}
			UInt_64 ch = 0
			if (i < LOCAL_NAME_CAP)
				ch = src[i] & 255
			if (ch == 0)
			{
				if (leadDeref != 0)
				{
					g_watch_expr[0] = 42
					UInt_64 d = 0
					While (g_heap_base[d] != 0)
					{
						if (d + 2 >= LOCAL_NAME_CAP)
							Return 2
						g_watch_expr[d + 1] = g_heap_base[d]
						++d
					}
					g_watch_expr[d + 1] = 0
					Return 3
				}
				CopyNameCap(g_watch_expr, g_heap_base, LOCAL_NAME_CAP)
				Return 0
			}
			if (leadDeref != 0)
				Return 2
			if (ch != 91)
				Return 2
			++i
			While (i < LOCAL_NAME_CAP)
			{
				if (WatchIsSpace(src[i]) == 0)
					Break
				++i
			}
			ch = 0
			if (i < LOCAL_NAME_CAP)
				ch = src[i] & 255
			if (ch == 42)
			{
				g_heap_deref = 1
				++i
				While (i < LOCAL_NAME_CAP)
				{
					if (WatchIsSpace(src[i]) == 0)
						Break
					++i
				}
				ch = 0
				if (i < LOCAL_NAME_CAP)
					ch = src[i] & 255
			}
			if (WatchIsDigit(ch) != 0)
			{
				if (g_heap_deref != 0)
					Return 2
				UInt_64 n = 0
				While (i < LOCAL_NAME_CAP)
				{
					if (WatchIsDigit(src[i]) == 0)
						Break
					UInt_64 d = (src[i] & 255) - 48
					if (n > 1844674407370955161)
						Return 2
					n = n * 10
					if (n > 18446744073709551615 - d)
						Return 2
					n = n + d
					++i
				}
				g_heap_count = n
				g_heap_use_var = 0
			}
			else
			{
				if (WatchIsIdentStart(ch) == 0)
					Return 2
				UInt_64 s = 0
				While (i < LOCAL_NAME_CAP)
				{
					if (WatchIsIdentChar(src[i]) == 0)
						Break
					if (s + 1 >= LOCAL_NAME_CAP)
						Return 2
					g_heap_svar[s] = src[i]
					++s
					++i
				}
				g_heap_svar[s] = 0
				g_heap_use_var = 1
			}
			While (i < LOCAL_NAME_CAP)
			{
				if (WatchIsSpace(src[i]) == 0)
					Break
				++i
			}
			ch = 0
			if (i < LOCAL_NAME_CAP)
				ch = src[i] & 255
			if (ch == 93)
				++i
			elif (ch != 0)
				Return 2
			While (i < LOCAL_NAME_CAP)
			{
				if (src[i] == 0)
					Break
				if (WatchIsSpace(src[i]) == 0)
					Return 2
				++i
			}
			UInt_64 p = 0
			While (g_heap_base[p] != 0)
			{
				if (p + 1 >= LOCAL_NAME_CAP)
					Return 2
				g_watch_expr[p] = g_heap_base[p]
				++p
			}
			if (p + 2 >= LOCAL_NAME_CAP)
				Return 2
			g_watch_expr[p] = 91
			++p
			if (g_heap_use_var != 0)
			{
				if (g_heap_deref != 0)
				{
					if (p + 1 >= LOCAL_NAME_CAP)
						Return 2
					g_watch_expr[p] = 42
					++p
				}
				UInt_64 q = 0
				While (g_heap_svar[q] != 0)
				{
					if (p + 1 >= LOCAL_NAME_CAP)
						Return 2
					g_watch_expr[p] = g_heap_svar[q]
					++p
					++q
				}
			}
			else
			{
				FmtUDec(g_parse_num, g_heap_count)
				UInt_64 q = 0
				While (g_parse_num[q] != 0)
				{
					if (p + 1 >= LOCAL_NAME_CAP)
						Return 2
					g_watch_expr[p] = g_parse_num[q]
					++p
					++q
				}
			}
			if (p + 1 >= LOCAL_NAME_CAP)
				Return 2
			g_watch_expr[p] = 93
			g_watch_expr[p + 1] = 0
			Return 1
		}

		/* Selected frame first, then the rest of the stack. Fills g_find_*. */
		UInt_64 FindDwarfLocal(Char_8 *name)
		{
			g_find_fr = 0
			g_find_off = 0
			g_find_sz = 8
			g_find_param = 0
			g_find_type[0] = 0
			if (name == 0)
				Return 0
			if (name[0] == 0)
				Return 0
			UInt_64 found = 0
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
						UInt_64 n = ehs::Dwarf::LocalCount(ip)
						UInt_64 j = 0
						While (j < n)
						{
							g_file_scratch[0] = 0
							UInt_64 locOk, locOff, locSz, locParam = ehs::Dwarf::LocalAt(ip, j, g_file_scratch, 256)
							if (locOk == 0)
							{
								if (NameEqCap(g_file_scratch, name) != 0)
								{
									g_find_off = locOff
									g_find_sz = locSz
									g_find_param = locParam
									g_find_fr = fr
									if (ehs::Dwarf::LocalType(ip, j, g_find_type, LOCAL_TYPE_CAP) != 0)
										CopyZType(g_find_type, g_ty_uint64)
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
			Return found
		}

		UInt_64 ResolveHeapCount()
		{
			g_heap_count_ok = 0
			if (g_heap_use_var == 0)
			{
				g_heap_count_ok = 1
				Return g_heap_count
			}
			if (FindDwarfLocal(g_heap_svar) == 0)
				Return 0
			UInt_64 rbp = LiveFrameRbp(g_find_fr)
			if (rbp == 0)
				Return 0
			if (g_heap_deref != 0)
			{
				if (TypeNameHasStar(g_find_type) == 0)
					Return 0
				UInt_64 ptr = PeekBytes(rbp + g_find_off, 8)
				if (ptr == 0)
					Return 0
				Char_8 prefix[32]
				UInt_64 pi = 0
				While (pi + 1 < 32)
				{
					UInt_64 pch = g_find_type[pi] & 255
					if (pch == 0)
						Break
					if (pch == 42)
						Break
					prefix[pi] = pch
					++pi
				}
				prefix[pi] = 0
				UInt_64 pty = TypeIdFromName(prefix)
				UInt_64 psz = BytesForTypeId(pty, 1)
				if (psz == 0)
					psz = 1
				if (psz > 8)
					psz = 8
				UInt_64 dv = PeekBytes(ptr, psz)
				g_heap_count_ok = 1
				Return dv
			}
			if (TypeNameIsArray(g_find_type) != 0)
				Return 0
			UInt_64 sz = g_find_sz
			if (sz == 0)
				sz = 8
			if (sz > 8)
				sz = 8
			UInt_64 v = PeekBytes(rbp + g_find_off, sz)
			g_heap_count_ok = 1
			Return v
		}

		Void AppendHeapArrayWatch(Char_8 *name, UInt_64 offBits, UInt_64 param, UInt_64 kind, UInt_64 rbp)
		{
			if (g_local_n >= LOCAL_MAX)
				Return
			if (name == 0)
				Return
			if (name[0] == 0)
				Return
			UInt_64 i = g_local_n
			CopyNameCap(LocalNameSlot(i), name, LOCAL_NAME_CAP)
			if (g_type_scratch[0] == 0)
				CopyHeapArrType(g_type_scratch, g_ty_u8)
			CopyZType(LocalDefSlot(i), g_type_scratch)
			UInt_64 count = ResolveHeapCount()
			UInt_64 countOk = g_heap_count_ok
			if (count > HEAP_ARR_CAP)
				count = HEAP_ARR_CAP
			UInt_64 elem = ArrayElemBytes(ArrayElemTyFromName(g_type_scratch))
			if (elem == 0)
				elem = 1
			UInt_64 sz = count * elem
			g_local_sz[i] = sz
			UInt_64 ov = OverrideTypeFor(name)
			if (ov != WATCH_TY_DEFAULT)
			{
				UInt_64 ve = ArrayElemBytes(ov)
				if (sz == 0)
					ov = WATCH_TY_DEFAULT
				elif (ve == 0)
					ov = WATCH_TY_DEFAULT
				elif (sz % ve != 0)
					ov = WATCH_TY_DEFAULT
			}
			if (ov == WATCH_TY_DEFAULT)
				CopyZType(LocalTypeSlot(i), g_type_scratch)
			else
				CopyZType(LocalTypeSlot(i), WatchArrayTypeAt(ov))
			Char_8 *v = LocalValSlot(i)
			if (rbp == 0)
			{
				v[0] = 45
				v[1] = 0
			}
			elif (countOk == 0)
			{
				v[0] = 45
				v[1] = 0
			}
			else
			{
				UInt_64 ptr = PeekBytes(rbp + offBits, 8)
				if (ptr == 0)
					CopyNameCap(v, g_heap_null, LOCAL_VAL_CAP)
				else
				{
					UInt_64 viewTy = ArrayViewTy(ov, g_type_scratch)
					FmtWatchArray(v, ptr, sz, viewTy)
				}
			}
			g_local_param[i] = param
			g_local_kind[i] = kind
			g_local_n = g_local_n + 1
			Return
		}

		/* *t — peek the pointer, then format the pointee with the stored type. */
		Void AppendDerefWatch(Char_8 *name, UInt_64 offBits, UInt_64 sz, UInt_64 param, UInt_64 kind, UInt_64 rbp)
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
				sz = 1
			if (sz > 8)
				sz = 8
			if (g_type_scratch[0] == 0)
				CopyZType(g_type_scratch, g_ty_u8)
			CopyZType(LocalDefSlot(i), g_type_scratch)
			g_local_sz[i] = sz
			UInt_64 ov = OverrideTypeFor(name)
			if (ov == WATCH_TY_DEFAULT)
				CopyZType(LocalTypeSlot(i), g_type_scratch)
			else
				CopyZType(LocalTypeSlot(i), WatchTypeAt(ov))
			Char_8 *v = LocalValSlot(i)
			if (rbp == 0)
			{
				v[0] = 45
				v[1] = 0
			}
			else
			{
				UInt_64 ptr = PeekBytes(rbp + offBits, 8)
				if (ptr == 0)
					CopyNameCap(v, g_heap_null, LOCAL_VAL_CAP)
				else
				{
					UInt_64 word = PeekBytes(ptr, sz)
					UInt_64 useTy = ov
					word = CastScalarWord(word, ov, sz)
					FmtWatchValue(v, word, useTy, sz)
				}
			}
			g_local_param[i] = param
			g_local_kind[i] = kind
			g_local_n = g_local_n + 1
			Return
		}

		/* Resolve identifier in selected frame, then any frame; pin as manual.
		   Heap arrays: buf[16] or buf[n] (n is an accessible integer local/param).
		   Pointer dereference: *t. */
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
			UInt_64 kind = ParseWatchExpr(name)
			if (kind == 2)
			{
				Char_8 ebad[] = "bad watch expression"
				SetMsg(ebad)
				Return 1
			}
			UInt_64 mi = 0
			While (mi < g_man_n)
			{
				if (NameEqCap(ManNameSlot(mi), g_watch_expr) != 0)
				{
					Char_8 e3[] = "already watching"
					SetMsg(e3)
					Return 0
				}
				++mi
			}
			if (FindDwarfLocal(g_heap_base) == 0)
			{
				Char_8 e4[] = "unknown identifier"
				SetMsg(e4)
				Return 1
			}
			UInt_64 foundFr = g_find_fr
			UInt_64 offBits = g_find_off
			UInt_64 sz = g_find_sz
			UInt_64 param = g_find_param
			CopyZType(g_type_scratch, g_find_type)
			if (kind == 3)
			{
				if (TypeNameHasStar(g_find_type) == 0)
				{
					Char_8 enpd[] = "not a pointer"
					SetMsg(enpd)
					Return 1
				}
				CopyPointeeType(g_type_scratch, g_find_type)
				sz = PointeeBytesFromType(g_type_scratch)
			}
			elif (kind == 1)
			{
				if (TypeNameIsArray(g_find_type) != 0)
				{
					Char_8 enp[] = "not a pointer"
					SetMsg(enp)
					Return 1
				}
				Char_8 ptrTy[32]
				CopyZType(ptrTy, g_find_type)
				if (g_heap_use_var != 0)
				{
					if (FindDwarfLocal(g_heap_svar) == 0)
					{
						Char_8 ens[] = "unknown size variable"
						SetMsg(ens)
						Return 1
					}
					if (g_heap_deref != 0)
					{
						if (TypeNameHasStar(g_find_type) == 0)
						{
							Char_8 eptr[] = "size must be a pointer"
							SetMsg(eptr)
							Return 1
						}
					}
					elif (TypeNameIsArray(g_find_type) != 0)
					{
						Char_8 eint[] = "size must be an integer"
						SetMsg(eint)
						Return 1
					}
				}
				CopyHeapArrType(g_type_scratch, ptrTy)
				sz = 8
			}
			UInt_64 slot = g_man_n
			UInt_64 replaced = 0
			if (kind == 1)
			{
				Char_8 baseKeep[64]
				Char_8 exprKeep[64]
				CopyNameCap(baseKeep, g_heap_base, LOCAL_NAME_CAP)
				CopyNameCap(exprKeep, g_watch_expr, LOCAL_NAME_CAP)
				UInt_64 mj = 0
				While (mj < g_man_n)
				{
					UInt_64 same = 0
					if (NameEqCap(ManNameSlot(mj), baseKeep) != 0)
						same = 1
					else
					{
						UInt_64 pk = ParseWatchExpr(ManNameSlot(mj))
						if (pk == 1)
						{
							if (NameEqCap(g_heap_base, baseKeep) != 0)
								same = 1
						}
					}
					if (same != 0)
					{
						slot = mj
						replaced = 1
						Break
					}
					++mj
				}
				CopyNameCap(g_heap_base, baseKeep, LOCAL_NAME_CAP)
				CopyNameCap(g_watch_expr, exprKeep, LOCAL_NAME_CAP)
			}
			CopyNameCap(ManNameSlot(slot), g_watch_expr, LOCAL_NAME_CAP)
			CopyZType(ManTypeSlot(slot), g_type_scratch)
			UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
			UInt_64 *moff = (UInt_64 *)g_man_off_heap
			UInt_64 *msz = (UInt_64 *)g_man_size_heap
			mfr[slot] = foundFr
			moff[slot] = offBits
			msz[slot] = sz
			g_man_param[slot] = param
			if (replaced == 0)
				g_man_n = g_man_n + 1
			RefreshLocals()
			Char_8 ok[] = "watch added"
			if (replaced != 0)
			{
				Char_8 oksz[] = "size added"
				SetMsg(oksz)
				Return 0
			}
			SetMsg(ok)
			Return 0
		}

		/* Apply a typed size, size-variable, or *pointer on the existing pointer row. */
		UInt_64 WatchApplySize(UInt_64 i, Char_8 *sizeText)
		{
			if (i >= g_local_n)
				Return 1
			if (LocalCanHeapSize(i) == 0)
				Return 1
			Char_8 base[64]
			CopyNameCap(base, WatchDisplayName(i), LOCAL_NAME_CAP)
			Char_8 spec[32]
			spec[0] = 0
			UInt_64 p = 0
			if (sizeText != 0)
			{
				While (sizeText[p] != 0)
				{
					UInt_64 ch = sizeText[p] & 255
					if (ch == 91)
						Break
					if (ch == 93)
						Break
					if (p + 1 >= 32)
						Break
					spec[p] = ch
					++p
				}
			}
			spec[p] = 0
			/* Keep a name[size] manual on the same row by rewriting that manual. */
			if (WatchNameHasSize(LocalNameSlot(i)) != 0)
			{
				if (LocalIsManual(i) != 0)
				{
					UInt_64 mi = 0
					UInt_64 hit = WATCH_MAX
					While (mi < g_man_n)
					{
						if (NameEqCap(ManNameSlot(mi), LocalNameSlot(i)) != 0)
						{
							hit = mi
							Break
						}
						++mi
					}
					if (hit < g_man_n)
					{
						if (spec[0] == 0)
						{
							if (FindDwarfLocal(base) != 0)
							{
								CopyNameCap(ManNameSlot(hit), base, LOCAL_NAME_CAP)
								CopyZType(ManTypeSlot(hit), g_find_type)
								UInt_64 *mfr = (UInt_64 *)g_man_frame_heap
								UInt_64 *moff = (UInt_64 *)g_man_off_heap
								UInt_64 *msz = (UInt_64 *)g_man_size_heap
								mfr[hit] = g_find_fr
								moff[hit] = g_find_off
								msz[hit] = g_find_sz
								g_man_param[hit] = g_find_param
							}
						}
						else
						{
							Char_8 expr[64]
							UInt_64 e = 0
							While (base[e] != 0)
							{
								if (e + 2 >= LOCAL_NAME_CAP)
									Return 1
								expr[e] = base[e]
								++e
							}
							expr[e] = 91
							++e
							UInt_64 q = 0
							While (spec[q] != 0)
							{
								if (e + 2 >= LOCAL_NAME_CAP)
									Return 1
								expr[e] = spec[q]
								++e
								++q
							}
							expr[e] = 93
							expr[e + 1] = 0
							CopyNameCap(ManNameSlot(hit), expr, LOCAL_NAME_CAP)
						}
					}
				}
			}
			SetHeapSizeSpec(base, spec)
			RefreshLocals()
			Char_8 ok[] = "size updated"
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
			if (ehs::Dwarf::FuncAt(ip, g_fn_scratch, 128) == 0)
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
				UInt_64 nextRbp = PeekData(rbp)
				UInt_64 nextRip = PeekData(rbp + 8)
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

		UInt_64 WatchViewCount()
		{
			EnsureFrames()
			if (g_view_n == 0)
			{
				if (g_local_n != 0)
					RebuildWatchTree()
			}
			Return g_view_n
		}

		UInt_64 WatchViewLocal(UInt_64 row)
		{
			if (row >= g_view_n)
				Return 0
			Return g_view_loc[row]
		}

		UInt_64 WatchViewDepth(UInt_64 row)
		{
			if (row >= g_view_n)
				Return 0
			Return g_view_depth[row]
		}

		UInt_64 WatchViewCanExpand(UInt_64 row)
		{
			if (row >= g_view_n)
				Return 0
			Return g_view_expn[row]
		}

		UInt_64 WatchViewExpanded(UInt_64 row)
		{
			if (row >= g_view_n)
				Return 0
			Return g_view_open[row]
		}

		Char_8 *WatchViewName(UInt_64 row)
		{
			if (row >= g_view_n)
			{
				ViewNameSlot(0)[0] = 0
				Return ViewNameSlot(0)
			}
			Return ViewNameSlot(row)
		}

		Char_8 *WatchViewType(UInt_64 row)
		{
			if (row >= g_view_n)
			{
				ViewTypeSlot(0)[0] = 0
				Return ViewTypeSlot(0)
			}
			Return ViewTypeSlot(row)
		}

		Char_8 *WatchViewValue(UInt_64 row)
		{
			if (row >= g_view_n)
			{
				ViewValSlot(0)[0] = 0
				Return ViewValSlot(0)
			}
			Return ViewValSlot(row)
		}

		Void WatchViewToggle(UInt_64 row)
		{
			if (row >= g_view_n)
				Return
			if (g_view_expn[row] == 0)
				Return
			UInt_64 on = 1
			if (g_view_open[row] != 0)
				on = 0
			KeySetExpanded(ViewKeySlot(row), on)
			RebuildWatchTree()
			Return
		}

		/* Dropdown APIs keyed by flattened watch-view row (locals and members). */
		UInt_64 WatchViewDdCount(UInt_64 viewRow)
		{
			if (viewRow >= g_view_n)
				Return 0
			if (g_view_depth[viewRow] == 0)
				Return WatchDdCount(g_view_loc[viewRow])
			Return WATCH_TY_N
		}

		UInt_64 WatchViewDdTyAt(UInt_64 viewRow, UInt_64 row)
		{
			if (viewRow >= g_view_n)
				Return WATCH_TY_DEFAULT
			if (g_view_depth[viewRow] == 0)
				Return WatchDdTyAt(g_view_loc[viewRow], row)
			if (row >= WATCH_TY_N)
				Return WATCH_TY_DEFAULT
			Return row
		}

		Char_8 *WatchViewDdLabel(UInt_64 ty, UInt_64 viewRow)
		{
			if (viewRow < g_view_n)
			{
				if (g_view_depth[viewRow] == 0)
					Return WatchDdLabel(ty, g_view_loc[viewRow])
				if (TypeNameIsArray(ViewTypeSlot(viewRow)) != 0)
					Return WatchArrayTypeAt(ty)
			}
			Return WatchTypeAt(ty)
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

		Char_8 *LocalType(UInt_64 i)
		{
			if (i >= g_local_n)
			{
				LocalTypeSlot(0)[0] = 0
				Return LocalTypeSlot(0)
			}
			Return LocalTypeSlot(i)
		}

		Char_8 *LocalDefType(UInt_64 i)
		{
			if (i >= g_local_n)
			{
				LocalDefSlot(0)[0] = 0
				Return LocalDefSlot(0)
			}
			Return LocalDefSlot(i)
		}

		/* Set display type for watch i. ty 0 restores the DWARF default. */
		UInt_64 WatchSetType(UInt_64 i, UInt_64 ty)
		{
			if (i >= g_local_n)
				Return 1
			if (ty >= WATCH_TY_N)
				Return 1
			if (WatchTypeFits(i, ty) == 0)
				Return 1
			Char_8 *nm = LocalNameSlot(i)
			UInt_64 hit = WATCH_MAX
			UInt_64 k = 0
			While (k < g_ov_n)
			{
				if (NameEqCap(OvNameSlot(k), nm) != 0)
				{
					hit = k
					Break
				}
				++k
			}
			if (ty == WATCH_TY_DEFAULT)
			{
				if (hit < g_ov_n)
				{
					UInt_64 m = hit
					While (m + 1 < g_ov_n)
					{
						CopyNameCap(OvNameSlot(m), OvNameSlot(m + 1), LOCAL_NAME_CAP)
						g_ov_ty[m] = g_ov_ty[m + 1]
						++m
					}
					g_ov_n = g_ov_n - 1
				}
			}
			else
			{
				if (hit < g_ov_n)
					g_ov_ty[hit] = ty
				else
				{
					if (g_ov_n >= WATCH_MAX)
						Return 1
					CopyNameCap(OvNameSlot(g_ov_n), nm, LOCAL_NAME_CAP)
					g_ov_ty[g_ov_n] = ty
					g_ov_n = g_ov_n + 1
				}
			}
			RefreshLocals()
			Return 0
		}

		/* Set display type for a flattened watch row (local or expanded member). */
		UInt_64 WatchViewSetType(UInt_64 viewRow, UInt_64 ty)
		{
			if (viewRow >= g_view_n)
				Return 1
			if (g_view_depth[viewRow] == 0)
				Return WatchSetType(g_view_loc[viewRow], ty)
			if (ty >= WATCH_TY_N)
				Return 1
			Char_8 *nm = ViewKeySlot(viewRow)
			UInt_64 hit = WATCH_MAX
			UInt_64 k = 0
			While (k < g_ov_n)
			{
				if (NameEqCap(OvNameSlot(k), nm) != 0)
				{
					hit = k
					Break
				}
				++k
			}
			if (ty == WATCH_TY_DEFAULT)
			{
				if (hit < g_ov_n)
				{
					UInt_64 m = hit
					While (m + 1 < g_ov_n)
					{
						CopyNameCap(OvNameSlot(m), OvNameSlot(m + 1), LOCAL_NAME_CAP)
						g_ov_ty[m] = g_ov_ty[m + 1]
						++m
					}
					g_ov_n = g_ov_n - 1
				}
			}
			else
			{
				if (hit < g_ov_n)
					g_ov_ty[hit] = ty
				else
				{
					if (g_ov_n >= WATCH_MAX)
						Return 1
					CopyNameCap(OvNameSlot(g_ov_n), nm, LOCAL_NAME_CAP)
					g_ov_ty[g_ov_n] = ty
					g_ov_n = g_ov_n + 1
				}
			}
			RefreshLocals()
			Return 0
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
			g_regs_heap = ehs::Libc::Malloc(REGS_BYTES)
			if (g_regs_heap == 0)
				Return 1
			ehs::Libc::Memset(g_regs_heap, 0, REGS_BYTES)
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
			Return SetRegisters(g_regs_heap)
		}

		/* Force editor location from a gutter breakpoint slot. */
		Void ApplyBpLocation(UInt_64 bi)
		{
			UInt_64 line = ehs::Breakpoints::LineAt(bi)
			if (line == 0)
				line = 1
			Char_8 *path = ehs::Breakpoints::PathAt(bi)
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
			UInt_64 rc, line = ehs::Dwarf::Lookup(ip, g_loc_file, 256)
			if (rc == 0)
			{
				g_loc_line = line
				if (g_loc_line == 0)
					g_loc_line = 1
				g_loc_ok = 1
				g_loc_dirty = 1
				if (keepHit >= BP_MAX)
					SetStopLine(g_loc_line)
			}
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
			UInt_64 n = ehs::Breakpoints::Count()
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
				if (PokeData(ba, orig) != 0)
					Return 1
				/* Verify INT3 is gone — otherwise SingleStep re-hits the same BP. */
				UInt_64 cur = PeekData(ba)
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
			UInt_64 w, Bool fine = PeekDataOk(a)
			if (fine == False)
				Return 1
			/* Clear low byte with subtract — (w/256)*256 is 32-bit imul in
			   Arctyx and zeros the rest of the poke word (kills next insn). */
			UInt_64 nw = w - (w & 255)
			nw = nw + 204
			if (PokeData(a, nw) != 0)
				Return 1
			SetBpOrig(i, w)
			g_bp_ins[i] = 1
			Return 0
		}

		Void BpResolveAll()
		{
			UInt_64 n = ehs::Breakpoints::Count()
			UInt_64 i = 0
			While (i < BP_MAX)
			{
				g_bp_has[i] = 0
				SetBpFileAddr(i, 0)
				SetBpAddr(i, 0)
				if (i < n)
				{
					Char_8 *path = ehs::Breakpoints::PathAt(i)
					UInt_64 line = ehs::Breakpoints::LineAt(i)
					UInt_64 rc = 1
					UInt_64 fileA = 0
					if (path != 0)
						rc, fileA = ehs::Dwarf::AddrForLine(path, line)
					if (rc == 0)
					{
						SetBpFileAddr(i, fileA)
						SetBpAddr(i, fileA + g_bias)
						if (fileA != 0)
							g_bp_has[i] = 1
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
			UInt_64 n = ehs::Breakpoints::Count()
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
			UInt_64 rc = SingleStep()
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
				if (g_proc != 0)
				{
					CloseHandle(g_proc)
					g_proc = 0
				}
				g_pid = 0
				g_pending = 0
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
			UInt_64 ln = ehs::Breakpoints::LineAt(bi)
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
			ehs::Libc::Memset(g_regs_heap, 0, REGS_BYTES)
			UInt_64 rc = GetRegisters(g_regs_heap)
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
			Return ehs::Dwarf::Loaded()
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
				if (g_proc != 0)
				{
					CloseHandle(g_proc)
					g_proc = 0
				}
				g_pid = 0
				g_pending = 0
				g_have_regs = 0
				ClearArmedMeta()
				ClearLoc()
				ClearStep()
				ehs::Build::FinishIoCapture(code)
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
			if (g_proc != 0)
			{
				CloseHandle(g_proc)
				g_proc = 0
			}
			g_pid = 0
			g_pending = 0
			g_have_regs = 0
			ClearArmedMeta()
			ClearLoc()
			ClearStep()
			ehs::Build::AbortIoCapture()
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
			ehs::Dwarf::Load(g_exe)
			g_base = 0
			g_bias = 0
			g_rip = 0
			g_have_regs = 0
			g_pending = 0
			g_sys_bp = 0
			g_entry_on = 0
			g_pause_req = 0
			g_proc = 0
			if (EnsureEventBuf() != 0)
				Return 1
			if (ehs::Build::BeginIoCapture(g_exe) != 0)
			{
				Char_8 epipe[] = "console pipe failed"
				SetMsg(epipe)
				Return 1
			}
			UInt_64 wfd = ehs::Build::CaptureWriteFd()
			UInt_64 wh = FdHandle(wfd)
			if (wh != 0)
				SetHandleInformation(wh, 1, 1)
			UInt_64 si = ehs::Libc::Malloc(104)
			UInt_64 pi = ehs::Libc::Malloc(24)
			if (si == 0)
				Return 1
			ehs::Libc::Memset(si, 0, 104)
			ehs::Libc::Memset(pi, 0, 24)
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
			ehs::Libc::Free(si)
			if (ok == 0)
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
			g_main_tid = ids[1]
			g_inspect_tid = ids[1]
			ehs::Libc::Free(pi)
			ehs::Build::CaptureParentDone()
			g_state = ST_RUNNING
			UInt_64 wr = WaitChildQuick(g_pid)
			if (wr != g_pid)
			{
				Char_8 ewait[] = "attach wait failed"
				SetMsg(ewait)
				Stop()
				Return 1
			}
			OnStop(g_wait_status)
			ComputeBias()
			if (g_state == ST_STOPPED)
				ArmBreakpoints()
			ClearLoc()
			UInt_64 nbp = ehs::Breakpoints::Count()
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
				Char_8 e3[] = "Attached — Cont to run"
				SetMsg(e3)
			}
			else
			{
				Char_8 okm[] = "Attached — Cont to run"
				SetMsg(okm)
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
			if (ehs::Breakpoints::Count() != 0)
			{
				if (ArmedCount() == 0)
				{
					Char_8 earm[] = "BP plant failed — not Cont"
					SetMsg(earm)
					Return 1
				}
			}
			UInt_64 rc = DoCont()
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
			UInt_64 w = PeekData(addr)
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
			UInt_64 rc = SingleStep()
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
				if (g_proc != 0)
				{
					CloseHandle(g_proc)
					g_proc = 0
				}
				g_pid = 0
				g_pending = 0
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
					PokeData(addr, orig)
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
				orig = PeekData(addr)
				UInt_64 patched = orig - (orig & 255)
				patched = patched + 204
				if (PokeData(addr, patched) != 0)
					Return 1
				temp = 1
			}
			UInt_64 rc = DoCont()
			if (rc != 0)
			{
				if (temp != 0)
					PokeData(addr, orig)
				Return 1
			}
			g_state = ST_RUNNING
			g_have_regs = 0
			UInt_64 wr = WaitChildQuick(g_pid)
			if (temp != 0)
				PokeData(addr, orig)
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
				UInt_64 ip0 = FileIp(g_rip)
				UInt_64 nrc, next = ehs::Dwarf::NextLineAddr(ip0)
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
				RefreshRegs()
				UInt_64 startRsp = 0
				if (g_regs_heap != 0)
				{
					UInt_64 *sr = (UInt_64 *)g_regs_heap
					startRsp = sr[REG_RSP]
				}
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
					UInt_64 before = g_rip
					UInt_64 clen = CallLenAt(g_rip)
					UInt_64 rc = 0
					if (clen != 0)
						rc = RunToSync(g_rip + clen)
					else
						rc = StepInsn()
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
					if (g_bp_hit < BP_MAX)
					{
						if (g_rip != startRip)
							Break
					}
					RefreshRegs()
					UInt_64 rsp = startRsp
					if (g_regs_heap != 0)
					{
						UInt_64 *rr = (UInt_64 *)g_regs_heap
						rsp = rr[REG_RSP]
					}
					UInt_64 deeper = 0
					if (startRsp != 0)
					{
						if (rsp < startRsp)
							deeper = 1
					}
					if (deeper == 0)
					{
						if (g_have_regs != 0)
						{
							if (g_rip >= target)
								Break
						}
						if (SourceStepDone(startOk, startLine, startFile, startRip) != 0)
							Break
					}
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
			if (g_proc == 0)
				Return 1
			g_pause_req = 1
			DebugBreakProcess(g_proc)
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
			if (g_pending != 0)
				ContinuePending()
			if (g_proc != 0)
			{
				TerminateProcess(g_proc, 1)
				g_state = ST_RUNNING
				WaitChild(g_pid, 0)
				CloseHandle(g_proc)
				g_proc = 0
			}
			if (g_pid != 0)
				DebugActiveProcessStop(g_pid)
			g_pid = 0
			g_state = ST_IDLE
			g_have_regs = 0
			g_rip = 0
			g_pending = 0
			ClearArmedMeta()
			ClearLoc()
			ClearStep()
			ehs::Build::AbortIoCapture()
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
			UInt_64 c = ehs::Breakpoints::Count()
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
			ehs::Breakpoints::ClearAll()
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
