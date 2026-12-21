		Void StripWarnings()
		{
			if (g_out == 0)
				Return
			Char_8 *p = (Char_8 *)g_out
			UInt_64 rd = 0
			UInt_64 wr = 0
			While (rd < g_out_n)
			{
				UInt_64 line0 = rd
				While (rd < g_out_n)
				{
					UInt_64 ch = p[rd]
					ch = ch & 255
					if (ch == 10)
						Break
					++rd
				}
				UInt_64 line1 = rd
				if (rd < g_out_n)
					rd = rd + 1
				UInt_64 skip = 0
				if (line1 >= line0 + 8)
				{
					UInt_64 c0 = p[line0]
					UInt_64 c1 = p[line0 + 1]
					UInt_64 c2 = p[line0 + 2]
					UInt_64 c3 = p[line0 + 3]
					UInt_64 c4 = p[line0 + 4]
					UInt_64 c5 = p[line0 + 5]
					UInt_64 c6 = p[line0 + 6]
					UInt_64 c7 = p[line0 + 7]
					c0 = c0 & 255
					c1 = c1 & 255
					c2 = c2 & 255
					c3 = c3 & 255
					c4 = c4 & 255
					c5 = c5 & 255
					c6 = c6 & 255
					c7 = c7 & 255
					if (c0 == 119)
					{
						if (c1 == 97)
						{
							if (c2 == 114)
							{
								if (c3 == 110)
								{
									if (c4 == 105)
									{
										if (c5 == 110)
										{
											if (c6 == 103)
											{
												if (c7 == 58)
													skip = 1
											}
										}
									}
								}
							}
						}
					}
				}
				if (skip == 0)
				{
					UInt_64 i = line0
					While (i < line1)
					{
						p[wr] = p[i]
						wr = wr + 1
						++i
					}
					if (line1 < g_out_n || rd <= g_out_n)
					{
						if (rd != line1)
						{
							p[wr] = 10
							wr = wr + 1
						}
					}
				}
			}
			g_out_n = wr
			p[wr] = 0
			Return
		}

		UInt_64 RunGit1(Char_8 *a1)
		{
			UInt_64 argv = ehs::Libc::Malloc(64)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			a[0] = g_git_bin
			a[1] = a1
			a[2] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			Return rc
		}

		UInt_64 RunGitRepo(Char_8 *a1, Char_8 *a2, Char_8 *a3, Char_8 *a4)
		{
			UInt_64 argv = ehs::Libc::Malloc(80)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			a[0] = g_git_bin
			a[1] = g_dash_c
			a[2] = g_root
			UInt_64 n = 3
			if (a1 != 0)
			{
				a[n] = a1
				n = n + 1
			}
			if (a2 != 0)
			{
				a[n] = a2
				n = n + 1
			}
			if (a3 != 0)
			{
				a[n] = a3
				n = n + 1
			}
			if (a4 != 0)
			{
				a[n] = a4
				n = n + 1
			}
			a[n] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			Return rc
		}

		UInt_64 RunGitDiff(UInt_64 cached, Char_8 *path)
		{
			UInt_64 argv = ehs::Libc::Malloc(96)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			a[0] = g_git_bin
			a[1] = g_dash_c
			a[2] = g_root
			a[3] = g_diff_cmd
			UInt_64 n = 4
			if (cached != 0)
			{
				a[n] = g_cached
				n = n + 1
			}
			a[n] = g_no_color
			n = n + 1
			a[n] = g_dashdash
			n = n + 1
			a[n] = path
			n = n + 1
			a[n] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			Return rc
		}

		Void JoinRoot(Char_8 *dst, UInt_64 cap, Char_8 *rel)
		{
			CopyZ(dst, g_root, cap)
			UInt_64 n = StrLen(dst)
			if (n != 0)
			{
				UInt_64 last = dst[n - 1]
				last = last & 255
				if (last != 47)
				{
					if (last != 92)
					{
						if (n + 1 < cap)
						{
							dst[n] = 47
							n = n + 1
							dst[n] = 0
						}
					}
				}
			}
			if (rel == 0)
				Return
			UInt_64 i = 0
			While (rel[i] != 0)
			{
				if (n + 1 >= cap)
					Break
				UInt_64 ch = rel[i]
				ch = ch & 255
				dst[n] = ch
				n = n + 1
				++i
			}
			dst[n] = 0
			Return
		}

		UInt_64 RunGitNoIndex(Char_8 *abs)
		{
			UInt_64 argv = ehs::Libc::Malloc(96)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			a[0] = g_git_bin
			a[1] = g_dash_c
			a[2] = g_root
			a[3] = g_diff_cmd
			a[4] = g_no_color
			a[5] = g_no_index
			a[6] = g_dashdash
			a[7] = g_nulldev
			a[8] = abs
			a[9] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			Return rc
		}

		Void CopyOutToDiff()
		{
			if (g_out_n == 0)
			{
				CopyZ(g_diff, g_empty_diff, DIFF_CAP)
				Return
			}
			Char_8 *src = (Char_8 *)g_out
			UInt_64 n = g_out_n
			if (n >= DIFF_CAP)
				n = DIFF_CAP - 1
			UInt_64 i = 0
			While (i < n)
			{
				g_diff[i] = src[i]
				++i
			}
			g_diff[i] = 0
			Return
		}

		Void AppendOutToDiff()
		{
			if (g_out == 0)
				Return
			if (g_out_n == 0)
				Return
			UInt_64 dn = StrLen(g_diff)
			if (dn + 1 < DIFF_CAP)
			{
				g_diff[dn] = 10
				g_diff[dn + 1] = 0
				dn = dn + 1
			}
			Char_8 *src = (Char_8 *)g_out
			UInt_64 si = 0
			While (si < g_out_n)
			{
				if (dn + 1 >= DIFF_CAP)
					Break
				g_diff[dn] = src[si]
				++dn
				++si
			}
			g_diff[dn] = 0
			Return
		}

		Void ParseStatus()
		{
			ClearFiles()
			if (g_out == 0)
				Return
			Char_8 *p = (Char_8 *)g_out
			UInt_64 i = 0
			While (i < g_out_n)
			{
				if (g_file_n >= FILE_MAX)
					Break
				UInt_64 line0 = i
				While (i < g_out_n)
				{
					UInt_64 ch = p[i]
					ch = ch & 255
					if (ch == 10)
						Break
					++i
				}
				UInt_64 line1 = i
				if (i < g_out_n)
					i = i + 1
				if (line1 <= line0 + 2)
					Continue
				Char_8 *xy = XySlot(g_file_n)
				xy[0] = p[line0]
				xy[1] = p[line0 + 1]
				xy[2] = 0
				UInt_64 src = line0 + 3
				if (src < line1)
				{
					UInt_64 sp = p[line0 + 2]
					sp = sp & 255
					if (sp != 32)
						src = line0 + 2
				}
				/* Rename lines use "old -> new"; keep the destination path. */
				UInt_64 arrow = src
				UInt_64 found = 0
				While (arrow + 3 < line1)
				{
					UInt_64 c0 = p[arrow]
					UInt_64 c1 = p[arrow + 1]
					UInt_64 c2 = p[arrow + 2]
					UInt_64 c3 = p[arrow + 3]
					c0 = c0 & 255
					c1 = c1 & 255
					c2 = c2 & 255
					c3 = c3 & 255
					if (c0 == 32)
					{
						if (c1 == 45)
						{
							if (c2 == 62)
							{
								if (c3 == 32)
								{
									found = 1
									Break
								}
							}
						}
					}
					++arrow
				}
				if (found != 0)
					src = arrow + 4
				Char_8 *dst = PathSlot(g_file_n)
				UInt_64 n = 0
				if (src < line1)
				{
					UInt_64 q = p[src]
					q = q & 255
					if (q == 34)
						src = src + 1
				}
				While (src < line1)
				{
					if (n + 1 >= PATH_CAP)
						Break
					UInt_64 ch = p[src]
					ch = ch & 255
					if (ch == 34)
						Break
					dst[n] = ch
					++n
					++src
				}
				dst[n] = 0
				if (n != 0)
					g_file_n = g_file_n + 1
			}
			if (g_sel >= g_file_n)
			{
				if (g_file_n == 0)
					g_sel = 0
				else
					g_sel = g_file_n - 1
			}
			Return
		}

		Void LoadDiff()
		{
			g_diff[0] = 0
			if (g_is_repo == 0)
				Return
			if (g_file_n == 0)
			{
				CopyZ(g_diff, g_empty_diff, DIFF_CAP)
				Return
			}
			Char_8 *path = PathSlot(g_sel)
			Char_8 *xy = XySlot(g_sel)
			UInt_64 x = xy[0]
			UInt_64 y = xy[1]
			x = x & 255
			y = y & 255
			if (x == 63)
			{
				if (y == 63)
				{
					Char_8 abs[512]
					JoinRoot(abs, 512, path)
					RunGitNoIndex(abs)
					CopyOutToDiff()
					Return
				}
			}
			UInt_64 have = 0
			if (x != 32)
			{
				if (x != 63)
				{
					RunGitDiff(1, path)
					CopyOutToDiff()
					have = 1
				}
			}
			if (y != 32)
			{
				if (y != 63)
				{
					RunGitDiff(0, path)
					if (have != 0)
					{
						if (g_diff[0] != 0)
							AppendOutToDiff()
						else
							CopyOutToDiff()
					}
					else
						CopyOutToDiff()
					Return
				}
			}
			if (have == 0)
				CopyZ(g_diff, g_empty_diff, DIFF_CAP)
			Return
		}

		UInt_64 FindRepo(Char_8 *start)
		{
			g_is_repo = 0
			g_root[0] = 0
			g_branch[0] = 0
			if (start == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			if (start[0] == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			CopyZ(g_root, start, 256)
			UInt_64 rc = RunGitRepo(g_rev_parse, g_show_top, 0, 0)
			if (rc != 0)
			{
				g_root[0] = 0
				SetNote(g_note_norepo)
				Return 1
			}
			TrimOut()
			if (g_out_n == 0)
			{
				g_root[0] = 0
				SetNote(g_note_norepo)
				Return 1
			}
			CopyZ(g_root, (Char_8 *)g_out, 256)
			g_is_repo = 1
			rc = RunGitRepo(g_branch_cmd, g_show_cur, 0, 0)
			if (rc == 0)
			{
				TrimOut()
				CopyZ(g_branch, (Char_8 *)g_out, 128)
			}
			Return 0
		}

		UInt_64 RefreshFrom(Char_8 *start)
		{
			if (EnsureOut() != 0)
				Return 1
			g_ready = 1
			if (FindRepo(start) != 0)
			{
				ClearFiles()
				g_diff[0] = 0
				Return 1
			}
			UInt_64 rc = RunGitRepo(g_status, g_porcelain, g_untracked, 0)
			g_last_rc = rc
			if (rc != 0)
			{
				ClearFiles()
				SetNote(g_note_norepo)
				Return rc
			}
			ParseStatus()
			if (g_file_n == 0)
				SetNote(g_note_clean)
			else
				SetNote(g_note_ready)
			LoadDiff()
			Return 0
		}

		UInt_64 Refresh()
		{
			Char_8 cwd[256]
			Char_8 *start = g_root
			if (ehs::Project::Loaded() != 0)
				start = ehs::Project::Root()
			elif (g_root[0] == 0)
			{
				getcwd(cwd, 256)
				start = cwd
			}
			Return RefreshFrom(start)
		}

		UInt_64 Init()
		{
			if (EnsureOut() != 0)
				Return 1
			Char_8 cwd[256]
			Char_8 start[256]
			start[0] = 0
			if (ehs::Project::Loaded() != 0)
				CopyZ(start, ehs::Project::Root(), 256)
			else
			{
				getcwd(cwd, 256)
				CopyZ(start, cwd, 256)
			}
			if (start[0] == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			CopyZ(g_root, start, 256)
			UInt_64 rc = RunGitRepo(g_init, 0, 0, 0)
			if (rc != 0)
			{
				if (g_out_n != 0)
				{
					TrimOut()
					CopyZ(g_note, (Char_8 *)g_out, 256)
				}
				else
					SetNote(g_note_norepo)
				g_root[0] = 0
				g_is_repo = 0
				Return rc
			}
			Return RefreshFrom(start)
		}

		UInt_64 FileCount()
		{
			Return g_file_n
		}

		Char_8 *FilePath(UInt_64 i)
		{
			if (i >= g_file_n)
				Return PathSlot(0)
			Return PathSlot(i)
		}

		Char_8 *FileXy(UInt_64 i)
		{
			if (i >= g_file_n)
				Return XySlot(0)
			Return XySlot(i)
		}

		UInt_64 Selected()
		{
			Return g_sel
		}

		Void Select(UInt_64 i)
		{
			if (i >= g_file_n)
				Return
			g_sel = i
			LoadDiff()
			Return
		}

		Char_8 *Branch()
		{
			Return g_branch
		}

		Char_8 *Note()
		{
			Return g_note
		}

		Char_8 *Diff()
		{
			Return g_diff
		}

		Char_8 *Root()
		{
			Return g_root
		}

		UInt_64 IsRepo()
		{
			Return g_is_repo
		}

		UInt_64 StageSelected()
		{
			if (g_file_n == 0)
			{
				SetNote(g_note_nofile)
				Return 1
			}
			UInt_64 rc = RunGitRepo(g_add, g_dashdash, PathSlot(g_sel), 0)
			Refresh()
			Return rc
		}

		UInt_64 UnstageSelected()
		{
			if (g_file_n == 0)
			{
				SetNote(g_note_nofile)
				Return 1
			}
			UInt_64 rc = RunGitRepo(g_restore, g_staged, g_dashdash, PathSlot(g_sel))
			Refresh()
			Return rc
		}

		UInt_64 StageAll()
		{
			if (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_add, g_dashdash, g_dot, 0)
			Refresh()
			Return rc
		}

		UInt_64 UnstageAll()
		{
			if (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_restore, g_staged, g_dashdash, g_dot)
			Refresh()
			Return rc
		}

		UInt_64 Pull()
		{
			if (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_pull, 0, 0, 0)
			if (g_out_n != 0)
			{
				TrimOut()
				CopyZ(g_note, (Char_8 *)g_out, 256)
			}
			Refresh()
			Return rc
		}

		UInt_64 Push()
		{
			if (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_push, 0, 0, 0)
			if (g_out_n != 0)
			{
				TrimOut()
				CopyZ(g_note, (Char_8 *)g_out, 256)
			}
			Refresh()
			Return rc
		}

		UInt_64 Commit()
		{
			if (g_msg_len == 0)
			{
				SetNote(g_note_needmsg)
				Return 1
			}
			if (g_is_repo == 0)
				Return 1
			UInt_64 argv = ehs::Libc::Malloc(80)
			if (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			a[0] = g_git_bin
			a[1] = g_dash_c
			a[2] = g_root
			a[3] = g_commit
			a[4] = g_dash_m
			a[5] = g_msg
			a[6] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			if (rc == 0)
			{
				g_msg[0] = 0
				g_msg_len = 0
				g_msg_cur = 0
			}
			elif (g_out_n != 0)
			{
				TrimOut()
				CopyZ(g_note, (Char_8 *)g_out, 256)
			}
			Refresh()
			Return rc
		}

		Void FocusMsg()
		{
			g_msg_focus = 1
			Return
		}

		Void BlurMsg()
		{
			g_msg_focus = 0
			Return
		}

		UInt_64 MsgFocused()
		{
			Return g_msg_focus
		}

		Char_8 *MsgText()
		{
			Return g_msg
		}

		UInt_64 MsgLen()
		{
			Return g_msg_len
		}

		UInt_64 MsgCur()
		{
			Return g_msg_cur
		}

		Void InsertChar(UInt_64 ch)
		{
			if (g_msg_len + 1 >= MSG_CAP)
				Return
			if (ch < 32)
				Return
			if (ch >= 127)
				Return
			UInt_64 i = g_msg_len
			While (i > g_msg_cur)
			{
				g_msg[i] = g_msg[i - 1]
				i = i - 1
			}
			g_msg[g_msg_cur] = ch
			g_msg_cur = g_msg_cur + 1
			g_msg_len = g_msg_len + 1
			g_msg[g_msg_len] = 0
			Return
		}

		Void Backspace()
		{
			if (g_msg_cur == 0)
				Return
			UInt_64 i = g_msg_cur - 1
			While (i < g_msg_len)
			{
				g_msg[i] = g_msg[i + 1]
				++i
			}
			g_msg_cur = g_msg_cur - 1
			g_msg_len = g_msg_len - 1
			Return
		}

		Void MoveLeft()
		{
			if (g_msg_cur != 0)
				g_msg_cur = g_msg_cur - 1
			Return
		}

		Void MoveRight()
		{
			if (g_msg_cur < g_msg_len)
				g_msg_cur = g_msg_cur + 1
			Return
		}

		Void RequestCommit()
		{
			g_msg_commit = 1
			Return
		}

		UInt_64 TakeCommit()
		{
			UInt_64 c = g_msg_commit
			g_msg_commit = 0
			Return c
		}

		UInt_64 Ready()
		{
			Return g_ready
		}
