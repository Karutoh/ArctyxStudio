/* First-launch Arctyx toolchain path: saved config, then a typed path or file dialog. */
#include "Libc.arc"
#include "Build.arc"
#include "Dialog.arc"

Namespace ehs
{
	Namespace Setup
	{
		Const UInt_64 PATH_CAP = 512
		Char_8 g_user[512]
		Char_8 g_tools[512]
		Char_8 g_heap[512]
		Char_8 g_tmp[512]
		Char_8 g_cfg[512]
		Char_8 g_dir[512]
		UInt_64 g_ready = 0

		Char_8 g_env_home[] = "HOME"
		Char_8 g_env_tools[] = "ARCTYX_TOOLS"
		Char_8 g_env_path[] = "PATH"
		Char_8 g_cfg_name[] = "arctyxstudio"
		Char_8 g_old_path[] = "/.config/arctyxstudio/arctyx_path"
		Char_8 g_old_last[] = "/.config/arctyxstudio/last_project"
		Char_8 g_old_win[] = "/.config/arctyxstudio/window"
		Char_8 g_k_path[] = "arctyx_path"
		Char_8 g_k_last[] = "last_project"
		Char_8 g_k_max[] = "maximized"
		Char_8 g_k_w[] = "width"
		Char_8 g_k_h[] = "height"
		Char_8 g_k_rw[] = "restore_w"
		Char_8 g_k_rh[] = "restore_h"
		Char_8 g_k_x[] = "x"
		Char_8 g_k_y[] = "y"
		Char_8 g_k_console[] = "console_h"
		Char_8 g_k_explorer[] = "explorer_w"
		Char_8 g_rel_tool[] = "toolchain"
		Char_8 g_rel_arctyx[] = "Arctyx"
		Char_8 g_rel_arctyx_l[] = "arctyx"
		Char_8 g_rel_dbg[] = "cmake-build-debug"
		Char_8 g_rel_rel[] = "cmake-build-release"
		Char_8 g_rel_build[] = "build"
		Const UInt_64 KEY_MAX = 16
		Const UInt_64 KEY_CAP = 32
		Const UInt_64 VAL_CAP = 512
		Char_8 g_keys[512]
		Char_8 g_vals[8192]
		UInt_64 g_key_n = 0
		Char_8 g_line[512]
		Char_8 g_pathbuf[4096]
		Char_8 g_tools_unix[] = "ArctyxTools"
		Char_8 g_tools_win[] = "ArctyxTools.exe"
		Char_8 g_build_unix[] = "build/ArctyxTools"
		Char_8 g_build_win[] = "build/ArctyxTools.exe"
		Char_8 g_std[] = "std"
		Char_8 g_heap_name[] = "Heap"
		Char_8 g_heap_std[] = "std/Heap"
		Char_8 g_probe[512]
		Char_8 g_hf_base[] = "Heap.arc"
		Char_8 g_hf_win[] = "Heap_Windows.arc"
		Char_8 g_hf_linux[] = "Heap_Linux.arc"
		Char_8 g_hf_mac[] = "Heap_MacOS.arc"
		Char_8 g_hf_x64[] = "Heap_X64.arc"
		Char_8 g_hf_a64[] = "Heap_AARCH64.arc"
		Char_8 g_hf_x64_linux[] = "Heap_X64_Linux.arc"
		Char_8 g_hf_x64_win[] = "Heap_X64_Windows.arc"
		Char_8 g_hf_x64_mac[] = "Heap_X64_MacOS.arc"
		Char_8 g_hf_a64_linux[] = "Heap_AARCH64_Linux.arc"
		Char_8 g_hf_a64_win[] = "Heap_AARCH64_Windows.arc"
		Char_8 g_hf_a64_mac[] = "Heap_AARCH64_MacOS.arc"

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

		Void AppendZ(Char_8 *dst, UInt_64 cap, Char_8 *suf)
		{
			UInt_64 n = StrLen(dst)
			UInt_64 i = 0
			While (n + 1 < cap)
			{
				UInt_64 ch = suf[i]
				ch = ch & 255
				dst[n] = ch
				if (ch == 0)
					Return
				++n
				++i
			}
			dst[cap - 1] = 0
			Return
		}

		UInt_64 Exists(Char_8 *path)
		{
			if (path == 0)
				Return 0
			if (path[0] == 0)
				Return 0
			if (access(path, ehs::Libc::F_OK) == 0)
				Return 1
			Return 0
		}

		UInt_64 IsSep(UInt_64 ch)
		{
			if (ch == 47)
				Return 1
			if (ch == 92)
				Return 1
			Return 0
		}

		Void TrimPath(Char_8 *path)
		{
			UInt_64 n = StrLen(path)
			While (n != 0)
			{
				UInt_64 ch = path[n - 1]
				ch = ch & 255
				if (ch == 10)
				{
					--n
					path[n] = 0
				}
				elif (ch == 13)
				{
					--n
					path[n] = 0
				}
				elif (ch == 32)
				{
					--n
					path[n] = 0
				}
				elif (IsSep(ch) != 0)
				{
					if (n == 1)
						Return
					--n
					path[n] = 0
				}
				else
					Break
			}
			n = StrLen(path)
			if (n >= 2)
			{
				UInt_64 a = path[0]
				a = a & 255
				UInt_64 b = path[n - 1]
				b = b & 255
				if (a == 34)
				{
					if (b == 34)
					{
						UInt_64 i = 0
						While (i + 1 < n - 1)
						{
							path[i] = path[i + 1]
							++i
						}
						path[n - 2] = 0
					}
				}
			}
			Return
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
				if (IsSep(ch) != 0)
				{
					if (i == 0)
					{
						out[1] = 0
						Return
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
			CopyZ(out, root, cap)
			UInt_64 n = StrLen(out)
			if (n != 0)
			{
				UInt_64 last = out[n - 1]
				last = last & 255
				if (IsSep(last) == 0)
				{
					if (n + 1 < cap)
					{
						out[n] = 47
						out[n + 1] = 0
					}
				}
			}
			AppendZ(out, cap, rel)
			Return
		}

		UInt_64 EndsWith(Char_8 *path, Char_8 *suf)
		{
			UInt_64 n = StrLen(path)
			UInt_64 m = StrLen(suf)
			if (m == 0)
				Return 1
			if (n < m)
				Return 0
			UInt_64 i = 0
			While (i < m)
			{
				UInt_64 a = path[n - m + i]
				a = a & 255
				UInt_64 b = suf[i]
				b = b & 255
				if (a != b)
					Return 0
				++i
			}
			Return 1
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
				if (ca != cb)
					Return 0
				if (ca == 0)
					Return 1
				++i
			}
			Return 0
		}

		UInt_64 ParseUInt(Char_8 *s)
		{
			UInt_64 v = 0
			UInt_64 i = 0
			While (i < 20)
			{
				UInt_64 ch = s[i]
				ch = ch & 255
				if (ch < 48)
					Break
				if (ch > 57)
					Break
				v = v * 10
				v = v + (ch - 48)
				++i
			}
			Return v
		}

		Void FormatUInt(Char_8 *out, UInt_64 cap, UInt_64 v)
		{
			if (cap == 0)
				Return
			if (cap == 1)
			{
				out[0] = 0
				Return
			}
			if (v == 0)
			{
				out[0] = 48
				out[1] = 0
				Return
			}
			Char_8 tmp[24]
			UInt_64 n = 0
			While (v != 0)
			{
				if (n >= 24)
					Break
				tmp[n] = (v % 10) + 48
				v = v / 10
				++n
			}
			UInt_64 i = 0
			While (i < n)
			{
				if (i + 1 >= cap)
					Break
				out[i] = tmp[n - 1 - i]
				++i
			}
			out[i] = 0
			Return
		}

		Char_8 *KeySlot(UInt_64 i)
		{
			Char_8 *base = g_keys
			Return base + i * KEY_CAP
		}

		Char_8 *ValSlot(UInt_64 i)
		{
			Char_8 *base = g_vals
			Return base + i * VAL_CAP
		}

		UInt_64 FindKey(Char_8 *key)
		{
			UInt_64 i = 0
			While (i < g_key_n)
			{
				if (StrEq(KeySlot(i), key) != 0)
					Return i
				++i
			}
			Return KEY_MAX
		}

		Void SetKey(Char_8 *key, Char_8 *val)
		{
			UInt_64 i = FindKey(key)
			if (i == KEY_MAX)
			{
				if (g_key_n >= KEY_MAX)
					Return
				i = g_key_n
				++g_key_n
				CopyZ(KeySlot(i), key, KEY_CAP)
			}
			CopyZ(ValSlot(i), val, VAL_CAP)
			Return
		}

		UInt_64 GetKey(Char_8 *key, Char_8 *out, UInt_64 cap)
		{
			out[0] = 0
			UInt_64 i = FindKey(key)
			if (i == KEY_MAX)
				Return 1
			CopyZ(out, ValSlot(i), cap)
			Return 0
		}

		Void SetKeyU64(Char_8 *key, UInt_64 v)
		{
			Char_8 num[32]
			FormatUInt(num, 32, v)
			SetKey(key, num)
			Return
		}

		UInt_64 GetKeyU64(Char_8 *key, UInt_64 def)
		{
			Char_8 num[32]
			if (GetKey(key, num, 32) != 0)
				Return def
			if (num[0] == 0)
				Return def
			Return ParseUInt(num)
		}

		UInt_64 HasKey(Char_8 *key)
		{
			if (FindKey(key) == KEY_MAX)
				Return 0
			Return 1
		}

		Void TrimLine(Char_8 *s)
		{
			UInt_64 n = StrLen(s)
			While (n != 0)
			{
				UInt_64 ch = s[n - 1]
				ch = ch & 255
				if (ch == 10)
				{
					--n
					s[n] = 0
				}
				elif (ch == 13)
				{
					--n
					s[n] = 0
				}
				elif (ch == 32)
				{
					--n
					s[n] = 0
				}
				else
					Break
			}
			Return
		}

		UInt_64 LooksLikeTools(Char_8 *path)
		{
			if (EndsWith(path, g_tools_win) != 0)
				Return 1
			if (EndsWith(path, g_tools_unix) != 0)
				Return 1
			Return 0
		}

		UInt_64 FindToolsInDir(Char_8 *dir, Char_8 *out, UInt_64 cap)
		{
			Join(g_tmp, PATH_CAP, dir, g_tools_win)
			if (Exists(g_tmp) != 0)
			{
				CopyZ(out, g_tmp, cap)
				Return 1
			}
			Join(g_tmp, PATH_CAP, dir, g_tools_unix)
			if (Exists(g_tmp) != 0)
			{
				CopyZ(out, g_tmp, cap)
				Return 1
			}
			Join(g_tmp, PATH_CAP, dir, g_build_win)
			if (Exists(g_tmp) != 0)
			{
				CopyZ(out, g_tmp, cap)
				Return 1
			}
			Join(g_tmp, PATH_CAP, dir, g_build_unix)
			if (Exists(g_tmp) != 0)
			{
				CopyZ(out, g_tmp, cap)
				Return 1
			}
			Return 0
		}

		UInt_64 HeapFilePresent(Char_8 *dir, Char_8 *name)
		{
			Join(g_probe, PATH_CAP, dir, name)
			Return Exists(g_probe)
		}

		UInt_64 HeapPresent(Char_8 *dir)
		{
			if (HeapFilePresent(dir, g_hf_base) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_win) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_linux) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_mac) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_x64) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_a64) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_x64_linux) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_x64_win) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_x64_mac) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_a64_linux) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_a64_win) != 0)
				Return 1
			if (HeapFilePresent(dir, g_hf_a64_mac) != 0)
				Return 1
			Return 0
		}

		UInt_64 HeapPresentStd(Char_8 *dir)
		{
			Join(g_probe, PATH_CAP, dir, g_std)
			if (Exists(g_probe) == 0)
				Return 0
			Return HeapPresent(g_probe)
		}

		UInt_64 FindHeapNear(Char_8 *tools, Char_8 *out, UInt_64 cap)
		{
			Dirname(tools, g_tmp, PATH_CAP)
			if (HeapPresent(g_tmp) != 0)
			{
				Join(out, cap, g_tmp, g_heap_name)
				Return 1
			}
			if (HeapPresentStd(g_tmp) != 0)
			{
				Join(out, cap, g_tmp, g_heap_std)
				Return 1
			}
			Dirname(g_tmp, g_dir, PATH_CAP)
			if (HeapPresent(g_dir) != 0)
			{
				Join(out, cap, g_dir, g_heap_name)
				Return 1
			}
			if (HeapPresentStd(g_dir) != 0)
			{
				Join(out, cap, g_dir, g_heap_std)
				Return 1
			}
			Return 0
		}

		UInt_64 Resolve(Char_8 *path)
		{
			g_tools[0] = 0
			g_heap[0] = 0
			if (path == 0)
				Return 1
			CopyZ(g_cfg, path, PATH_CAP)
			TrimPath(g_cfg)
			if (g_cfg[0] == 0)
				Return 1
			if (FindToolsInDir(g_cfg, g_tools, PATH_CAP) == 0)
			{
				if (Exists(g_cfg) == 0)
					Return 1
				if (LooksLikeTools(g_cfg) == 0)
					Return 1
				CopyZ(g_tools, g_cfg, PATH_CAP)
			}
			if (FindHeapNear(g_tools, g_heap, PATH_CAP) == 0)
				Return 1
			CopyZ(g_user, g_cfg, PATH_CAP)
			Return 0
		}

		Void ConfigPath(Char_8 *out, UInt_64 cap)
		{
			out[0] = 0
			if (ExePath(g_probe, PATH_CAP) == 0)
				Return
			Dirname(g_probe, g_dir, PATH_CAP)
			if (g_dir[0] == 0)
				Return
			Join(out, cap, g_dir, g_cfg_name)
			Return
		}

		UInt_64 LoadStudioSaved()
		{
			ConfigPath(g_cfg, PATH_CAP)
			if (g_cfg[0] == 0)
				Return 1
			if (LoadFile(g_cfg) != 0)
				Return 1
			g_user[0] = 0
			GetKey(g_k_path, g_user, PATH_CAP)
			if (g_user[0] != 0)
			{
				if (Resolve(g_user) == 0)
					Return 0
			}
			Dirname(g_cfg, g_dir, PATH_CAP)
			if (Resolve(g_dir) == 0)
				Return 0
			g_key_n = 0
			Return 1
		}

		Void DeleteMigratedToolsCfg()
		{
			if (g_tools[0] == 0)
				Return
			Dirname(g_tools, g_dir, PATH_CAP)
			if (g_dir[0] == 0)
				Return
			Join(g_tmp, PATH_CAP, g_dir, g_cfg_name)
			ConfigPath(g_cfg, PATH_CAP)
			if (g_cfg[0] == 0)
				Return
			if (StrEq(g_tmp, g_cfg) != 0)
				Return
			if (Exists(g_tmp) != 0)
				unlink(g_tmp)
			Return
		}

		Void HomeJoin(Char_8 *out, UInt_64 cap, Char_8 *rel)
		{
			out[0] = 0
			if (GetEnv(g_env_home, g_dir, PATH_CAP) == 0)
				Return
			Join(out, cap, g_dir, rel)
			Return
		}

		UInt_64 LoadFile(Char_8 *path)
		{
			if (Exists(path) == 0)
				Return 1
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(path, modeR)
			if (fp == 0)
				Return 1
			g_key_n = 0
			While (fgets(g_line, 512, fp) != 0)
			{
				TrimLine(g_line)
				if (g_line[0] == 0)
					Continue
				UInt_64 c0 = g_line[0]
				c0 = c0 & 255
				if (c0 == 35)
					Continue
				UInt_64 i = 0
				UInt_64 eq = 0
				UInt_64 found = 0
				While (g_line[i] != 0)
				{
					UInt_64 ch = g_line[i]
					ch = ch & 255
					if (ch == 61)
					{
						eq = i
						found = 1
						Break
					}
					++i
				}
				if (found == 0)
					Continue
				g_line[eq] = 0
				SetKey(g_line, g_line + eq + 1)
			}
			fclose(fp)
			Return 0
		}

		UInt_64 ReadOldLine(Char_8 *rel, Char_8 *out, UInt_64 cap)
		{
			out[0] = 0
			HomeJoin(g_cfg, PATH_CAP, rel)
			if (g_cfg[0] == 0)
				Return 1
			if (Exists(g_cfg) == 0)
				Return 1
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(g_cfg, modeR)
			if (fp == 0)
				Return 1
			fgets(out, cap, fp)
			fclose(fp)
			TrimPath(out)
			if (out[0] == 0)
				Return 1
			Return 0
		}

		Void MigrateOldSession()
		{
			if (HasKey(g_k_last) == 0)
			{
				if (ReadOldLine(g_old_last, g_user, PATH_CAP) == 0)
					SetKey(g_k_last, g_user)
			}
			if (HasKey(g_k_w) != 0)
				Return
			HomeJoin(g_cfg, PATH_CAP, g_old_win)
			if (g_cfg[0] == 0)
				Return
			if (Exists(g_cfg) == 0)
				Return
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(g_cfg, modeR)
			if (fp == 0)
				Return
			While (fgets(g_line, 512, fp) != 0)
			{
				TrimLine(g_line)
				UInt_64 i = 0
				UInt_64 eq = 0
				UInt_64 found = 0
				While (g_line[i] != 0)
				{
					UInt_64 ch = g_line[i]
					ch = ch & 255
					if (ch == 61)
					{
						eq = i
						found = 1
						Break
					}
					++i
				}
				if (found == 0)
					Continue
				g_line[eq] = 0
				SetKey(g_line, g_line + eq + 1)
			}
			fclose(fp)
			Return
		}

		Void DeleteOld()
		{
			HomeJoin(g_cfg, PATH_CAP, g_old_path)
			if (g_cfg[0] != 0)
				unlink(g_cfg)
			HomeJoin(g_cfg, PATH_CAP, g_old_last)
			if (g_cfg[0] != 0)
				unlink(g_cfg)
			HomeJoin(g_cfg, PATH_CAP, g_old_win)
			if (g_cfg[0] != 0)
				unlink(g_cfg)
			Return
		}

		UInt_64 LoadSavedFromDir(Char_8 *dir)
		{
			if (dir == 0)
				Return 1
			if (dir[0] == 0)
				Return 1
			Join(g_cfg, PATH_CAP, dir, g_cfg_name)
			if (LoadFile(g_cfg) != 0)
				Return 1
			g_user[0] = 0
			GetKey(g_k_path, g_user, PATH_CAP)
			if (g_user[0] != 0)
			{
				if (Resolve(g_user) == 0)
					Return 0
			}
			if (Resolve(dir) == 0)
				Return 0
			g_key_n = 0
			Return 1
		}

		UInt_64 TryJoinDir(Char_8 *root, Char_8 *rel)
		{
			if (root == 0)
				Return 1
			if (root[0] == 0)
				Return 1
			Join(g_probe, PATH_CAP, root, rel)
			Return LoadSavedFromDir(g_probe)
		}

		UInt_64 LoadSavedFromPathEnv()
		{
			if (GetEnv(g_env_path, g_pathbuf, 4096) == 0)
				Return 1
			UInt_64 sep = 58
			UInt_64 i = 0
			UInt_64 sawSemi = 0
			While (g_pathbuf[i] != 0)
			{
				UInt_64 ch = g_pathbuf[i]
				ch = ch & 255
				if (ch == 59)
					sawSemi = 1
				++i
			}
			if (sawSemi != 0)
				sep = 59
			elif (g_pathbuf[1] != 0)
			{
				UInt_64 c1 = g_pathbuf[1]
				c1 = c1 & 255
				if (c1 == 58)
					sep = 59
			}
			i = 0
			UInt_64 start = 0
			While (1)
			{
				UInt_64 ch2 = g_pathbuf[i]
				ch2 = ch2 & 255
				if (ch2 == 0)
				{
					if (i > start)
					{
						CopyZ(g_dir, g_pathbuf + start, PATH_CAP)
						if (LoadSavedFromDir(g_dir) == 0)
							Return 0
					}
					Return 1
				}
				if (ch2 == sep)
				{
					g_pathbuf[i] = 0
					if (i > start)
					{
						CopyZ(g_dir, g_pathbuf + start, PATH_CAP)
						if (LoadSavedFromDir(g_dir) == 0)
							Return 0
					}
					start = i + 1
				}
				++i
			}
			Return 1
		}

		UInt_64 LoadSaved()
		{
			g_key_n = 0
			if (LoadStudioSaved() == 0)
				Return 0
			if (getcwd(g_dir, PATH_CAP) != 0)
			{
				if (LoadSavedFromDir(g_dir) == 0)
					Return 0
				if (TryJoinDir(g_dir, g_rel_tool) == 0)
					Return 0
			}
			if (ExePath(g_probe, PATH_CAP) != 0)
			{
				Dirname(g_probe, g_dir, PATH_CAP)
				if (LoadSavedFromDir(g_dir) == 0)
					Return 0
				if (TryJoinDir(g_dir, g_rel_tool) == 0)
					Return 0
				Dirname(g_dir, g_tmp, PATH_CAP)
				Join(g_probe, PATH_CAP, g_tmp, g_rel_arctyx)
				if (LoadSavedFromDir(g_probe) == 0)
					Return 0
				if (TryJoinDir(g_probe, g_rel_dbg) == 0)
					Return 0
				if (TryJoinDir(g_probe, g_rel_rel) == 0)
					Return 0
				if (TryJoinDir(g_probe, g_rel_build) == 0)
					Return 0
			}
			if (GetEnv(g_env_home, g_dir, PATH_CAP) != 0)
			{
				if (TryJoinDir(g_dir, g_rel_arctyx_l) == 0)
					Return 0
				if (TryJoinDir(g_dir, g_rel_arctyx) == 0)
					Return 0
			}
			if (LoadSavedFromPathEnv() == 0)
				Return 0
			if (ReadOldLine(g_old_path, g_user, PATH_CAP) != 0)
				Return 1
			if (Resolve(g_user) != 0)
				Return 1
			MigrateOldSession()
			Return 0
		}

		Void Save()
		{
			if (g_tools[0] == 0)
				Return
			SetKey(g_k_path, g_tools)
			ConfigPath(g_cfg, PATH_CAP)
			if (g_cfg[0] == 0)
				Return
			Char_8 modeW[] = "w"
			UInt_64 fp = fopen(g_cfg, modeW)
			if (fp == 0)
				Return
			UInt_64 i = 0
			Char_8 eq[] = "="
			Char_8 nl[] = "\n"
			While (i < g_key_n)
			{
				fwrite(KeySlot(i), 1, StrLen(KeySlot(i)), fp)
				fwrite(eq, 1, 1, fp)
				fwrite(ValSlot(i), 1, StrLen(ValSlot(i)), fp)
				fwrite(nl, 1, 1, fp)
				++i
			}
			fclose(fp)
			DeleteOld()
			DeleteMigratedToolsCfg()
			Return
		}

		UInt_64 LastProject(Char_8 *out, UInt_64 cap)
		{
			Return GetKey(g_k_last, out, cap)
		}

		Void SetLastProject(Char_8 *path)
		{
			if (path == 0)
				Return
			if (path[0] == 0)
				Return
			SetKey(g_k_last, path)
			Save()
			Return
		}

		UInt_64 HasWindow()
		{
			Return HasKey(g_k_w)
		}

		UInt_64 WindowMaximized()
		{
			Return GetKeyU64(g_k_max, 0)
		}

		UInt_64 WindowWidth()
		{
			Return GetKeyU64(g_k_w, 960)
		}

		UInt_64 WindowHeight()
		{
			Return GetKeyU64(g_k_h, 600)
		}

		UInt_64 WindowRestoreW()
		{
			Return GetKeyU64(g_k_rw, 960)
		}

		UInt_64 WindowRestoreH()
		{
			Return GetKeyU64(g_k_rh, 600)
		}

		UInt_64 WindowX()
		{
			Return GetKeyU64(g_k_x, 0)
		}

		UInt_64 WindowY()
		{
			Return GetKeyU64(g_k_y, 0)
		}

		Void SetWindow(UInt_64 maximized, UInt_64 w, UInt_64 h, UInt_64 rw, UInt_64 rh, UInt_64 x, UInt_64 y)
		{
			SetKeyU64(g_k_max, maximized)
			SetKeyU64(g_k_w, w)
			SetKeyU64(g_k_h, h)
			SetKeyU64(g_k_rw, rw)
			SetKeyU64(g_k_rh, rh)
			SetKeyU64(g_k_x, x)
			SetKeyU64(g_k_y, y)
			Save()
			Return
		}

		UInt_64 ConsoleH()
		{
			Return GetKeyU64(g_k_console, 140)
		}

		UInt_64 ExplorerW()
		{
			Return GetKeyU64(g_k_explorer, 220)
		}

		Void SetPanelSizes(UInt_64 consoleH, UInt_64 explorerW)
		{
			if (consoleH == 0)
				consoleH = 140
			if (explorerW == 0)
				explorerW = 220
			SetKeyU64(g_k_console, consoleH)
			SetKeyU64(g_k_explorer, explorerW)
			Save()
			Return
		}

		Void AdoptPanelSizes(UInt_64 consoleH, UInt_64 explorerW, UInt_64 haveConsole, UInt_64 haveExplorer)
		{
			UInt_64 changed = 0
			if (haveConsole != 0)
			{
				if (HasKey(g_k_console) == 0)
				{
					if (consoleH == 0)
						consoleH = 140
					SetKeyU64(g_k_console, consoleH)
					changed = 1
				}
			}
			if (haveExplorer != 0)
			{
				if (HasKey(g_k_explorer) == 0)
				{
					if (explorerW == 0)
						explorerW = 220
					SetKeyU64(g_k_explorer, explorerW)
					changed = 1
				}
			}
			if (changed != 0)
				Save()
			Return
		}

		UInt_64 Prompt()
		{
			Char_8 typed[512]
			UInt_64 tries = 0
			While (tries < 8)
			{
				typed[0] = 0
				UInt_64 rc = ehs::Dialog::AskArctyxPath(typed, 512)
				if (rc != 0)
				{
					typed[0] = 0
					rc = ehs::Dialog::PickArctyxTools(typed, 512)
					if (rc != 0)
						Return 1
				}
				elif (typed[0] == 0)
				{
					rc = ehs::Dialog::PickArctyxTools(typed, 512)
					if (rc != 0)
						Return 1
				}
				if (Resolve(typed) == 0)
				{
					Save()
					Return 0
				}
				ehs::Dialog::TellBadArctyxPath()
				++tries
			}
			Return 1
		}

		UInt_64 Ensure()
		{
			ehs::Build::Ensure()
			if (g_ready != 0)
			{
				ehs::Build::LockPaths(g_tools, g_heap)
				Return 0
			}
			Char_8 envTools[512]
			if (GetEnv(g_env_tools, envTools, 512) != 0)
			{
				if (Resolve(envTools) == 0)
				{
					if (LoadStudioSaved() != 0)
					{
						Dirname(g_tools, g_dir, PATH_CAP)
						if (LoadSavedFromDir(g_dir) != 0)
						{
							g_key_n = 0
							MigrateOldSession()
						}
					}
					Resolve(envTools)
					Save()
					ehs::Build::LockPaths(g_tools, g_heap)
					g_ready = 1
					Return 0
				}
			}
			if (LoadSaved() == 0)
			{
				Save()
				ehs::Build::LockPaths(g_tools, g_heap)
				g_ready = 1
				Return 0
			}
			if (Prompt() != 0)
				Return 1
			MigrateOldSession()
			Save()
			ehs::Build::LockPaths(g_tools, g_heap)
			g_ready = 1
			Return 0
		}

		UInt_64 Change()
		{
			Char_8 oldCfg[512]
			ConfigPath(oldCfg, 512)
			if (Prompt() != 0)
				Return 1
			ConfigPath(g_cfg, PATH_CAP)
			if (oldCfg[0] != 0)
			{
				if (StrEq(oldCfg, g_cfg) == 0)
					unlink(oldCfg)
			}
			ehs::Build::LockPaths(g_tools, g_heap)
			g_ready = 1
			Return 0
		}
	}
}
