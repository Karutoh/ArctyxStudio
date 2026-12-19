/* Modifier state for the Win32 window (Ui asks Shift/Ctrl). */
Extern "user32.dll" UInt_32 GetKeyState(UInt_32 vk)

Namespace ehs
{
	Namespace Xkb
	{
		UInt_64 g_shift = 0
		UInt_64 g_ctrl = 0
		UInt_64 g_sym = 0
		UInt_64 g_utf = 0

		Void Note(UInt_64 sym, UInt_64 utf)
		{
			g_sym = sym
			g_utf = utf
			UInt_32 sh = GetKeyState(16)
			UInt_32 ct = GetKeyState(17)
			g_shift = 0
			g_ctrl = 0
			if ((sh & 32768) != 0)
				g_shift = 1
			if ((ct & 32768) != 0)
				g_ctrl = 1
			Return
		}

		UInt_64 LastSym()
		{
			Return g_sym
		}

		UInt_64 LastUtf()
		{
			Return g_utf
		}

		UInt_64 CtrlDown()
		{
			UInt_32 ct = GetKeyState(17)
			if ((ct & 32768) != 0)
				Return 1
			Return 0
		}

		UInt_64 ShiftDown()
		{
			UInt_32 sh = GetKeyState(16)
			if ((sh & 32768) != 0)
				Return 1
			Return 0
		}

		UInt_64 Ready()
		{
			Return 1
		}
	}
}
