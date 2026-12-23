/* .arctyx project manifest — key=value, same shape as native project.c.
   Requires Libc/Build/OutLog already included by the translation unit (Ui.arc). */

Namespace ehs
{
	Namespace Project
	{
		Const UInt_64 PATH_CAP = 256
		Const UInt_64 NAME_CAP = 64
		Const UInt_64 FILE_MAX = 128
		Const UInt_64 LIB_MAX = 16
		Const UInt_64 OPEN_MAX = 8
		Const UInt_64 BP_MAX = 64
		Const UInt_64 LINE_CAP = 256
		Const UInt_64 CONSOLE_H_DEFAULT = 140

		Str_8 g_proj_path
		Str_8 g_root
		Str_8 g_name
		Str_8 g_entry
		Str_8 g_output
		Str_8 g_folder
		Vector<Str_8> g_files
		UInt_64 g_file_n = 0
		Vector<Str_8> g_libs
		UInt_64 g_lib_n = 0
		/* Editor session: open tabs + active path (relative when under root). */
		Vector<Str_8> g_opens
		UInt_64 g_open_n = 0
		Str_8 g_active
		/* Breakpoints: path + line (OPEN_MAX-style slots). */
		Vector<Str_8> g_bps
		Vector<UInt_64> g_bp_lines
		UInt_64 g_bp_n = 0
		UInt_64 g_console_h = 140
		UInt_64 g_explorer_w = 220
		UInt_64 g_saw_console = 0
		UInt_64 g_saw_explorer = 0
		/* Bottom panel session: which tabs are open + which is selected. */
		UInt_64 g_bot_console = 1
		UInt_64 g_bot_build = 1
		UInt_64 g_bot_debug = 0
		UInt_64 g_bot_git = 1
		UInt_64 g_bot_deps = 1
		/* 0 Console, 1 Build, 2 Debugger, 3 Git, 4 Dependencies */
		UInt_64 g_bot_tab = 0
		UInt_64 g_bot_order[5]
		/* Set while parsing so old projects (tab 1 = Debugger) can migrate. */
		UInt_64 g_saw_bot_build = 0
		/* 0 Run, 1 Debug — launch split-button mode. */
		UInt_64 g_run_mode = 0
		UInt_64 g_loaded = 0
		UInt_64 g_dirty = 0
		Char_8 g_line[256]
		Char_8 g_abs[256]
		/* Separate from g_abs so EntryAbs + OutputAbs can both be live. */
		Char_8 g_out_abs[256]
		Char_8 g_tmp[256]
		Char_8 g_num[32]
		Str_8 g_arch("x64")
		Str_8 g_tgt("linux")
		Str_8 g_mode("debug")
		Str_8 g_kind("executable")
		UInt_64 g_gui = 0

		Char_8 g_kw_name[] = "name"
		Char_8 g_kw_entry[] = "entry"
		Char_8 g_kw_output[] = "output"
		Char_8 g_kw_arch[] = "arch"
		Char_8 g_kw_target[] = "target"
		Char_8 g_kw_mode[] = "mode"
		Char_8 g_kw_kind[] = "kind"
		Char_8 g_kw_gui[] = "gui"
		Char_8 g_kw_folder[] = "folder"
		Char_8 g_kw_file[] = "file"
		Char_8 g_kw_library[] = "library"
		Char_8 g_kw_console[] = "console_h"
		Char_8 g_kw_explorer[] = "explorer_w"
		Char_8 g_kw_bot_console[] = "bot_console"
		Char_8 g_kw_bot_build[] = "bot_build"
		Char_8 g_kw_bot_debug[] = "bot_debug"
		Char_8 g_kw_bot_git[] = "bot_git"
		Char_8 g_kw_bot_deps[] = "bot_deps"
		Char_8 g_kw_bot_tab[] = "bot_tab"
		Char_8 g_kw_bot_order[] = "bot_order"
		Char_8 g_kw_run_mode[] = "run_mode"
		Char_8 g_kw_open[] = "open"
		Char_8 g_kw_active[] = "active"
		Char_8 g_kw_bp[] = "breakpoint"
		Char_8 g_kw_version[] = "version"
		Char_8 g_mode_debug[] = "debug"
		Char_8 g_mode_release[] = "release"
		Char_8 g_kind_exe[] = "executable"
		Char_8 g_kind_lib[] = "library"
		Char_8 g_kind_shared[] = "shared"
		Char_8 g_kind_exe_ui[] = "Executable"
		Char_8 g_kind_lib_ui[] = "Static Library"
		Char_8 g_kind_shared_ui[] = "Shared Library"
		Char_8 g_kind_static[] = "static"
		Char_8 g_dot_arctyx[] = ".arctyx"
		Char_8 g_main_arc[] = "Main.arc"
		Char_8 g_src_main[] = "src/Main.arc"
		Char_8 g_folder_dot[] = "."
		Char_8 g_hdr[] = "# Arctyx Studio project\n"
		Char_8 g_ver[] = "version=1\n"
		Char_8 g_seed0[] = "UInt_8 Main(Const Char_8 *args)\n"
		Char_8 g_seed1[] = "{\n"
		Char_8 g_seed2[] = "\tReturn 0\n"
		Char_8 g_seed3[] = "}\n"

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

		UInt_64 StrLen(Char_8 *s)
		{
			UInt_64 n = 0
			While (n < 2048)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				If (ch == 0)
					Return n
				++n
			}
			Return n
		}

		UInt_64 StrEq(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (1)
			{
				UInt_64 ca = a[i]
				ca = ca & 255
				UInt_64 cb = b[i]
				cb = cb & 255
				If (ca != cb)
					Return 0
				If (ca == 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 EndsWith(Char_8 *s, Char_8 *suf)
		{
			UInt_64 n = StrLen(s)
			UInt_64 m = StrLen(suf)
			If (m > n)
				Return 0
			UInt_64 i = 0
			While (i < m)
			{
				UInt_64 a = s[n - m + i]
				a = a & 255
				UInt_64 b = suf[i]
				b = b & 255
				If (a != b)
					Return 0
				++i
			}
			Return 1
		}

		UInt_64 IsSep(UInt_64 ch)
		{
			ch = ch & 255
			If (ch == 47)
				Return 1
			If (ehs::Libc::HostLinux() != 0)
				Return 0
			If (ch == 92)
				Return 1
			Return 0
		}

		UInt_64 IsAbs(Char_8 *path)
		{
			If (path == 0)
				Return 0
			UInt_64 c0 = path[0]
			c0 = c0 & 255
			If (c0 == 0)
				Return 0
			If (ehs::Libc::HostLinux() != 0)
			{
				If (c0 == 47)
					Return 1
				Return 0
			}
			If (IsSep(c0) != 0)
				Return 1
			UInt_64 c1 = path[1]
			c1 = c1 & 255
			If (c1 == 58)
				Return 1
			Return 0
		}

		UInt_64 Exists(Char_8 *path)
		{
			If (path == 0)
				Return 0
			If (path[0] == 0)
				Return 0
			If (access(path, ehs::Libc::F_OK) == 0)
				Return 1
			Return 0
		}

		Void Dirname(Char_8 *path, Char_8 *out, UInt_64 cap)
		{
			CopyZ(out, path, cap)
			UInt_64 n = StrLen(out)
			UInt_64 i = n
			While (i != 0)
			{
				--i
				UInt_64 ch = out[i]
				ch = ch & 255
				If (IsSep(ch) != 0)
				{
					If (i == 0)
					{
						out[1] = 0
						Return
					}
					/* Keep the slash on a drive root such as C:\ */
					If (ehs::Libc::HostLinux() == 0)
					{
						If (i == 2)
						{
							UInt_64 c1 = out[1]
							c1 = c1 & 255
							If (c1 == 58)
							{
								out[3] = 0
								Return
							}
						}
					}
					out[i] = 0
					Return
				}
			}
			out[0] = 46
			out[1] = 0
			Return
		}

		Void Join(Char_8 *out, UInt_64 cap, Char_8 *root, Char_8 *rel)
		{
			If (rel == 0)
			{
				out[0] = 0
				Return
			}
			If (rel[0] == 0)
			{
				out[0] = 0
				Return
			}
			UInt_64 r0 = rel[0]
			r0 = r0 & 255
			If (IsAbs(rel) != 0)
			{
				CopyZ(out, rel, cap)
				Return
			}
			UInt_64 n = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = root[n]
				ch = ch & 255
				out[n] = ch
				If (ch == 0)
					Break
				++n
			}
			If (n + 2 >= cap)
			{
				out[cap - 1] = 0
				Return
			}
			out[n] = 47
			++n
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = rel[i]
				ch = ch & 255
				out[n] = ch
				If (ch == 0)
					Return
				++n
				++i
			}
			out[cap - 1] = 0
			Return
		}

		Void AppendZ(Char_8 *dst, UInt_64 cap, Char_8 *suf)
		{
			UInt_64 n = StrLen(dst)
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = suf[i]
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

		Char_8 *AsCStr(Str_8 s)
		{
			Char_8 *p = s
			Return p
		}

		Char_8 *FileSlot(UInt_64 i)
		{
			If (i >= g_files.Size())
			{
				g_tmp[0] = 0
				Return g_tmp
			}
			Str_8 *slots = g_files
			Char_8 *p = slots[i]
			Return p
		}

		Char_8 *LibSlot(UInt_64 i)
		{
			If (i >= g_libs.Size())
			{
				g_tmp[0] = 0
				Return g_tmp
			}
			Str_8 *slots = g_libs
			Char_8 *p = slots[i]
			Return p
		}

		Void PushFile(Char_8 *rel)
		{
			Str_8 item
			item = rel
			g_files.Push(item)
			g_file_n = g_files.Size()
			Return
		}

		Void PushLib(Char_8 *rel)
		{
			Str_8 item
			item = rel
			g_libs.Push(item)
			g_lib_n = g_libs.Size()
			Return
		}

		Void SetFile(UInt_64 i, Char_8 *rel)
		{
			If (i >= g_files.Size())
				Return
			Str_8 item
			item = rel
			Str_8 *slots = g_files
			slots[i] = item
			Return
		}

		Void SetLib(UInt_64 i, Char_8 *rel)
		{
			If (i >= g_libs.Size())
				Return
			Str_8 item
			item = rel
			Str_8 *slots = g_libs
			slots[i] = item
			Return
		}

		UInt_64 PathEqI(Char_8 *a, Char_8 *b)
		{
			UInt_64 i = 0
			While (1)
			{
				UInt_64 ca = a[i]
				ca = ca & 255
				UInt_64 cb = b[i]
				cb = cb & 255
				If (IsSep(ca) != 0)
					ca = 47
				If (IsSep(cb) != 0)
					cb = 47
				If (ca >= 65)
				{
					If (ca <= 90)
						ca = ca + 32
				}
				If (cb >= 65)
				{
					If (cb <= 90)
						cb = cb + 32
				}
				If (ca != cb)
					Return 0
				If (ca == 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 EndsWithI(Char_8 *s, Char_8 *suf)
		{
			UInt_64 n = StrLen(s)
			UInt_64 m = StrLen(suf)
			If (m > n)
				Return 0
			UInt_64 i = 0
			While (i < m)
			{
				UInt_64 a = s[n - m + i]
				a = a & 255
				UInt_64 b = suf[i]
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

		UInt_64 IsLibraryPath(Char_8 *path)
		{
			Char_8 arclib[] = ".arclib"
			Char_8 dll[] = ".dll"
			Char_8 so[] = ".so"
			Char_8 dylib[] = ".dylib"
			If (EndsWithI(path, arclib) != 0)
				Return 1
			If (EndsWithI(path, dll) != 0)
				Return 1
			If (EndsWithI(path, so) != 0)
				Return 1
			If (EndsWithI(path, dylib) != 0)
				Return 1
			Return 0
		}

		UInt_64 IsSharedLibPath(Char_8 *path)
		{
			Char_8 dll[] = ".dll"
			Char_8 so[] = ".so"
			Char_8 dylib[] = ".dylib"
			If (EndsWithI(path, dll) != 0)
				Return 1
			If (EndsWithI(path, so) != 0)
				Return 1
			If (EndsWithI(path, dylib) != 0)
				Return 1
			Return 0
		}

		Void Relativize(Char_8 *abs, Char_8 *out, UInt_64 cap)
		{
			CopyZ(out, abs, cap)
			If (g_root.Len() == 0)
				Return
			UInt_64 rn = StrLen(g_root)
			UInt_64 i = 0
			While (i < rn)
			{
				UInt_64 ca = abs[i]
				ca = ca & 255
				UInt_64 cb = g_root[i]
				cb = cb & 255
				If (IsSep(ca) != 0)
					ca = 47
				If (IsSep(cb) != 0)
					cb = 47
				If (ca >= 65)
				{
					If (ca <= 90)
						ca = ca + 32
				}
				If (cb >= 65)
				{
					If (cb <= 90)
						cb = cb + 32
				}
				If (ca != cb)
					Return
				++i
			}
			UInt_64 next = abs[rn]
			next = next & 255
			If (next == 0)
			{
				out[0] = 46
				out[1] = 0
				Return
			}
			If (IsSep(next) == 0)
				Return
			CopyZ(out, abs + rn + 1, cap)
			Return
		}

		Char_8 *OpenSlot(UInt_64 i)
		{
			If (i >= g_opens.Size())
			{
				g_tmp[0] = 0
				Return g_tmp
			}
			Str_8 *slots = g_opens
			Char_8 *p = slots[i]
			Return p
		}

		Char_8 *BpSlot(UInt_64 i)
		{
			If (i >= g_bps.Size())
			{
				g_tmp[0] = 0
				Return g_tmp
			}
			Str_8 *slots = g_bps
			Char_8 *p = slots[i]
			Return p
		}

		Void PushOpen(Char_8 *rel)
		{
			Str_8 item
			item = rel
			g_opens.Push(item)
			g_open_n = g_opens.Size()
			Return
		}

		Void PushBp(Char_8 *rel, UInt_64 line)
		{
			Str_8 item
			item = rel
			g_bps.Push(item)
			g_bp_lines.Push(line)
			g_bp_n = g_bps.Size()
			Return
		}

		UInt_64 ParseUInt(Char_8 *s)
		{
			UInt_64 v = 0
			UInt_64 i = 0
			While (i < 20)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				If (ch < 48)
					Break
				If (ch > 57)
					Break
				v = v * 10
				v = v + (ch - 48)
				++i
			}
			Return v
		}

		Void FormatUInt(Char_8 *out, UInt_64 cap, UInt_64 v)
		{
			If (cap == 0)
				Return
			If (cap == 1)
			{
				out[0] = 0
				Return
			}
			If (v == 0)
			{
				out[0] = 48
				out[1] = 0
				Return
			}
			Char_8 tmp[24]
			UInt_64 n = 0
			While (v != 0)
			{
				If (n >= 24)
					Break
				tmp[n] = (v % 10) + 48
				v = v / 10
				++n
			}
			UInt_64 i = 0
			While (i < n)
			{
				If (i + 1 >= cap)
					Break
				out[i] = tmp[n - 1 - i]
				++i
			}
			out[i] = 0
			Return
		}

		/* Prefer path relative to project root when abs is under g_root. */
		Void RelFromAbs(Char_8 *abs, Char_8 *out, UInt_64 cap)
		{
			If (abs == 0)
			{
				out[0] = 0
				Return
			}
			If (abs[0] == 0)
			{
				out[0] = 0
				Return
			}
			UInt_64 rn = g_root.Len()
			If (rn == 0)
			{
				CopyZ(out, abs, cap)
				Return
			}
			UInt_64 i = 0
			While (i < rn)
			{
				UInt_64 a = abs[i]
				a = a & 255
				UInt_64 b = g_root[i]
				b = b & 255
				If (a != b)
				{
					CopyZ(out, abs, cap)
					Return
				}
				++i
			}
			UInt_64 ch = abs[rn]
			ch = ch & 255
			If (ch == 0)
			{
				out[0] = 46
				out[1] = 0
				Return
			}
			If (IsSep(ch) != 0)
			{
				CopyZ(out, abs + rn + 1, cap)
				Return
			}
			CopyZ(out, abs, cap)
			Return
		}

		Void ClearSession()
		{
			g_opens.Clear()
			g_bps.Clear()
			g_bp_lines.Clear()
			g_open_n = 0
			g_bp_n = 0
			g_active = ""
			g_console_h = CONSOLE_H_DEFAULT
			g_explorer_w = 220
			g_saw_console = 0
			g_saw_explorer = 0
			g_bot_console = 1
			g_bot_build = 1
			g_bot_debug = 0
			g_bot_git = 1
			g_bot_deps = 1
			g_bot_tab = 0
			g_bot_order[0] = 0
			g_bot_order[1] = 1
			g_bot_order[2] = 2
			g_bot_order[3] = 3
			g_bot_order[4] = 4
			g_saw_bot_build = 0
			g_run_mode = 0
			Return
		}

		Void SetExplorerW(UInt_64 w)
		{
			If (w == 0)
				w = 220
			g_explorer_w = w
			Return
		}

		UInt_64 ExplorerW()
		{
			If (g_explorer_w == 0)
				Return 220
			Return g_explorer_w
		}

		Void SetRunMode(UInt_64 mode)
		{
			g_run_mode = 0
			If (mode != 0)
				g_run_mode = 1
			Return
		}

		UInt_64 RunMode()
		{
			Return g_run_mode
		}

		Void SetConsoleH(UInt_64 h)
		{
			If (h == 0)
				h = CONSOLE_H_DEFAULT
			g_console_h = h
			Return
		}

		UInt_64 ConsoleH()
		{
			If (g_console_h == 0)
				Return CONSOLE_H_DEFAULT
			Return g_console_h
		}

		Void SetBotGit(UInt_64 gitOn)
		{
			g_bot_git = 0
			If (gitOn != 0)
				g_bot_git = 1
			Return
		}

		Void SetBotDeps(UInt_64 depsOn)
		{
			g_bot_deps = 0
			If (depsOn != 0)
				g_bot_deps = 1
			Return
		}

		Void SetBotPanel(UInt_64 consoleOn, UInt_64 buildOn, UInt_64 debugOn, UInt_64 tab)
		{
			g_bot_console = 0
			If (consoleOn != 0)
				g_bot_console = 1
			g_bot_build = 0
			If (buildOn != 0)
				g_bot_build = 1
			g_bot_debug = 0
			If (debugOn != 0)
				g_bot_debug = 1
			g_bot_tab = 0
			If (tab == 1)
				g_bot_tab = 1
			Elif (tab == 2)
				g_bot_tab = 2
			Elif (tab == 3)
				g_bot_tab = 3
			Elif (tab == 4)
				g_bot_tab = 4
			/* Active tab must refer to an open panel. */
			If (g_bot_tab == 0)
			{
				If (g_bot_console == 0)
				{
					If (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_bot_debug != 0)
						g_bot_tab = 2
					Elif (g_bot_git != 0)
						g_bot_tab = 3
					Elif (g_bot_deps != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 1)
			{
				If (g_bot_build == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_bot_debug != 0)
						g_bot_tab = 2
					Elif (g_bot_git != 0)
						g_bot_tab = 3
					Elif (g_bot_deps != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 2)
			{
				If (g_bot_debug == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_bot_git != 0)
						g_bot_tab = 3
					Elif (g_bot_deps != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_tab == 3)
			{
				If (g_bot_git == 0)
				{
					If (g_bot_console != 0)
						g_bot_tab = 0
					Elif (g_bot_build != 0)
						g_bot_tab = 1
					Elif (g_bot_debug != 0)
						g_bot_tab = 2
					Elif (g_bot_deps != 0)
						g_bot_tab = 4
				}
			}
			Elif (g_bot_deps == 0)
			{
				If (g_bot_console != 0)
					g_bot_tab = 0
				Elif (g_bot_build != 0)
					g_bot_tab = 1
				Elif (g_bot_debug != 0)
					g_bot_tab = 2
				Elif (g_bot_git != 0)
					g_bot_tab = 3
			}
			Return
		}

		UInt_64 BotConsole()
		{
			Return g_bot_console
		}

		UInt_64 BotBuild()
		{
			Return g_bot_build
		}

		UInt_64 BotDebug()
		{
			Return g_bot_debug
		}

		UInt_64 BotGit()
		{
			Return g_bot_git
		}

		UInt_64 BotDeps()
		{
			Return g_bot_deps
		}

		UInt_64 BotTab()
		{
			Return g_bot_tab
		}

		Void ResetBotOrder()
		{
			g_bot_order[0] = 0
			g_bot_order[1] = 1
			g_bot_order[2] = 2
			g_bot_order[3] = 3
			g_bot_order[4] = 4
			Return
		}

		Void SetBotOrder(UInt_64 a, UInt_64 b, UInt_64 c, UInt_64 d, UInt_64 e)
		{
			UInt_64 seen0 = 0
			UInt_64 seen1 = 0
			UInt_64 seen2 = 0
			UInt_64 seen3 = 0
			UInt_64 seen4 = 0
			UInt_64 vals[5]
			vals[0] = a
			vals[1] = b
			vals[2] = c
			vals[3] = d
			vals[4] = e
			UInt_64 i = 0
			While (i < 5)
			{
				UInt_64 v = vals[i]
				If (v == 0)
					seen0 = 1
				Elif (v == 1)
					seen1 = 1
				Elif (v == 2)
					seen2 = 1
				Elif (v == 3)
					seen3 = 1
				Elif (v == 4)
					seen4 = 1
				Else
				{
					ResetBotOrder()
					Return
				}
				++i
			}
			If (seen0 == 0)
			{
				ResetBotOrder()
				Return
			}
			If (seen1 == 0)
			{
				ResetBotOrder()
				Return
			}
			If (seen2 == 0)
			{
				ResetBotOrder()
				Return
			}
			If (seen3 == 0)
			{
				ResetBotOrder()
				Return
			}
			If (seen4 == 0)
			{
				ResetBotOrder()
				Return
			}
			g_bot_order[0] = a
			g_bot_order[1] = b
			g_bot_order[2] = c
			g_bot_order[3] = d
			g_bot_order[4] = e
			Return
		}

		UInt_64 BotOrderAt(UInt_64 i)
		{
			If (i >= 5)
				Return 0
			Return g_bot_order[i]
		}

		Void ParseBotOrder(Char_8 *val)
		{
			ResetBotOrder()
			If (val == 0)
				Return
			UInt_64 got[5]
			UInt_64 n = 0
			UInt_64 i = 0
			While (val[i] != 0)
			{
				UInt_64 ch = val[i]
				ch = ch & 255
				If (ch >= 48)
				{
					If (ch <= 52)
					{
						If (n < 5)
						{
							got[n] = ch - 48
							++n
						}
					}
				}
				++i
			}
			If (n != 5)
				Return
			SetBotOrder(got[0], got[1], got[2], got[3], got[4])
			Return
		}

		Void AddOpen(Char_8 *rel)
		{
			If (rel == 0)
				Return
			If (rel[0] == 0)
				Return
			If (g_open_n >= OPEN_MAX)
				Return
			PushOpen(rel)
			Return
		}

		Void SetActiveRel(Char_8 *rel)
		{
			If (rel == 0)
			{
				g_active = ""
				Return
			}
			g_active = rel
			Return
		}

		Void AddBreakpoint(Char_8 *rel, UInt_64 line)
		{
			If (rel == 0)
				Return
			If (rel[0] == 0)
				Return
			If (line == 0)
				Return
			If (g_bp_n >= BP_MAX)
				Return
			PushBp(rel, line)
			Return
		}

		UInt_64 OpenCount()
		{
			Return g_open_n
		}

		Char_8 *OpenRel(UInt_64 i)
		{
			If (i >= g_open_n)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Return OpenSlot(i)
		}

		Char_8 *OpenAbs(UInt_64 i)
		{
			Char_8 *rel = OpenRel(i)
			If (rel[0] == 0)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Char_8 *rootp = g_root
			Join(g_abs, PATH_CAP, rootp, rel)
			Return g_abs
		}

		Char_8 *ActiveRel()
		{
			Char_8 *p = g_active
			Return p
		}

		Char_8 *ActiveAbs()
		{
			If (g_active.Len() == 0)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Join(g_abs, PATH_CAP, g_root, g_active)
			Return g_abs
		}

		UInt_64 BpCount()
		{
			Return g_bp_n
		}

		Char_8 *BpRel(UInt_64 i)
		{
			If (i >= g_bp_n)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Return BpSlot(i)
		}

		Char_8 *BpAbs(UInt_64 i)
		{
			Char_8 *rel = BpRel(i)
			If (rel[0] == 0)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Join(g_abs, PATH_CAP, g_root, rel)
			Return g_abs
		}

		UInt_64 BpLine(UInt_64 i)
		{
			If (i >= g_bp_n)
				Return 0
			UInt_64 *lines = g_bp_lines
			Return lines[i]
		}

		Void Clear()
		{
			g_proj_path = ""
			g_root = ""
			g_name = ""
			g_entry = ""
			g_output = ""
			g_folder = ""
			g_arch = "x64"
			g_tgt = "linux"
			g_mode = "debug"
			g_kind = g_kind_exe
			g_gui = 0
			g_files.Clear()
			g_libs.Clear()
			g_file_n = 0
			g_lib_n = 0
			ClearSession()
			g_loaded = 0
			g_dirty = 0
			Return
		}

		UInt_64 Loaded()
		{
			Return g_loaded
		}

		Char_8 *Path()
		{
			Char_8 *p = g_proj_path
			Return p
		}

		Char_8 *Root()
		{
			Char_8 *p = g_root
			Return p
		}

		Char_8 *Name()
		{
			If (g_name.Len() != 0)
			{
				Char_8 *p = g_name
				Return p
			}
			Return g_folder_dot
		}

		Char_8 *EntryRel()
		{
			Char_8 *p = g_entry
			Return p
		}

		Char_8 *EntryAbs()
		{
			If (g_loaded == 0)
			{
				g_abs[0] = 0
				Return g_abs
			}
			If (g_entry.Len() == 0)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Join(g_abs, PATH_CAP, g_root, g_entry)
			Return g_abs
		}

		Char_8 *OutputRel()
		{
			Char_8 *p = g_output
			Return p
		}

		Char_8 *OutputAbs()
		{
			If (g_loaded == 0)
			{
				g_out_abs[0] = 0
				Return g_out_abs
			}
			If (g_output.Len() == 0)
			{
				g_out_abs[0] = 0
				Return g_out_abs
			}
			Join(g_out_abs, PATH_CAP, g_root, g_output)
			Return g_out_abs
		}

		UInt_64 FileCount()
		{
			If (g_loaded == 0)
				Return 0
			Return g_file_n
		}

		Char_8 *FileRel(UInt_64 i)
		{
			If (i >= g_file_n)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Return FileSlot(i)
		}

		Char_8 *FileAbs(UInt_64 i)
		{
			Char_8 *rel = FileRel(i)
			If (rel[0] == 0)
				Return rel
			Join(g_abs, PATH_CAP, g_root, rel)
			Return g_abs
		}

		Char_8 *FileLabel(UInt_64 i)
		{
			Char_8 *rel = FileRel(i)
			UInt_64 n = StrLen(rel)
			UInt_64 cut = 0
			UInt_64 j = 0
			While (j < n)
			{
				UInt_64 ch = rel[j]
				ch = ch & 255
				If (IsSep(ch) != 0)
					cut = j + 1
				++j
			}
			Return rel + cut
		}

		Void EnsureEntryListed()
		{
			If (g_entry.Len() == 0)
				Return
			UInt_64 i = 0
			While (i < g_file_n)
			{
				If (StrEq(FileSlot(i), g_entry) != 0)
					Return
				++i
			}
			If (g_file_n >= FILE_MAX)
				Return
			PushFile(g_entry)
			Return
		}

		/* Add a project-relative source path to file= (no-op if already listed). */
		UInt_64 AddFile(Char_8 *rel)
		{
			If (rel == 0)
				Return 1
			If (rel[0] == 0)
				Return 1
			If (g_loaded == 0)
				Return 1
			If (EndsWith(rel, g_dot_arctyx) != 0)
				Return 1
			UInt_64 i = 0
			While (i < g_file_n)
			{
				If (StrEq(FileSlot(i), rel) != 0)
					Return 0
				++i
			}
			If (g_file_n >= FILE_MAX)
				Return 1
			PushFile(rel)
			g_dirty = 1
			Return 0
		}

		Void RemoveFile(Char_8 *rel)
		{
			If (rel == 0)
				Return
			If (g_loaded == 0)
				Return
			UInt_64 i = 0
			While (i < g_file_n)
			{
				If (StrEq(FileSlot(i), rel) != 0)
				{
					g_files.Erase(i)
					g_file_n = g_files.Size()
					g_dirty = 1
					Return
				}
				++i
			}
			Return
		}

		Void RenameFile(Char_8 *oldRel, Char_8 *newRel)
		{
			If (oldRel == 0)
				Return
			If (newRel == 0)
				Return
			If (g_loaded == 0)
				Return
			UInt_64 i = 0
			While (i < g_file_n)
			{
				If (StrEq(FileSlot(i), oldRel) != 0)
				{
					SetFile(i, newRel)
					g_dirty = 1
					Return
				}
				++i
			}
			Return
		}

		UInt_64 LibraryCount()
		{
			If (g_loaded == 0)
				Return 0
			Return g_lib_n
		}

		Char_8 *LibraryRel(UInt_64 i)
		{
			If (i >= g_lib_n)
			{
				g_abs[0] = 0
				Return g_abs
			}
			Return LibSlot(i)
		}

		Char_8 *LibraryAbs(UInt_64 i)
		{
			Char_8 *rel = LibraryRel(i)
			If (rel[0] == 0)
				Return rel
			Join(g_abs, PATH_CAP, g_root, rel)
			Return g_abs
		}

		UInt_64 AddLibrary(Char_8 *abs)
		{
			If (abs == 0)
				Return 1
			If (abs[0] == 0)
				Return 1
			If (g_loaded == 0)
				Return 1
			If (IsLibraryPath(abs) == 0)
				Return 1
			Char_8 stored[256]
			Relativize(abs, stored, PATH_CAP)
			UInt_64 i = 0
			While (i < g_lib_n)
			{
				If (PathEqI(LibSlot(i), stored) != 0)
					Return 0
				++i
			}
			If (g_lib_n >= LIB_MAX)
				Return 1
			PushLib(stored)
			g_dirty = 1
			Return 0
		}

		UInt_64 RemoveLibraryAbs(Char_8 *abs)
		{
			If (abs == 0)
				Return 1
			If (g_loaded == 0)
				Return 1
			UInt_64 i = 0
			While (i < g_lib_n)
			{
				Join(g_tmp, PATH_CAP, g_root, LibSlot(i))
				If (PathEqI(g_tmp, abs) != 0)
				{
					g_libs.Erase(i)
					g_lib_n = g_libs.Size()
					g_dirty = 1
					Return 0
				}
				++i
			}
			Return 1
		}

		/* Create an empty file at abs path (0644). Returns 0 on success. */
		UInt_64 CreateEmptyFile(Char_8 *abs)
		{
			If (abs == 0)
				Return 1
			If (abs[0] == 0)
				Return 1
			UInt_64 flags = ehs::Libc::O_CREAT
			flags = flags + ehs::Libc::O_WRONLY
			flags = flags + ehs::Libc::O_TRUNC
			UInt_64 fd = ehs::Libc::OpenFile(abs, flags, 420)
			If (fd == 18446744073709551615)
				Return 1
			close(fd)
			Return 0
		}

		/* Create a directory at abs path (0755). Returns 0 on success. */
		UInt_64 CreateDir(Char_8 *abs)
		{
			If (abs == 0)
				Return 1
			If (abs[0] == 0)
				Return 1
			If (Exists(abs) != 0)
				Return 0
			If (mkdir(abs, 493) != 0)
				Return 1
			Return 0
		}

		/* Drop accidental file=*.arctyx rows (manifest is not a source file). */
		Void StripManifestFromFiles()
		{
			UInt_64 i = 0
			While (i < g_file_n)
			{
				If (EndsWith(FileSlot(i), g_dot_arctyx) != 0)
				{
					g_files.Erase(i)
					g_file_n = g_files.Size()
					Continue
				}
				++i
			}
			Return
		}

		/* Basename of the loaded .arctyx (for explorer label). */
		Char_8 *PathBase()
		{
			Char_8 *path = g_proj_path
			UInt_64 n = StrLen(path)
			UInt_64 cut = 0
			UInt_64 j = 0
			While (j < n)
			{
				UInt_64 ch = path[j]
				ch = ch & 255
				If (IsSep(ch) != 0)
					cut = j + 1
				++j
			}
			Return path + cut
		}

		Void ApplyKind(Char_8 *kind)
		{
			If (StrEq(kind, g_kind_lib) != 0)
				ehs::Build::SetKindAt(1)
			Elif (StrEq(kind, g_kind_static) != 0)
				ehs::Build::SetKindAt(1)
			Elif (StrEq(kind, g_kind_lib_ui) != 0)
				ehs::Build::SetKindAt(1)
			Elif (StrEq(kind, g_kind_shared) != 0)
				ehs::Build::SetKindAt(2)
			Elif (StrEq(kind, g_kind_shared_ui) != 0)
				ehs::Build::SetKindAt(2)
			Else
				ehs::Build::SetKindAt(0)
			g_kind = ehs::Build::KindKey()
			Return
		}

		Void ApplyBuild(Char_8 *arch, Char_8 *target, Char_8 *mode)
		{
			ehs::Build::Ensure()
			Char_8 a64[] = "aarch64"
			If (StrEq(arch, a64) != 0)
				ehs::Build::SetArchAt(1)
			Else
				ehs::Build::SetArchAt(0)
			Char_8 win[] = "windows"
			Char_8 mac[] = "macos"
			If (StrEq(target, win) != 0)
				ehs::Build::SetTargetAt(1)
			Elif (StrEq(target, mac) != 0)
				ehs::Build::SetTargetAt(2)
			Else
				ehs::Build::SetTargetAt(0)
			If (StrEq(mode, g_mode_release) != 0)
				ehs::Build::SetModeAt(1)
			Else
				ehs::Build::SetModeAt(0)
			g_mode = ehs::Build::Mode()
			ApplyKind(g_kind)
			ehs::Build::SetGui(g_gui)
			Return
		}

		Void TrimLine(Char_8 *s)
		{
			UInt_64 n = StrLen(s)
			While (n != 0)
			{
				UInt_64 ch = s[n - 1]
				ch = ch & 255
				If (ch == 10)
				{
					--n
					s[n] = 0
				}
				Elif (ch == 13)
				{
					--n
					s[n] = 0
				}
				Elif (ch == 32)
				{
					--n
					s[n] = 0
				}
				Elif (ch == 9)
				{
					--n
					s[n] = 0
				}
				Else
					Break
			}
			Return
		}

		Void ApplyLine()
		{
			If (g_line[0] == 0)
				Return
			UInt_64 c0 = g_line[0]
			c0 = c0 & 255
			If (c0 == 35)
				Return
			UInt_64 eq = 0
			UInt_64 i = 0
			While (i < 256)
			{
				UInt_64 ch = g_line[i]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch == 61)
				{
					eq = i
					Break
				}
				++i
			}
			If (eq == 0)
				Return
			g_line[eq] = 0
			Char_8 *key = g_line
			Char_8 *val = g_line + eq + 1
			If (StrEq(key, g_kw_name) != 0)
				g_name = val
			Elif (StrEq(key, g_kw_entry) != 0)
				g_entry = val
			Elif (StrEq(key, g_kw_output) != 0)
				g_output = val
			Elif (StrEq(key, g_kw_arch) != 0)
				g_arch = val
			Elif (StrEq(key, g_kw_target) != 0)
				g_tgt = val
			Elif (StrEq(key, g_kw_mode) != 0)
				g_mode = val
			Elif (StrEq(key, g_kw_kind) != 0)
				g_kind = val
			Elif (StrEq(key, g_kw_gui) != 0)
			{
				g_gui = 0
				If (ParseUInt(val) != 0)
					g_gui = 1
			}
			Elif (StrEq(key, g_kw_folder) != 0)
				g_folder = val
			Elif (StrEq(key, g_kw_file) != 0)
			{
				If (g_file_n < FILE_MAX)
					PushFile(val)
			}
			Elif (StrEq(key, g_kw_library) != 0)
			{
				If (g_lib_n < LIB_MAX)
					PushLib(val)
			}
			Elif (StrEq(key, g_kw_console) != 0)
			{
				UInt_64 h = ParseUInt(val)
				If (h != 0)
					g_console_h = h
				g_saw_console = 1
			}
			Elif (StrEq(key, g_kw_explorer) != 0)
			{
				UInt_64 w = ParseUInt(val)
				If (w != 0)
					g_explorer_w = w
				g_saw_explorer = 1
			}
			Elif (StrEq(key, g_kw_bot_console) != 0)
			{
				g_bot_console = 0
				If (ParseUInt(val) != 0)
					g_bot_console = 1
			}
			Elif (StrEq(key, g_kw_bot_build) != 0)
			{
				g_saw_bot_build = 1
				g_bot_build = 0
				If (ParseUInt(val) != 0)
					g_bot_build = 1
			}
			Elif (StrEq(key, g_kw_bot_debug) != 0)
			{
				g_bot_debug = 0
				If (ParseUInt(val) != 0)
					g_bot_debug = 1
			}
			Elif (StrEq(key, g_kw_bot_git) != 0)
			{
				g_bot_git = 0
				If (ParseUInt(val) != 0)
					g_bot_git = 1
			}
			Elif (StrEq(key, g_kw_bot_deps) != 0)
			{
				g_bot_deps = 0
				If (ParseUInt(val) != 0)
					g_bot_deps = 1
			}
			Elif (StrEq(key, g_kw_bot_tab) != 0)
			{
				UInt_64 t = ParseUInt(val)
				g_bot_tab = 0
				If (t == 1)
					g_bot_tab = 1
				Elif (t == 2)
					g_bot_tab = 2
				Elif (t == 3)
					g_bot_tab = 3
				Elif (t == 4)
					g_bot_tab = 4
			}
			Elif (StrEq(key, g_kw_bot_order) != 0)
				ParseBotOrder(val)
			Elif (StrEq(key, g_kw_run_mode) != 0)
			{
				g_run_mode = 0
				If (ParseUInt(val) != 0)
					g_run_mode = 1
			}
			Elif (StrEq(key, g_kw_open) != 0)
				AddOpen(val)
			Elif (StrEq(key, g_kw_active) != 0)
				SetActiveRel(val)
			Elif (StrEq(key, g_kw_bp) != 0)
			{
				/* breakpoint=path:line — line is after the last colon. */
				UInt_64 n = StrLen(val)
				UInt_64 cut = n
				UInt_64 j = n
				While (j != 0)
				{
					--j
					UInt_64 ch = val[j]
					ch = ch & 255
					If (ch == 58)
					{
						cut = j
						Break
					}
				}
				If (cut < n)
				{
					UInt_64 line = ParseUInt(val + cut + 1)
					If (line != 0)
					{
						CopyZ(g_tmp, val, PATH_CAP)
						If (cut < PATH_CAP)
							g_tmp[cut] = 0
						AddBreakpoint(g_tmp, line)
					}
				}
			}
			Return
		}

		UInt_64 Load(Char_8 *path)
		{
			If (Exists(path) == 0)
				Return 1
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(path, modeR)
			If (fp == 0)
				Return 1
			Clear()
			g_proj_path = path
			Dirname(path, g_tmp, PATH_CAP)
			g_root = g_tmp
			While (1)
			{
				UInt_64 got = fgets(g_line, LINE_CAP, fp)
				If (got == 0)
					Break
				TrimLine(g_line)
				ApplyLine()
			}
			fclose(fp)
			/* Pre-Build-tab projects used bot_tab=1 for Debugger. */
			If (g_saw_bot_build == 0)
			{
				If (g_bot_tab == 1)
					g_bot_tab = 2
				g_bot_build = 1
			}
			ApplyBuild(g_arch, g_tgt, g_mode)
			StripManifestFromFiles()
			EnsureEntryListed()
			If (g_folder.Len() == 0)
				g_folder = g_folder_dot
			chdir(g_root)
			g_loaded = 1
			g_dirty = 0
			ehs::Setup::AdoptPanelSizes(g_console_h, g_explorer_w, g_saw_console, g_saw_explorer)
			Remember()
			Return 0
		}

		Void WriteLine(UInt_64 fp, Char_8 *s)
		{
			UInt_64 n = StrLen(s)
			fwrite(s, 1, n, fp)
			Return
		}

		Void WriteKV(UInt_64 fp, Char_8 *key, Char_8 *val)
		{
			WriteLine(fp, key)
			Char_8 eq[] = "="
			WriteLine(fp, eq)
			WriteLine(fp, val)
			Char_8 nl[] = "\n"
			WriteLine(fp, nl)
			Return
		}

		UInt_64 Save(Char_8 *path)
		{
			Char_8 *dest = path
			If (dest == 0)
			{
				dest = g_proj_path
			}
			If (dest[0] == 0)
				Return 1
			CopyZ(g_tmp, dest, PATH_CAP)
			If (EndsWith(g_tmp, g_dot_arctyx) == 0)
			{
				UInt_64 n = StrLen(g_tmp)
				If (n + 8 < PATH_CAP)
				{
					g_tmp[n] = 46
					g_tmp[n + 1] = 97
					g_tmp[n + 2] = 114
					g_tmp[n + 3] = 99
					g_tmp[n + 4] = 116
					g_tmp[n + 5] = 121
					g_tmp[n + 6] = 120
					g_tmp[n + 7] = 0
				}
			}
			Char_8 modeW[] = "wb"
			UInt_64 fp = fopen(g_tmp, modeW)
			If (fp == 0)
				Return 1
			WriteLine(fp, g_hdr)
			WriteLine(fp, g_ver)
			WriteKV(fp, g_kw_name, g_name)
			WriteKV(fp, g_kw_entry, g_entry)
			WriteKV(fp, g_kw_output, g_output)
			WriteKV(fp, g_kw_arch, ehs::Build::Arch())
			WriteKV(fp, g_kw_target, ehs::Build::Target())
			WriteKV(fp, g_kw_mode, ehs::Build::Mode())
			g_mode = ehs::Build::Mode()
			WriteKV(fp, g_kw_kind, ehs::Build::KindKey())
			g_kind = ehs::Build::KindKey()
			g_gui = ehs::Build::Gui()
			If (g_gui != 0)
			{
				Char_8 one[] = "1"
				WriteKV(fp, g_kw_gui, one)
			}
			If (g_folder.Len() == 0)
				WriteKV(fp, g_kw_folder, g_folder_dot)
			Else
				WriteKV(fp, g_kw_folder, g_folder)
			UInt_64 i = 0
			While (i < g_file_n)
			{
				Char_8 *rel = FileSlot(i)
				/* Never persist the manifest itself as a source file= entry. */
				If (EndsWith(rel, g_dot_arctyx) == 0)
					WriteKV(fp, g_kw_file, rel)
				++i
			}
			i = 0
			While (i < g_lib_n)
			{
				WriteKV(fp, g_kw_library, LibSlot(i))
				++i
			}
			FormatUInt(g_num, 32, g_bot_console)
			WriteKV(fp, g_kw_bot_console, g_num)
			FormatUInt(g_num, 32, g_bot_build)
			WriteKV(fp, g_kw_bot_build, g_num)
			FormatUInt(g_num, 32, g_bot_debug)
			WriteKV(fp, g_kw_bot_debug, g_num)
			FormatUInt(g_num, 32, g_bot_git)
			WriteKV(fp, g_kw_bot_git, g_num)
			FormatUInt(g_num, 32, g_bot_deps)
			WriteKV(fp, g_kw_bot_deps, g_num)
			FormatUInt(g_num, 32, g_bot_tab)
			WriteKV(fp, g_kw_bot_tab, g_num)
			Char_8 ord[16]
			ord[0] = 48 + g_bot_order[0]
			ord[1] = 44
			ord[2] = 48 + g_bot_order[1]
			ord[3] = 44
			ord[4] = 48 + g_bot_order[2]
			ord[5] = 44
			ord[6] = 48 + g_bot_order[3]
			ord[7] = 44
			ord[8] = 48 + g_bot_order[4]
			ord[9] = 0
			WriteKV(fp, g_kw_bot_order, ord)
			FormatUInt(g_num, 32, g_run_mode)
			WriteKV(fp, g_kw_run_mode, g_num)
			i = 0
			While (i < g_open_n)
			{
				WriteKV(fp, g_kw_open, OpenSlot(i))
				++i
			}
			If (g_active.Len() != 0)
				WriteKV(fp, g_kw_active, g_active)
			i = 0
			While (i < g_bp_n)
			{
				CopyZ(g_line, BpSlot(i), LINE_CAP)
				Char_8 colon[] = ":"
				AppendZ(g_line, LINE_CAP, colon)
				FormatUInt(g_num, 32, BpLine(i))
				AppendZ(g_line, LINE_CAP, g_num)
				WriteKV(fp, g_kw_bp, g_line)
				++i
			}
			fclose(fp)
			g_proj_path = g_tmp
			Dirname(g_tmp, g_abs, PATH_CAP)
			g_root = g_abs
			g_loaded = 1
			g_dirty = 0
			Remember()
			Return 0
		}

		UInt_64 WriteSeedMain(Char_8 *path)
		{
			Char_8 modeW[] = "wb"
			UInt_64 fp = fopen(path, modeW)
			If (fp == 0)
				Return 1
			WriteLine(fp, g_seed0)
			WriteLine(fp, g_seed1)
			WriteLine(fp, g_seed2)
			WriteLine(fp, g_seed3)
			fclose(fp)
			Return 0
		}

		UInt_64 ValidName(Char_8 *name)
		{
			If (name == 0)
				Return 0
			If (name[0] == 0)
				Return 0
			UInt_64 i = 0
			While (1)
			{
				UInt_64 ch = name[i]
				ch = ch & 255
				If (ch == 0)
					Break
				If (ch == 47)
					Return 0
				If (ch == 92)
					Return 0
				If (ch == 58)
					Return 0
				++i
			}
			Char_8 dot[] = "."
			Char_8 dotdot[] = ".."
			If (StrEq(name, dot) != 0)
				Return 0
			If (StrEq(name, dotdot) != 0)
				Return 0
			Return 1
		}

		/* Create parent/name/, Main.arc, name.arctyx; loads project. */
		UInt_64 Create(Char_8 *parent, Char_8 *name)
		{
			If (ValidName(name) == 0)
				Return 1
			If (Exists(parent) == 0)
				Return 1
			Join(g_tmp, PATH_CAP, parent, name)
			If (Exists(g_tmp) == 0)
			{
				If (mkdir(g_tmp, 493) != 0)
					Return 1
			}
			Clear()
			g_root = g_tmp
			g_name = name
			Join(g_abs, PATH_CAP, g_root, name)
			UInt_64 n = StrLen(g_abs)
			If (n + 8 < PATH_CAP)
			{
				g_abs[n] = 46
				g_abs[n + 1] = 97
				g_abs[n + 2] = 114
				g_abs[n + 3] = 99
				g_abs[n + 4] = 116
				g_abs[n + 5] = 121
				g_abs[n + 6] = 120
				g_abs[n + 7] = 0
			}
			g_proj_path = g_abs
			g_entry = g_main_arc
			g_output = name
			g_folder = g_folder_dot
			g_files.Clear()
			g_file_n = 0
			PushFile(g_main_arc)
			/* Seed session so ApplyProject opens Main.arc once for new projects. */
			g_opens.Clear()
			g_open_n = 0
			AddOpen(g_main_arc)
			SetActiveRel(g_main_arc)
			Join(g_abs, PATH_CAP, g_root, g_main_arc)
			If (Exists(g_abs) == 0)
			{
				If (WriteSeedMain(g_abs) != 0)
					Return 1
			}
			chdir(g_root)
			g_loaded = 1
			g_dirty = 1
			ehs::Build::SetKindAt(0)
			g_kind = ehs::Build::KindKey()
			If (Save(0) != 0)
				Return 1
			Return 0
		}

		Void Remember()
		{
			If (g_loaded == 0)
				Return
			If (g_proj_path.Len() == 0)
				Return
			If (IsAbs(g_proj_path) != 0)
				CopyZ(g_abs, g_proj_path, PATH_CAP)
			Else
			{
				getcwd(g_line, LINE_CAP)
				Join(g_abs, PATH_CAP, g_line, g_proj_path)
			}
			ehs::Setup::SetLastProject(g_abs)
			Return
		}

		UInt_64 LoadLast()
		{
			If (ehs::Setup::LastProject(g_abs, PATH_CAP) != 0)
				Return 1
			TrimLine(g_abs)
			If (g_abs[0] == 0)
				Return 1
			If (Exists(g_abs) == 0)
				Return 1
			/* Copy off g_abs — Load/Remember reuse scratch buffers. */
			CopyZ(g_line, g_abs, LINE_CAP)
			Return Load(g_line)
		}

	}
}
