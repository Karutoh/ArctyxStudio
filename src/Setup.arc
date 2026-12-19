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
		Char_8 g_cfg_dir1[] = "/.config"
		Char_8 g_cfg_dir2[] = "/.config/arctyxstudio"
		Char_8 g_cfg_file[] = "/.config/arctyxstudio/arctyx_path"
		Char_8 g_tools_unix[] = "ArctyxTools"
		Char_8 g_tools_win[] = "ArctyxTools.exe"
		Char_8 g_build_unix[] = "build/ArctyxTools"
		Char_8 g_build_win[] = "build/ArctyxTools.exe"
		Char_8 g_std[] = "std"
		Char_8 g_heap_name[] = "std/Heap"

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
			if (access(path, Libc.F_OK) == 0)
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

		UInt_64 FindHeapNear(Char_8 *tools, Char_8 *out, UInt_64 cap)
		{
			Dirname(tools, g_tmp, PATH_CAP)
			Join(out, cap, g_tmp, g_std)
			if (Exists(out) != 0)
			{
				Join(out, cap, g_tmp, g_heap_name)
				Return 1
			}
			Dirname(g_tmp, g_dir, PATH_CAP)
			Join(out, cap, g_dir, g_std)
			if (Exists(out) != 0)
			{
				Join(out, cap, g_dir, g_heap_name)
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
			Char_8 *home = getenv(g_env_home)
			if (home == 0)
				Return
			if (home[0] == 0)
				Return
			CopyZ(out, home, cap)
			AppendZ(out, cap, g_cfg_file)
			Return
		}

		UInt_64 LoadSaved()
		{
			ConfigPath(g_cfg, PATH_CAP)
			if (g_cfg[0] == 0)
				Return 1
			if (Exists(g_cfg) == 0)
				Return 1
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(g_cfg, modeR)
			if (fp == 0)
				Return 1
			g_user[0] = 0
			fgets(g_user, PATH_CAP, fp)
			fclose(fp)
			TrimPath(g_user)
			if (g_user[0] == 0)
				Return 1
			Return Resolve(g_user)
		}

		Void Save()
		{
			Char_8 *home = getenv(g_env_home)
			if (home == 0)
				Return
			if (home[0] == 0)
				Return
			CopyZ(g_tmp, home, PATH_CAP)
			AppendZ(g_tmp, PATH_CAP, g_cfg_dir1)
			mkdir(g_tmp, 493)
			CopyZ(g_tmp, home, PATH_CAP)
			AppendZ(g_tmp, PATH_CAP, g_cfg_dir2)
			mkdir(g_tmp, 493)
			ConfigPath(g_cfg, PATH_CAP)
			Char_8 modeW[] = "w"
			UInt_64 fp = fopen(g_cfg, modeW)
			if (fp == 0)
				Return
			fwrite(g_user, 1, StrLen(g_user), fp)
			Char_8 nl[] = "\n"
			fwrite(nl, 1, 1, fp)
			fclose(fp)
			Return
		}

		UInt_64 Prompt()
		{
			Char_8 typed[512]
			UInt_64 tries = 0
			While (tries < 8)
			{
				typed[0] = 0
				UInt_64 rc = Dialog.AskArctyxPath(typed, 512)
				if (rc != 0)
				{
					typed[0] = 0
					rc = Dialog.PickArctyxTools(typed, 512)
					if (rc != 0)
						Return 1
				}
				elif (typed[0] == 0)
				{
					rc = Dialog.PickArctyxTools(typed, 512)
					if (rc != 0)
						Return 1
				}
				if (Resolve(typed) == 0)
				{
					Save()
					Return 0
				}
				Dialog.TellBadArctyxPath()
				++tries
			}
			Return 1
		}

		UInt_64 Ensure()
		{
			Build.Ensure()
			if (g_ready != 0)
			{
				Build.LockPaths(g_tools, g_heap)
				Return 0
			}
			if (LoadSaved() == 0)
			{
				Build.LockPaths(g_tools, g_heap)
				g_ready = 1
				Return 0
			}
			Char_8 *env = getenv(g_env_tools)
			if (env != 0)
			{
				if (Resolve(env) == 0)
				{
					Build.LockPaths(g_tools, g_heap)
					g_ready = 1
					Return 0
				}
			}
			if (Prompt() != 0)
				Return 1
			Build.LockPaths(g_tools, g_heap)
			g_ready = 1
			Return 0
		}

		UInt_64 Change()
		{
			if (Prompt() != 0)
				Return 1
			Build.LockPaths(g_tools, g_heap)
			g_ready = 1
			Return 0
		}
	}
}
