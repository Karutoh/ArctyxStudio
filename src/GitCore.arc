		Const UInt_64 FILE_MAX = 128
		Const UInt_64 PATH_CAP = 256
		Const UInt_64 OUT_CAP = 65536
		Const UInt_64 DIFF_CAP = 16384
		Const UInt_64 MSG_CAP = 256

		Str_8 g_root
		Str_8 g_branch
		Str_8 g_note
		Char_8 g_msg[256]
		Char_8 g_diff[16384]
		Vector<Str_8> g_paths
		Char_8 g_xy[384]
		Str_8 g_git_bin("git")
		Char_8 g_path_tmp[256]
		Char_8 g_cmd[1024]
		Char_8 g_arg[512]
		UInt_64 g_file_n = 0
		UInt_64 g_sel = 0
		UInt_64 g_is_repo = 0
		UInt_64 g_ready = 0
		UInt_64 g_msg_len = 0
		UInt_64 g_msg_cur = 0
		UInt_64 g_msg_focus = 0
		UInt_64 g_msg_commit = 0
		UInt_64 g_last_rc = 0
		UInt_64 g_out = 0
		UInt_64 g_out_n = 0

		Char_8 g_git_name[] = "git"
		Char_8 g_dash_c[] = "-C"
		Char_8 g_rev_parse[] = "rev-parse"
		Char_8 g_show_top[] = "--show-toplevel"
		Char_8 g_branch_cmd[] = "branch"
		Char_8 g_show_cur[] = "--show-current"
		Char_8 g_status[] = "status"
		Char_8 g_porcelain[] = "--porcelain=v1"
		Char_8 g_untracked[] = "--untracked-files=all"
		Char_8 g_diff_cmd[] = "diff"
		Char_8 g_no_index[] = "--no-index"
		Char_8 g_cached[] = "--cached"
		Char_8 g_no_color[] = "--no-color"
		Char_8 g_add[] = "add"
		Char_8 g_restore[] = "restore"
		Char_8 g_staged[] = "--staged"
		Char_8 g_dashdash[] = "--"
		Char_8 g_commit[] = "commit"
		Char_8 g_dash_m[] = "-m"
		Char_8 g_pull[] = "pull"
		Char_8 g_push[] = "push"
		Char_8 g_init[] = "init"
		Char_8 g_dot[] = "."
		Char_8 g_note_ready[] = "Ready"
		Char_8 g_note_norepo[] = "No git repository for this project"
		Char_8 g_note_nogit[] = "git was not found on PATH"
		Char_8 g_note_clean[] = "Working tree clean"
		Char_8 g_note_needmsg[] = "Enter a commit message"
		Char_8 g_note_nofile[] = "Select a file first"
		Char_8 g_empty_diff[] = "(no diff)"

		Void CopyZ(Char_8 *dst, Char_8 *src, UInt_64 cap)
		{
			UInt_64 i = 0
			If (dst == 0)
				Return
			If (src == 0)
			{
				dst[0] = 0
				Return
			}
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
			If (s == 0)
				Return 0
			While (n < 4096)
			{
				UInt_64 ch = s[n]
				ch = ch & 255
				If (ch == 0)
					Return n
				++n
			}
			Return n
		}

		Void SetNote(Char_8 *s)
		{
			If (s == 0)
			{
				g_note = ""
				Return
			}
			g_note = s
			Return
		}

		Char_8 *PathSlot(UInt_64 i)
		{
			If (i >= g_paths.Size())
			{
				g_path_tmp[0] = 0
				Return g_path_tmp
			}
			Str_8 *slots = g_paths
			Char_8 *p = slots[i]
			Return p
		}

		Char_8 *XySlot(UInt_64 i)
		{
			Char_8 *base = g_xy
			Return base + i * 3
		}

		Void ClearFiles()
		{
			g_paths.Clear()
			g_file_n = 0
			g_sel = 0
			Return
		}

		Void TrimOut()
		{
			If (g_out == 0)
				Return
			Char_8 *p = (Char_8 *)g_out
			While (g_out_n != 0)
			{
				UInt_64 ch = p[g_out_n - 1]
				ch = ch & 255
				If (ch == 10 || ch == 13 || ch == 32)
				{
					g_out_n = g_out_n - 1
					p[g_out_n] = 0
				}
				Else
					Break
			}
			Return
		}

		UInt_64 EnsureOut()
		{
			If (g_out != 0)
				Return 0
			g_out = ehs::Libc::Malloc(OUT_CAP)
			If (g_out == 0)
				Return 1
			Return 0
		}

		Void AppendOut(Char_8 *src, UInt_64 n)
		{
			If (g_out == 0)
				Return
			Char_8 *p = (Char_8 *)g_out
			UInt_64 i = 0
			While (i < n)
			{
				If (g_out_n + 1 >= OUT_CAP)
					Break
				UInt_64 ch = src[i]
				ch = ch & 255
				If (ch == 13)
				{
					++i
					Continue
				}
				p[g_out_n] = ch
				g_out_n = g_out_n + 1
				++i
			}
			p[g_out_n] = 0
			Return
		}

		UInt_64 GitBin()
		{
			If (g_git_bin.Len() != 0)
				Return 0
			g_git_bin = g_git_name
			Return 0
		}

