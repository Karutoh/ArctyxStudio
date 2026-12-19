/* Zenity dialogs via system() + temp file (keeps TU small for the compiler). */

Namespace ehs
{
	Namespace Dialog
	{
		Char_8 g_out[1024]
		Char_8 g_cmd_proj[] = "/usr/bin/zenity --file-selection --title='Open Project' --file-filter='Arctyx Project | *.arctyx' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_src[] = "/usr/bin/zenity --file-selection --title='Open File' --file-filter='Arctyx | *.arc *.arctyx' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_dir[] = "/usr/bin/zenity --file-selection --directory --title='Project Folder' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_name[] = "/usr/bin/zenity --entry --title='Project Name' --text='Name' --entry-text='MyProject' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_fname[] = "/usr/bin/zenity --entry --title='New File' --text='File name' --entry-text='New.arc' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_dname[] = "/usr/bin/zenity --entry --title='New Folder' --text='Folder name' --entry-text='NewFolder' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_apath[] = "/usr/bin/zenity --entry --title='Arctyx Path' --text='Enter the Arctyx folder or the ArctyxTools path. Leave empty to browse.' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_atools[] = "/usr/bin/zenity --file-selection --title='Select ArctyxTools' > /tmp/arctyx_zenity_out 2>/dev/null"
		Char_8 g_cmd_abad[] = "/usr/bin/zenity --error --title='Arctyx Path' --text='Could not find ArctyxTools and std/Heap at that path.' 2>/dev/null"
		Char_8 g_tmp[] = "/tmp/arctyx_zenity_out"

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

		Void TrimOut()
		{
			UInt_64 n = StrLen(g_out)
			While (n != 0)
			{
				UInt_64 ch = g_out[n - 1]
				ch = ch & 255
				if (ch == 10)
				{
					--n
					g_out[n] = 0
				}
				elif (ch == 13)
				{
					--n
					g_out[n] = 0
				}
				else
					Return
			}
			Return
		}

		UInt_64 RunCmd(Char_8 *cmd)
		{
			g_out[0] = 0
			UInt_64 rc = system(cmd)
			if (rc == 256)
				Return 1
			if (rc != 0)
				Return 2
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(g_tmp, modeR)
			if (fp == 0)
				Return 1
			fgets(g_out, 1024, fp)
			fclose(fp)
			unlink(g_tmp)
			TrimOut()
			if (g_out[0] == 0)
				Return 1
			Return 0
		}

		UInt_64 RunCmdAllowEmpty(Char_8 *cmd)
		{
			g_out[0] = 0
			UInt_64 rc = system(cmd)
			if (rc == 256)
				Return 1
			if (rc != 0)
				Return 2
			Char_8 modeR[] = "r"
			UInt_64 fp = fopen(g_tmp, modeR)
			if (fp == 0)
			{
				g_out[0] = 0
				Return 0
			}
			fgets(g_out, 1024, fp)
			fclose(fp)
			unlink(g_tmp)
			TrimOut()
			Return 0
		}

		UInt_64 PickProjectFile(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_proj)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickSourceFile(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_src)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickFolder(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_dir)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 AskName(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_name)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 AskFileName(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_fname)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 AskFolderName(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_dname)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 AskArctyxPath(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmdAllowEmpty(g_cmd_apath)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickArctyxTools(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 rc = RunCmd(g_cmd_atools)
			if (rc != 0)
				Return rc
			CopyZ(dst, g_out, cap)
			Return 0
		}

		Void TellBadArctyxPath()
		{
			system(g_cmd_abad)
			Return
		}
	}
}
