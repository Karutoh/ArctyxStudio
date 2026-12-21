/* Win32 file dialogs and a small prompt window for names. */
#include "Libc.arc"

Extern "comdlg32.dll" UInt_32 GetOpenFileNameA(UInt_64 ofn)
Extern "shell32.dll" UInt_64 SHBrowseForFolderA(UInt_64 bi)
Extern "shell32.dll" UInt_32 SHGetPathFromIDListA(UInt_64 pidl, Char_8 *path)
Extern "ole32.dll" Void CoTaskMemFree(UInt_64 p)
Extern "ole32.dll" UInt_32 CoInitialize(UInt_64 reserved)
Extern "user32.dll" UInt_16 RegisterClassA(UInt_64 wc)
Extern "user32.dll" UInt_64 CreateWindowExA(UInt_32 ex, Char_8 *cls, Char_8 *title, UInt_32 style, UInt_32 x, UInt_32 y, UInt_32 w, UInt_32 h, UInt_64 parent, UInt_64 menu, UInt_64 inst, UInt_64 param)
Extern "user32.dll" UInt_32 DestroyWindow(UInt_64 hwnd)
Extern "user32.dll" UInt_64 DefWindowProcA(UInt_64 hwnd, UInt_32 msg, UInt_64 wp, UInt_64 lp)
Extern "user32.dll" UInt_32 ShowWindow(UInt_64 hwnd, UInt_32 cmd)
Extern "user32.dll" UInt_32 GetMessageA(UInt_64 msg, UInt_64 hwnd, UInt_32 min, UInt_32 max)
Extern "user32.dll" UInt_32 TranslateMessage(UInt_64 msg)
Extern "user32.dll" UInt_64 DispatchMessageA(UInt_64 msg)
Extern "user32.dll" UInt_32 GetWindowTextA(UInt_64 hwnd, Char_8 *buf, UInt_32 cap)
Extern "user32.dll" UInt_32 SetFocus(UInt_64 hwnd)
Extern "kernel32.dll" UInt_64 GetModuleHandleA(Char_8 *name)
Extern "user32.dll" UInt_32 MessageBoxA(UInt_64 hwnd, Char_8 *text, Char_8 *title, UInt_32 type)

