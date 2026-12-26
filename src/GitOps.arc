		Void StripWarnings()
		{
			If (g_out == 0)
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
					If (ch == 10)
						Break
					++rd
				}
				UInt_64 line1 = rd
				If (rd < g_out_n)
					rd = rd + 1
				UInt_64 skip = 0
				If (line1 >= line0 + 8)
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
					If (c0 == 119)
					{
						If (c1 == 97)
						{
							If (c2 == 114)
							{
								If (c3 == 110)
								{
									If (c4 == 105)
									{
										If (c5 == 110)
										{
											If (c6 == 103)
											{
												If (c7 == 58)
													skip = 1
											}
										}
									}
								}
							}
						}
					}
				}
				If (skip == 0)
				{
					UInt_64 i = line0
					While (i < line1)
					{
						p[wr] = p[i]
						wr = wr + 1
						++i
					}
					If (line1 < g_out_n || rd <= g_out_n)
					{
						If (rd != line1)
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
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			Char_8 *binp = g_git_bin
			a[0] = binp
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
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			Char_8 *binp = g_git_bin
			Char_8 *rootp = g_root
			a[0] = binp
			a[1] = g_dash_c
			a[2] = rootp
			UInt_64 n = 3
			If (a1 != 0)
			{
				a[n] = a1
				n = n + 1
			}
			If (a2 != 0)
			{
				a[n] = a2
				n = n + 1
			}
			If (a3 != 0)
			{
				a[n] = a3
				n = n + 1
			}
			If (a4 != 0)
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
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			Char_8 *binp = g_git_bin
			Char_8 *rootp = g_root
			a[0] = binp
			a[1] = g_dash_c
			a[2] = rootp
			a[3] = g_diff_cmd
			UInt_64 n = 4
			If (cached != 0)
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
			Char_8 *rootp = g_root
			CopyZ(dst, rootp, cap)
			UInt_64 n = StrLen(dst)
			If (n != 0)
			{
				UInt_64 last = dst[n - 1]
				last = last & 255
				If (last != 47)
				{
					If (last != 92)
					{
						If (n + 1 < cap)
						{
							dst[n] = 47
							n = n + 1
							dst[n] = 0
						}
					}
				}
			}
			If (rel == 0)
				Return
			UInt_64 i = 0
			While (rel[i] != 0)
			{
				If (n + 1 >= cap)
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
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			Char_8 *binp = g_git_bin
			Char_8 *rootp = g_root
			a[0] = binp
			a[1] = g_dash_c
			a[2] = rootp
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
			If (g_out_n == 0)
			{
				CopyZ(g_diff, g_empty_diff, DIFF_CAP)
				Return
			}
			Char_8 *src = (Char_8 *)g_out
			UInt_64 n = g_out_n
			If (n >= DIFF_CAP)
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
			If (g_out == 0)
				Return
			If (g_out_n == 0)
				Return
			UInt_64 dn = StrLen(g_diff)
			If (dn + 1 < DIFF_CAP)
			{
				g_diff[dn] = 10
				g_diff[dn + 1] = 0
				dn = dn + 1
			}
			Char_8 *src = (Char_8 *)g_out
			UInt_64 si = 0
			While (si < g_out_n)
			{
				If (dn + 1 >= DIFF_CAP)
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
			If (g_out == 0)
				Return
			Char_8 *p = (Char_8 *)g_out
			UInt_64 i = 0
			While (i < g_out_n)
			{
				If (g_file_n >= FILE_MAX)
					Break
				UInt_64 line0 = i
				While (i < g_out_n)
				{
					UInt_64 ch = p[i]
					ch = ch & 255
					If (ch == 10)
						Break
					++i
				}
				UInt_64 line1 = i
				If (i < g_out_n)
					i = i + 1
				If (line1 <= line0 + 2)
					Continue
				Char_8 *xy = XySlot(g_file_n)
				xy[0] = p[line0]
				xy[1] = p[line0 + 1]
				xy[2] = 0
				UInt_64 src = line0 + 3
				If (src < line1)
				{
					UInt_64 sp = p[line0 + 2]
					sp = sp & 255
					If (sp != 32)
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
					If (c0 == 32)
					{
						If (c1 == 45)
						{
							If (c2 == 62)
							{
								If (c3 == 32)
								{
									found = 1
									Break
								}
							}
						}
					}
					++arrow
				}
				If (found != 0)
					src = arrow + 4
				Char_8 *dst = g_path_tmp
				UInt_64 n = 0
				If (src < line1)
				{
					UInt_64 q = p[src]
					q = q & 255
					If (q == 34)
						src = src + 1
				}
				While (src < line1)
				{
					If (n + 1 >= PATH_CAP)
						Break
					UInt_64 ch = p[src]
					ch = ch & 255
					If (ch == 34)
						Break
					dst[n] = ch
					++n
					++src
				}
				dst[n] = 0
				If (n != 0)
				{
					Str_8 item
					item = dst
					g_paths.Push(item)
					g_file_n = g_paths.Size()
				}
			}
			If (g_sel >= g_file_n)
			{
				If (g_file_n == 0)
					g_sel = 0
				Else
					g_sel = g_file_n - 1
			}
			Return
		}

		Void LoadDiff()
		{
			g_diff[0] = 0
			If (g_is_repo == 0)
				Return
			If (g_file_n == 0)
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
			If (x == 63)
			{
				If (y == 63)
				{
					Char_8 abs[512]
					JoinRoot(abs, 512, path)
					RunGitNoIndex(abs)
					CopyOutToDiff()
					Return
				}
			}
			UInt_64 have = 0
			If (x != 32)
			{
				If (x != 63)
				{
					RunGitDiff(1, path)
					CopyOutToDiff()
					have = 1
				}
			}
			If (y != 32)
			{
				If (y != 63)
				{
					RunGitDiff(0, path)
					If (have != 0)
					{
						If (g_diff[0] != 0)
							AppendOutToDiff()
						Else
							CopyOutToDiff()
					}
					Else
						CopyOutToDiff()
					Return
				}
			}
			If (have == 0)
				CopyZ(g_diff, g_empty_diff, DIFF_CAP)
			Return
		}

		UInt_64 FindRepo(Char_8 *start)
		{
			g_is_repo = 0
			g_root = ""
			g_branch = ""
			If (start == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			If (start[0] == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			g_root = start
			UInt_64 rc = RunGitRepo(g_rev_parse, g_show_top, 0, 0)
			If (rc != 0)
			{
				g_root = ""
				SetNote(g_note_norepo)
				Return 1
			}
			TrimOut()
			If (g_out_n == 0)
			{
				g_root = ""
				SetNote(g_note_norepo)
				Return 1
			}
			Char_8 *rootOut = (Char_8 *)g_out
			g_root = rootOut
			g_is_repo = 1
			rc = RunGitRepo(g_branch_cmd, g_show_cur, 0, 0)
			If (rc == 0)
			{
				TrimOut()
				Char_8 *branchOut = (Char_8 *)g_out
				g_branch = branchOut
			}
			Return 0
		}

		UInt_64 RefreshFrom(Char_8 *start)
		{
			If (EnsureOut() != 0)
				Return 1
			g_ready = 1
			If (FindRepo(start) != 0)
			{
				ClearFiles()
				g_diff[0] = 0
				Return 1
			}
			UInt_64 rc = RunGitRepo(g_status, g_porcelain, g_untracked, 0)
			g_last_rc = rc
			If (rc != 0)
			{
				ClearFiles()
				SetNote(g_note_norepo)
				Return rc
			}
			ParseStatus()
			If (g_file_n == 0)
				SetNote(g_note_clean)
			Else
				SetNote(g_note_ready)
			LoadDiff()
			Return 0
		}

		UInt_64 Refresh()
		{
			Char_8 cwd[256]
			Char_8 *start = g_root
			If (ehs::Project::Loaded() != 0)
				start = ehs::Project::Root()
			Elif (g_root.Len() == 0)
			{
				getcwd(cwd, 256)
				start = cwd
			}
			Return RefreshFrom(start)
		}

		UInt_64 Init()
		{
			If (EnsureOut() != 0)
				Return 1
			Char_8 cwd[256]
			Char_8 start[256]
			start[0] = 0
			If (ehs::Project::Loaded() != 0)
				CopyZ(start, ehs::Project::Root(), 256)
			Else
			{
				getcwd(cwd, 256)
				CopyZ(start, cwd, 256)
			}
			If (start[0] == 0)
			{
				SetNote(g_note_norepo)
				Return 1
			}
			g_root = start
			UInt_64 rc = RunGitRepo(g_init, 0, 0, 0)
			If (rc != 0)
			{
				If (g_out_n != 0)
				{
					TrimOut()
					Char_8 *initOut = (Char_8 *)g_out
					g_note = initOut
				}
				Else
					SetNote(g_note_norepo)
				g_root = ""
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
			If (i >= g_file_n)
				Return PathSlot(0)
			Return PathSlot(i)
		}

		Char_8 *FileXy(UInt_64 i)
		{
			If (i >= g_file_n)
				Return XySlot(0)
			Return XySlot(i)
		}

		UInt_64 Selected()
		{
			Return g_sel
		}

		Void Select(UInt_64 i)
		{
			If (i >= g_file_n)
				Return
			g_sel = i
			LoadDiff()
			Return
		}

		Char_8 *Branch()
		{
			Char_8 *p = g_branch
			Return p
		}

		Char_8 *Note()
		{
			Char_8 *p = g_note
			Return p
		}

		Char_8 *Diff()
		{
			Return g_diff
		}

		Char_8 *Root()
		{
			Char_8 *p = g_root
			Return p
		}

		UInt_64 IsRepo()
		{
			Return g_is_repo
		}

		UInt_64 StageSelected()
		{
			If (g_file_n == 0)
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
			If (g_file_n == 0)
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
			If (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_add, g_dashdash, g_dot, 0)
			Refresh()
			Return rc
		}

		UInt_64 UnstageAll()
		{
			If (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_restore, g_staged, g_dashdash, g_dot)
			Refresh()
			Return rc
		}

		UInt_64 Pull()
		{
			If (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_pull, 0, 0, 0)
			If (g_out_n != 0)
			{
				TrimOut()
				Char_8 *pullOut = (Char_8 *)g_out
				g_note = pullOut
			}
			Refresh()
			Return rc
		}

		UInt_64 Push()
		{
			If (g_is_repo == 0)
				Return 1
			UInt_64 rc = RunGitRepo(g_push, 0, 0, 0)
			If (g_out_n != 0)
			{
				TrimOut()
				Char_8 *pushOut = (Char_8 *)g_out
				g_note = pushOut
			}
			Refresh()
			Return rc
		}

		UInt_64 Commit()
		{
			If (g_msg_len == 0)
			{
				SetNote(g_note_needmsg)
				Return 1
			}
			If (g_is_repo == 0)
				Return 1
			UInt_64 argv = ehs::Libc::Malloc(80)
			If (argv == 0)
				Return 1
			UInt_64 *a = (UInt_64 *)argv
			GitBin()
			Char_8 *binp = g_git_bin
			Char_8 *rootp = g_root
			a[0] = binp
			a[1] = g_dash_c
			a[2] = rootp
			a[3] = g_commit
			a[4] = g_dash_m
			a[5] = g_msg
			a[6] = 0
			UInt_64 rc = RunGitArgv(argv)
			StripWarnings()
			ehs::Libc::Free(argv)
			If (rc == 0)
			{
				g_msg[0] = 0
				g_msg_len = 0
				g_msg_cur = 0
			}
			Elif (g_out_n != 0)
			{
				TrimOut()
				Char_8 *commitOut = (Char_8 *)g_out
				g_note = commitOut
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
			If (g_msg_len + 1 >= MSG_CAP)
				Return
			If (ch < 32)
				Return
			If (ch >= 127)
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
			If (g_msg_cur == 0)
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
			If (g_msg_cur != 0)
				g_msg_cur = g_msg_cur - 1
			Return
		}

		Void MoveRight()
		{
			If (g_msg_cur < g_msg_len)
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
