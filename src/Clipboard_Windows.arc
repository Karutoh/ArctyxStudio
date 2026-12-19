/* Win32 clipboard (CF_TEXT) with an in-process fallback. */
#include "Libc.arc"

Extern "user32.dll" UInt_32 OpenClipboard(UInt_64 hwnd)
Extern "user32.dll" UInt_32 CloseClipboard()
Extern "user32.dll" UInt_32 EmptyClipboard()
Extern "user32.dll" UInt_64 SetClipboardData(UInt_32 format, UInt_64 mem)
Extern "user32.dll" UInt_64 GetClipboardData(UInt_32 format)
Extern "kernel32.dll" UInt_64 GlobalAlloc(UInt_32 flags, UInt_64 bytes)
Extern "kernel32.dll" UInt_64 GlobalLock(UInt_64 mem)
Extern "kernel32.dll" UInt_32 GlobalUnlock(UInt_64 mem)

Namespace ehs
{
	Namespace Clipboard
	{
		UInt_64 CAP = 65536
		Char_8 g_data[65536]
		UInt_64 g_len = 0

		Char_8 *Text()
		{
			Return g_data
		}

		UInt_64 Len()
		{
			Return g_len
		}

		Void Clear()
		{
			g_data[0] = 0
			g_len = 0
			Return
		}

		Void PushSystem()
		{
			UInt_32 opened = OpenClipboard(0)
			if (opened == 0)
				Return
			EmptyClipboard()
			UInt_64 mem = GlobalAlloc(2, g_len + 1)
			if (mem != 0)
			{
				UInt_64 ptr = GlobalLock(mem)
				if (ptr != 0)
				{
					memcpy(ptr, g_data, g_len + 1)
					GlobalUnlock(mem)
					SetClipboardData(1, mem)
				}
			}
			CloseClipboard()
			Return
		}

		Void Set(Char_8 *src, UInt_64 n)
		{
			if (src == 0)
			{
				Clear()
				Return
			}
			if (n >= CAP)
				n = CAP - 1
			UInt_64 i = 0
			While (i < n)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				g_data[i] = ch
				++i
			}
			g_data[i] = 0
			g_len = i
			PushSystem()
			Return
		}

		UInt_64 Pull()
		{
			UInt_32 opened = OpenClipboard(0)
			if (opened == 0)
				Return g_len
			UInt_64 mem = GetClipboardData(1)
			if (mem == 0)
			{
				CloseClipboard()
				Return g_len
			}
			UInt_64 ptr = GlobalLock(mem)
			if (ptr == 0)
			{
				CloseClipboard()
				Return g_len
			}
			Char_8 *src = (Char_8 *)ptr
			UInt_64 i = 0
			While (i + 1 < CAP)
			{
				UInt_64 ch = src[i]
				ch = ch & 255
				g_data[i] = ch
				if (ch == 0)
					Break
				++i
			}
			g_data[i] = 0
			g_len = i
			GlobalUnlock(mem)
			CloseClipboard()
			Return g_len
		}
	}
}