Namespace ehs
{
	Namespace Dialog
	{
		Char_8 g_out[1024]
		UInt_64 g_prompt_edit = 0
		UInt_64 g_prompt_done = 0
		UInt_64 g_prompt_ok = 0
		UInt_64 g_prompt_class = 0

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

		UInt_64 PromptProc(UInt_64 hwnd, UInt_64 msg, UInt_64 wp, UInt_64 lp)
		{
			If (msg == 273)
			{
				UInt_64 id = wp & 65535
				If (id == 1)
				{
					g_prompt_ok = 1
					g_prompt_done = 1
					/* Read the edit text before DestroyWindow tears the child down. */
					g_out[0] = 0
					If (g_prompt_edit != 0)
						GetWindowTextA(g_prompt_edit, g_out, 1024)
					DestroyWindow(hwnd)
					Return 0
				}
				If (id == 2)
				{
					g_prompt_ok = 0
					g_prompt_done = 1
					DestroyWindow(hwnd)
					Return 0
				}
			}
			If (msg == 16)
			{
				g_prompt_ok = 0
				g_prompt_done = 1
				DestroyWindow(hwnd)
				Return 0
			}
			Return DefWindowProcA(hwnd, msg, wp, lp)
		}

		UInt_64 Ask(Char_8 *title, Char_8 *initial, Char_8 *dst, UInt_64 cap)
		{
			UInt_64 inst = GetModuleHandleA(0)
			If (g_prompt_class == 0)
			{
				UInt_64 wc = ehs::Libc::Malloc(72)
				If (wc == 0)
					Return 1
				ehs::Libc::Memset(wc, 0, 72)
				UInt_64 *q = (UInt_64 *)wc
				UInt_64 proc = 0
				proc = FnAddr(PromptProc)
				q[1] = proc
				q[3] = inst
				Char_8 cls[] = "ArctyxPrompt"
				q[8] = cls
				RegisterClassA(wc)
				ehs::Libc::Free(wc)
				g_prompt_class = 1
			}
			g_prompt_done = 0
			g_prompt_ok = 0
			Char_8 cls2[] = "ArctyxPrompt"
			/* WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_VISIBLE */
			UInt_64 hwnd = CreateWindowExA(0, cls2, title, 282001408, 240, 180, 360, 140, 0, 0, inst, 0)
			If (hwnd == 0)
				Return 1
			Char_8 editCls[] = "EDIT"
			Char_8 btnCls[] = "BUTTON"
			Char_8 ok[] = "OK"
			Char_8 cancel[] = "Cancel"
			/* WS_CHILD | WS_VISIBLE | WS_BORDER | ES_AUTOHSCROLL */
			g_prompt_edit = CreateWindowExA(0, editCls, initial, 1350631552, 16, 16, 310, 24, hwnd, 100, inst, 0)
			CreateWindowExA(0, btnCls, ok, 1342177281, 150, 56, 80, 28, hwnd, 1, inst, 0)
			CreateWindowExA(0, btnCls, cancel, 1342177280, 240, 56, 80, 28, hwnd, 2, inst, 0)
			If (g_prompt_edit != 0)
				SetFocus(g_prompt_edit)
			ShowWindow(hwnd, 5)
			UInt_64 msg = ehs::Libc::Malloc(48)
			If (msg == 0)
				Return 1
			While (g_prompt_done == 0)
			{
				UInt_32 gm = GetMessageA(msg, 0, 0, 0)
				If (gm == 0)
					Break
				TranslateMessage(msg)
				DispatchMessageA(msg)
			}
			ehs::Libc::Free(msg)
			If (g_prompt_ok == 0)
				Return 1
			g_prompt_edit = 0
			If (g_out[0] == 0)
				Return 1
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickFile(Char_8 *filter, Char_8 *title, Char_8 *dst, UInt_64 cap)
		{
			g_out[0] = 0
			UInt_64 ofn = ehs::Libc::Malloc(160)
			If (ofn == 0)
				Return 2
			ehs::Libc::Memset(ofn, 0, 160)
			UInt_32 *words = (UInt_32 *)ofn
			UInt_64 *ptrs = (UInt_64 *)ofn
			words[0] = 152
			ptrs[3] = filter
			ptrs[6] = g_out
			words[14] = 1024
			ptrs[11] = title
			words[24] = 530436
			UInt_32 ok = GetOpenFileNameA(ofn)
			ehs::Libc::Free(ofn)
			If (ok == 0)
				Return 1
			If (g_out[0] == 0)
				Return 1
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickProjectFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 filter[] = "Arctyx Project"
			/* filter is a double-NUL list; build it in g_out scratch then restore. */
			Char_8 blob[64]
			Char_8 a[] = "Arctyx Project"
			Char_8 b[] = "*.arctyx"
			CopyZ(blob, a, 64)
			UInt_64 n = 0
			While (blob[n] != 0)
				++n
			blob[n + 1] = 42
			blob[n + 2] = 46
			blob[n + 3] = 97
			blob[n + 4] = 114
			blob[n + 5] = 99
			blob[n + 6] = 116
			blob[n + 7] = 121
			blob[n + 8] = 120
			blob[n + 9] = 0
			blob[n + 10] = 0
			Return PickFile(blob, a, dst, cap)
		}

		UInt_64 PickLibraryFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 blob[80]
			Char_8 a[] = "Arctyx Library"
			CopyZ(blob, a, 80)
			UInt_64 n = 0
			While (blob[n] != 0)
				++n
			Char_8 pat[] = "*.arclib;*.dll;*.so;*.dylib"
			UInt_64 i = 0
			While (pat[i] != 0)
			{
				blob[n + 1 + i] = pat[i]
				++i
			}
			blob[n + 1 + i] = 0
			blob[n + 2 + i] = 0
			Return PickFile(blob, a, dst, cap)
		}

		UInt_64 PickSourceFile(Char_8 *dst, UInt_64 cap)
		{
			Char_8 blob[48]
			Char_8 a[] = "Arctyx"
			CopyZ(blob, a, 48)
			UInt_64 n = 0
			While (blob[n] != 0)
				++n
			Char_8 pat[] = "*.arc;*.arctyx"
			UInt_64 i = 0
			While (pat[i] != 0)
			{
				blob[n + 1 + i] = pat[i]
				++i
			}
			blob[n + 1 + i] = 0
			blob[n + 2 + i] = 0
			Return PickFile(blob, a, dst, cap)
		}

		UInt_64 PickFolder(Char_8 *dst, UInt_64 cap)
		{
			CoInitialize(0)
			UInt_64 bi = ehs::Libc::Malloc(64)
			If (bi == 0)
				Return 2
			ehs::Libc::Memset(bi, 0, 64)
			Char_8 title[] = "Project Folder"
			UInt_64 *p = (UInt_64 *)bi
			p[3] = title
			/* BIF_RETURNONLYFSDIRS | BIF_NEWDIALOGSTYLE */
			UInt_32 *w = (UInt_32 *)bi
			w[8] = 65
			UInt_64 pidl = SHBrowseForFolderA(bi)
			ehs::Libc::Free(bi)
			If (pidl == 0)
				Return 1
			UInt_32 ok = SHGetPathFromIDListA(pidl, g_out)
			CoTaskMemFree(pidl)
			If (ok == 0)
				Return 1
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 AskName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 title[] = "Project Name"
			Char_8 init[] = "MyProject"
			Return Ask(title, init, dst, cap)
		}

		UInt_64 AskFileName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 title[] = "New File"
			Char_8 init[] = "New.arc"
			Return Ask(title, init, dst, cap)
		}

		UInt_64 AskRename(Char_8 *initial, Char_8 *dst, UInt_64 cap)
		{
			Char_8 title[] = "Rename"
			Return Ask(title, initial, dst, cap)
		}

		UInt_64 Confirm(Char_8 *text)
		{
			Char_8 title[] = "Arctyx Studio"
			/* MB_YESNO | MB_ICONWARNING */
			UInt_32 rc = MessageBoxA(0, text, title, 52)
			If (rc == 6)
				Return 1
			Return 0
		}

		UInt_64 AskFolderName(Char_8 *dst, UInt_64 cap)
		{
			Char_8 title[] = "New Folder"
			Char_8 init[] = "NewFolder"
			Return Ask(title, init, dst, cap)
		}

		UInt_64 AskArctyxPath(Char_8 *dst, UInt_64 cap)
		{
			UInt_64 inst = GetModuleHandleA(0)
			If (g_prompt_class == 0)
			{
				UInt_64 wc = ehs::Libc::Malloc(72)
				If (wc == 0)
					Return 1
				ehs::Libc::Memset(wc, 0, 72)
				UInt_64 *q = (UInt_64 *)wc
				UInt_64 proc = 0
				proc = FnAddr(PromptProc)
				q[1] = proc
				q[3] = inst
				Char_8 cls[] = "ArctyxPrompt"
				q[8] = cls
				RegisterClassA(wc)
				ehs::Libc::Free(wc)
				g_prompt_class = 1
			}
			g_prompt_done = 0
			g_prompt_ok = 0
			Char_8 cls2[] = "ArctyxPrompt"
			Char_8 title[] = "Arctyx Path — type a folder or ArctyxTools path; OK with empty to browse"
			Char_8 init[] = ""
			/* WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_VISIBLE */
			UInt_64 hwnd = CreateWindowExA(0, cls2, title, 282001408, 180, 180, 560, 140, 0, 0, inst, 0)
			If (hwnd == 0)
				Return 1
			Char_8 editCls[] = "EDIT"
			Char_8 btnCls[] = "BUTTON"
			Char_8 ok[] = "OK"
			Char_8 cancel[] = "Cancel"
			/* WS_CHILD | WS_VISIBLE | WS_BORDER | ES_AUTOHSCROLL */
			g_prompt_edit = CreateWindowExA(0, editCls, init, 1350631552, 16, 16, 510, 24, hwnd, 100, inst, 0)
			CreateWindowExA(0, btnCls, ok, 1342177281, 350, 56, 80, 28, hwnd, 1, inst, 0)
			CreateWindowExA(0, btnCls, cancel, 1342177280, 440, 56, 80, 28, hwnd, 2, inst, 0)
			If (g_prompt_edit != 0)
				SetFocus(g_prompt_edit)
			ShowWindow(hwnd, 5)
			UInt_64 msg = ehs::Libc::Malloc(48)
			If (msg == 0)
				Return 1
			While (g_prompt_done == 0)
			{
				UInt_32 gm = GetMessageA(msg, 0, 0, 0)
				If (gm == 0)
					Break
				TranslateMessage(msg)
				DispatchMessageA(msg)
			}
			ehs::Libc::Free(msg)
			If (g_prompt_ok == 0)
				Return 1
			g_prompt_edit = 0
			CopyZ(dst, g_out, cap)
			Return 0
		}

		UInt_64 PickArctyxTools(Char_8 *dst, UInt_64 cap)
		{
			Char_8 blob[80]
			Char_8 a[] = "ArctyxTools"
			CopyZ(blob, a, 80)
			UInt_64 n = 0
			While (blob[n] != 0)
				++n
			Char_8 pat[] = "ArctyxTools;ArctyxTools.exe"
			UInt_64 i = 0
			While (pat[i] != 0)
			{
				blob[n + 1 + i] = pat[i]
				++i
			}
			blob[n + 1 + i] = 0
			blob[n + 2 + i] = 0
			Char_8 title[] = "Select ArctyxTools"
			Return PickFile(blob, title, dst, cap)
		}

		Void TellBadArctyxPath()
		{
			Char_8 text[] = "Could not find ArctyxTools and Heap at that path."
			Char_8 title[] = "Arctyx Path"
			MessageBoxA(0, text, title, 16)
			Return
		}
	}
}
